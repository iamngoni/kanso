//! A notebook's plan without a window: its notes with their dates, priority,
//! what each waits for, and how much of its work is done. The board's cards,
//! the Timeline, the inspector and the API all read this.
//!
//! Everything is read from the notes and from the notebook's plan fields
//! ([`kanso_core::plan`]); nothing is stored. A link that forms a loop
//! blocks nothing, a parent chain is followed at most [`MAX_DEPTH`] deep, a
//! plan reads at most [`MAX_ITEMS`] notes, and no step recurses on what a
//! note says, so no front matter can make a read loop.

use std::collections::{HashMap, HashSet, VecDeque};

use crate::note_property_model::PropertyEdit;
use crate::{Origin, Result, Store, StoreError};
use kanso_core::dates::Date;
use kanso_core::links::normalize_title;
use kanso_core::model::{Note, NoteStatus};
use kanso_core::plan::{PlanRoles, is_done, is_milestone, link_targets, resolve as resolve_roles};
use kanso_core::properties::{self, Value};
use kanso_core::reschedule::move_value;
use kanso_core::schema_model::{PropertyDef, PropertyType};
use kanso_core::tasks::count_tasks;
use kanso_core::zoned;

pub use crate::plan_model::{
    DateEdit, DepTarget, Dependency, LOCKED_TITLE, MAX_DEPTH, MAX_ITEMS, NOT_SHARED_TITLE,
    NextMilestone, Plan, PlanDate, PlanItem, PlanQuery, PlanSummary, Progress,
};

// MARK: Reading a plan

/// The notes of `query.books` (and the notebooks inside them, when asked),
/// read for the plan. The order is the notebooks' in the query, then each
/// one's notes by ID.
pub fn plan(store: &Store, query: &PlanQuery) -> Result<Plan> {
    read_plan(store, query, MAX_ITEMS, &|_| true)
}

/// [`plan`] for a reader who may see only some notes: a note `visible` says
/// no to is never read and is not in the plan, and a link to one is
/// [`DepTarget::NotShared`], so what it holds can't be told from the counts
/// or the titles. The local API and the agents' tools read through this.
pub fn plan_visible(
    store: &Store,
    query: &PlanQuery,
    visible: &dyn Fn(&str) -> bool,
) -> Result<Plan> {
    read_plan(store, query, MAX_ITEMS, visible)
}

/// [`plan`] reading at most `cap` notes.
pub(crate) fn read_plan(
    store: &Store,
    query: &PlanQuery,
    cap: usize,
    visible: &dyn Fn(&str) -> bool,
) -> Result<Plan> {
    let books = store.books()?;
    let locked_books = store.locked_books()?;
    let ids = books_in_plan(&books, query);
    let mut reader = Reader {
        store,
        roles: HashMap::new(),
        scope: query.scope.as_ref().map(|s| s.iter().cloned().collect()),
        titles: title_index(store)?,
        roots: book_roots(&books),
        looked: HashMap::new(),
        locked_books,
        visible,
    };
    let first_roles = match ids.first() {
        Some(book) => reader.roles_of(book)?,
        None => PlanRoles::default(),
    };

    // Read the notes.
    let mut drafts: Vec<Draft> = Vec::new();
    let mut truncated = false;
    'books: for book in &ids {
        let roles = reader.roles_of(book)?;
        let sealed_book = reader.locked_books.contains(book);
        for note in store.notes_in_books(std::slice::from_ref(book))? {
            if !visible(&note.id) {
                continue;
            }
            if drafts.len() >= cap {
                truncated = true;
                break 'books;
            }
            drafts.push(draft(&note, &roles, sealed_book || note.is_locked()));
        }
    }
    let index: HashMap<&str, usize> = drafts
        .iter()
        .enumerate()
        .map(|(ix, d)| (d.item.note_id.as_str(), ix))
        .collect();

    // What each note waits for and belongs to.
    let mut deps: Vec<Vec<Dependency>> = Vec::with_capacity(drafts.len());
    let mut parents: Vec<Option<usize>> = Vec::with_capacity(drafts.len());
    for (ix, d) in drafts.iter().enumerate() {
        let mut found = Vec::new();
        for title in &d.dep_titles {
            found.push(reader.dependency(title, &d.item.book_id, &drafts, &index)?);
        }
        deps.push(found);
        let parent = match &d.parent_title {
            Some(title) => match reader.find(title, &d.item.book_id) {
                Found::Note(id) => index.get(id.as_str()).copied().filter(|&p| p != ix),
                _ => None,
            },
            None => None,
        };
        parents.push(parent);
    }

    // Loops among the notes of the plan.
    let edges: Vec<Vec<usize>> = deps
        .iter()
        .map(|list| {
            list.iter()
                .filter_map(|dep| match &dep.target {
                    DepTarget::Note(id) => index.get(id.as_str()).copied(),
                    _ => None,
                })
                .collect()
        })
        .collect();
    let comp = components(&edges);
    for (ix, list) in deps.iter_mut().enumerate() {
        for dep in list.iter_mut() {
            if let DepTarget::Note(id) = &dep.target
                && let Some(&to) = index.get(id.as_str())
                && comp[to] == comp[ix]
            {
                dep.circular = true;
            }
        }
    }
    let cycles: Vec<Vec<String>> = cycles(&edges, &comp)
        .into_iter()
        .map(|path| {
            path.into_iter()
                .map(|ix| drafts[ix].item.note_id.clone())
                .collect()
        })
        .collect();

    // Progress.
    let nodes: Vec<Node> = drafts
        .iter()
        .map(|d| Node {
            tasks_done: d.tasks.0,
            tasks_total: d.tasks.1,
            done: d.item.done,
            dropped: d.item.dropped,
        })
        .collect();
    let progress = rollup(&nodes, &parents);

    // Who blocks whom.
    let mut blocking: Vec<Vec<String>> = vec![Vec::new(); drafts.len()];
    for (ix, list) in deps.iter().enumerate() {
        for dep in list.iter().filter(|dep| !dep.circular) {
            if let DepTarget::Note(id) = &dep.target
                && let Some(&target) = index.get(id.as_str())
                && !blocking[target].contains(&drafts[ix].item.note_id)
            {
                blocking[target].push(drafts[ix].item.note_id.clone());
            }
        }
    }

    let mut items = Vec::with_capacity(drafts.len());
    for (ix, mut d) in drafts.into_iter().enumerate() {
        let list = std::mem::take(&mut deps[ix]);
        d.item.blocked = !d.item.locked && list.iter().any(holds_back);
        d.item.blocked_by = list;
        d.item.blocking = std::mem::take(&mut blocking[ix]);
        d.item.progress = progress[ix];
        items.push(d.item);
    }
    // A parent can come later in the list: name each once all are in.
    let ids_by_index: Vec<String> = items.iter().map(|i| i.note_id.clone()).collect();
    for (item, parent) in items.iter_mut().zip(&parents) {
        item.parent = parent.map(|p| ids_by_index[p].clone());
    }
    Ok(Plan {
        roles: first_roles,
        items,
        cycles,
        truncated,
    })
}

/// Whether a link keeps its note waiting: the target is a note that isn't
/// done, or one the reader can't see. A missing note and a loop don't.
fn holds_back(dep: &Dependency) -> bool {
    if dep.circular {
        return false;
    }
    match &dep.target {
        DepTarget::Note(_) => !dep.done,
        DepTarget::Missing(_) => false,
        DepTarget::NotShared => true,
    }
}

/// The plan of one note's notebook (and the notebooks inside it), and the
/// note's place in it: what the inspector shows. `None` when the note isn't
/// there or its notebook has no plan fields.
pub fn note_plan(store: &Store, note_id: &str) -> Result<Option<PlanItem>> {
    let Some(note) = store.note(note_id)? else {
        return Ok(None);
    };
    let plan = plan(
        store,
        &PlanQuery {
            books: vec![note.book_id.clone()],
            include_children: true,
            scope: None,
        },
    )?;
    if !plan.roles.any() {
        return Ok(None);
    }
    Ok(plan.items.into_iter().find(|item| item.note_id == note_id))
}

/// The notebooks a plan reads, in order and without repeats: the asked-for
/// ones, each followed by the ones inside it when asked, all within the
/// scope.
fn books_in_plan(books: &[kanso_core::Book], query: &PlanQuery) -> Vec<String> {
    let mut out: Vec<String> = Vec::new();
    let mut seen: HashSet<String> = HashSet::new();
    let allowed = |id: &str| {
        query
            .scope
            .as_ref()
            .is_none_or(|scope| scope.iter().any(|s| s == id))
    };
    for root in &query.books {
        let mut queue = VecDeque::from([root.clone()]);
        while let Some(id) = queue.pop_front() {
            if !seen.insert(id.clone()) {
                continue;
            }
            if allowed(&id) && books.iter().any(|b| b.id == id) {
                out.push(id.clone());
            }
            if query.include_children {
                queue.extend(
                    books
                        .iter()
                        .filter(|b| b.parent_book_id.as_deref() == Some(id.as_str()))
                        .map(|b| b.id.clone()),
                );
            }
        }
    }
    out
}

/// The top notebook each notebook is inside (itself for a top one), for
/// telling which notes are in the same tree.
fn book_roots(books: &[kanso_core::Book]) -> HashMap<String, String> {
    let parent: HashMap<&str, &str> = books
        .iter()
        .filter_map(|b| Some((b.id.as_str(), b.parent_book_id.as_deref()?)))
        .collect();
    books
        .iter()
        .map(|b| {
            let mut at = b.id.as_str();
            // A chain longer than the notebooks there are is a loop.
            for _ in 0..books.len() {
                match parent.get(at) {
                    Some(up) => at = up,
                    None => break,
                }
            }
            (b.id.clone(), at.to_owned())
        })
        .collect()
}

fn title_index(store: &Store) -> Result<HashMap<String, Vec<(String, String)>>> {
    let mut index: HashMap<String, Vec<(String, String)>> = HashMap::new();
    for (id, title, book) in store.note_titles_with_books()? {
        let norm = normalize_title(&title);
        if !norm.is_empty() {
            index.entry(norm).or_default().push((id, book));
        }
    }
    Ok(index)
}

/// A note read for the plan, with the words that point at other notes.
struct Draft {
    item: PlanItem,
    /// The titles it waits for.
    dep_titles: Vec<String>,
    /// The title of the note it belongs to.
    parent_title: Option<String>,
    /// Tasks done, of all.
    tasks: (u32, u32),
}

/// What a note says, as far as the plan reads: a locked note says nothing.
fn draft(note: &Note, roles: &PlanRoles, locked: bool) -> Draft {
    let dropped = note.status == NoteStatus::Dropped;
    let mut item = PlanItem {
        note_id: note.id.clone(),
        title: note.title.clone(),
        book_id: note.book_id.clone(),
        locked,
        start: None,
        end: None,
        priority: None,
        milestone: false,
        done: false,
        dropped,
        parent: None,
        blocked_by: Vec::new(),
        blocking: Vec::new(),
        blocked: false,
        progress: Progress::default(),
    };
    if locked {
        item.title = LOCKED_TITLE.to_owned();
        return Draft {
            item,
            dep_titles: Vec::new(),
            parent_title: None,
            tasks: (0, 0),
        };
    }
    let props = properties::parse(&note.body);
    let value_of = |def: &Option<PropertyDef>| {
        def.as_ref()
            .and_then(|def| properties::get(&props, &def.key))
            .filter(|v| !v.is_raw())
    };
    item.start = value_of(&roles.start).and_then(plan_date);
    item.end = value_of(&roles.end).and_then(plan_date);
    item.priority = roles.priority.as_ref().and_then(|def| {
        let value = value_of(&roles.priority)?;
        let text = value.text();
        let at = def.options.iter().position(|o| *o == text.trim())?;
        Some((at, def.options[at].clone()))
    });
    item.milestone = is_milestone(&props, roles);
    item.done = is_done(note.status, &props, roles);
    let counts = count_tasks(&note.body);
    Draft {
        dep_titles: value_of(&roles.blocked_by)
            .map(link_targets)
            .unwrap_or_default(),
        parent_title: value_of(&roles.parent)
            .map(link_targets)
            .and_then(|titles| titles.into_iter().next()),
        tasks: (counts.checked, counts.total),
        item,
    }
}

/// A date, date-time or zoned date-time value as the plan keeps it.
fn plan_date(value: &Value) -> Option<PlanDate> {
    match value {
        Value::Date(text) => Some(PlanDate {
            date: Date::parse_iso(text)?,
            time: None,
            zone: None,
        }),
        Value::DateTime(text) => {
            let at = zoned::parse_local(text)?;
            Some(PlanDate {
                date: at.date,
                time: Some((at.hour, at.minute)),
                zone: None,
            })
        }
        Value::DateTimeZone(text) => {
            let at = zoned::parse_zoned(text)?;
            Some(PlanDate {
                date: at.local.date,
                time: Some((at.local.hour, at.local.minute)),
                zone: Some(at.zone),
            })
        }
        _ => None,
    }
}

/// Where a title points.
enum Found {
    Note(String),
    Missing,
    NotShared,
}

/// A note outside the plan that something waits for.
struct Looked {
    title: String,
    done: bool,
}

struct Reader<'a> {
    store: &'a Store,
    /// Whether the reader may see a note.
    visible: &'a dyn Fn(&str) -> bool,
    roles: HashMap<String, PlanRoles>,
    scope: Option<HashSet<String>>,
    titles: HashMap<String, Vec<(String, String)>>,
    roots: HashMap<String, String>,
    looked: HashMap<String, Looked>,
    locked_books: HashSet<String>,
}

impl Reader<'_> {
    /// The plan fields of `book`, read once.
    fn roles_of(&mut self, book: &str) -> Result<PlanRoles> {
        if let Some(roles) = self.roles.get(book) {
            return Ok(roles.clone());
        }
        let spec = self.store.notebook_plan(book)?;
        let defs = self.store.notebook_properties(book)?;
        let roles = resolve_roles(spec.as_ref(), &defs);
        self.roles.insert(book.to_owned(), roles.clone());
        Ok(roles)
    }

    fn visible_book(&self, book: &str) -> bool {
        self.scope.as_ref().is_none_or(|scope| scope.contains(book))
    }

    /// The note `title` names from a note in `from`: one in the same tree of
    /// notebooks first, then the first made anywhere the reader may see.
    fn find(&self, title: &str, from: &str) -> Found {
        let Some(candidates) = self.titles.get(&normalize_title(title)) else {
            return Found::Missing;
        };
        let visible = || {
            candidates
                .iter()
                .filter(|(id, book)| self.visible_book(book) && (self.visible)(id))
        };
        let root = self.roots.get(from);
        let same_tree = visible().find(|(_, book)| root.is_some() && self.roots.get(book) == root);
        match same_tree.or_else(|| visible().next()) {
            Some((id, _)) => Found::Note(id.clone()),
            None => Found::NotShared,
        }
    }

    fn dependency(
        &mut self,
        title: &str,
        from: &str,
        drafts: &[Draft],
        index: &HashMap<&str, usize>,
    ) -> Result<Dependency> {
        Ok(match self.find(title, from) {
            Found::Missing => Dependency {
                target: DepTarget::Missing(title.to_owned()),
                title: title.to_owned(),
                done: false,
                circular: false,
            },
            Found::NotShared => Dependency {
                target: DepTarget::NotShared,
                title: NOT_SHARED_TITLE.to_owned(),
                done: false,
                circular: false,
            },
            Found::Note(id) => {
                let (title, done) = match index.get(id.as_str()) {
                    Some(&ix) => {
                        let item = &drafts[ix].item;
                        (item.title.clone(), item.done || item.dropped)
                    }
                    None => {
                        let looked = self.look(&id)?;
                        (looked.title.clone(), looked.done)
                    }
                };
                Dependency {
                    target: DepTarget::Note(id),
                    title,
                    done,
                    circular: false,
                }
            }
        })
    }

    /// A note outside the plan, read for its title and whether it is done.
    fn look(&mut self, id: &str) -> Result<&Looked> {
        if !self.looked.contains_key(id) {
            let looked = match self.store.note(id)? {
                Some(note) => {
                    let sealed = self.locked_books.contains(&note.book_id) || note.is_locked();
                    let roles = self.roles_of(&note.book_id)?;
                    let d = draft(&note, &roles, sealed);
                    Looked {
                        title: d.item.title,
                        done: d.item.done || d.item.dropped,
                    }
                }
                None => Looked {
                    title: String::new(),
                    done: true,
                },
            };
            self.looked.insert(id.to_owned(), looked);
        }
        Ok(&self.looked[id])
    }
}

// MARK: Loops and roll-up

/// The strongly connected components of a graph: the component each node is
/// in. Two notes that wait for each other, directly or through others, are
/// in one. Iterative, so a long chain can't overflow the stack.
pub(crate) fn components(edges: &[Vec<usize>]) -> Vec<usize> {
    const UNSEEN: usize = usize::MAX;
    let n = edges.len();
    let mut index = vec![UNSEEN; n];
    let mut low = vec![0usize; n];
    let mut on_stack = vec![false; n];
    let mut comp = vec![UNSEEN; n];
    let mut stack: Vec<usize> = Vec::new();
    let (mut counter, mut components) = (0usize, 0usize);
    for root in 0..n {
        if index[root] != UNSEEN {
            continue;
        }
        index[root] = counter;
        low[root] = counter;
        counter += 1;
        stack.push(root);
        on_stack[root] = true;
        // Each frame: the node and the next of its edges to follow.
        let mut work: Vec<(usize, usize)> = vec![(root, 0)];
        while let Some(&(v, next)) = work.last() {
            if let Some(&w) = edges[v].get(next) {
                if let Some(top) = work.last_mut() {
                    top.1 += 1;
                }
                if index[w] == UNSEEN {
                    index[w] = counter;
                    low[w] = counter;
                    counter += 1;
                    stack.push(w);
                    on_stack[w] = true;
                    work.push((w, 0));
                } else if on_stack[w] {
                    low[v] = low[v].min(index[w]);
                }
            } else {
                work.pop();
                if low[v] == index[v] {
                    while let Some(w) = stack.pop() {
                        on_stack[w] = false;
                        comp[w] = components;
                        if w == v {
                            break;
                        }
                    }
                    components += 1;
                }
                if let Some(&(parent, _)) = work.last() {
                    low[parent] = low[parent].min(low[v]);
                }
            }
        }
    }
    comp
}

/// One loop for each group of notes that wait for one another: the shortest
/// way round from the group's first note, as the notes in the order each
/// waits for the next (the last waits for the first).
pub(crate) fn cycles(edges: &[Vec<usize>], comp: &[usize]) -> Vec<Vec<usize>> {
    let mut seen: HashSet<usize> = HashSet::new();
    let mut out = Vec::new();
    for start in 0..edges.len() {
        if !seen.insert(comp[start]) {
            continue;
        }
        let looped =
            edges[start].contains(&start) || edges[start].iter().any(|&w| comp[w] == comp[start]);
        if !looped {
            continue;
        }
        if edges[start].contains(&start) {
            out.push(vec![start]);
            continue;
        }
        // The shortest path from `start` back to itself within its group.
        let mut before: HashMap<usize, usize> = HashMap::new();
        let mut visited: HashSet<usize> = HashSet::from([start]);
        let mut queue = VecDeque::from([start]);
        let mut path = vec![start];
        'search: while let Some(v) = queue.pop_front() {
            for &w in &edges[v] {
                if comp[w] != comp[start] {
                    continue;
                }
                if w == start {
                    let mut walk = vec![v];
                    let mut at = v;
                    while at != start {
                        at = before[&at];
                        walk.push(at);
                    }
                    walk.reverse();
                    path = walk;
                    break 'search;
                }
                if visited.insert(w) {
                    before.insert(w, v);
                    queue.push_back(w);
                }
            }
        }
        out.push(path);
    }
    out
}

/// What the roll-up reads of a note.
#[derive(Clone, Copy, Debug)]
pub(crate) struct Node {
    pub tasks_done: u32,
    pub tasks_total: u32,
    pub done: bool,
    pub dropped: bool,
}

/// The progress of every note: its own tasks, and under it each child note
/// (one item that is done when the child is) with the child's tasks and
/// children, down to [`MAX_DEPTH`]. A dropped note counts for nothing and
/// its own children are not followed. `parents[i]` is the node `i` belongs
/// to. Iterative, with each walk keeping the notes it has seen, so any
/// graph, loops included, ends.
pub(crate) fn rollup(nodes: &[Node], parents: &[Option<usize>]) -> Vec<Progress> {
    let mut children: Vec<Vec<usize>> = vec![Vec::new(); nodes.len()];
    for (child, parent) in parents.iter().enumerate() {
        if let Some(parent) = parent.filter(|&p| p != child) {
            children[parent].push(child);
        }
    }
    (0..nodes.len())
        .map(|root| {
            let own = nodes[root];
            let mut progress = Progress {
                done: own.tasks_done,
                total: own.tasks_total,
                child_notes: 0,
                tasks: own.tasks_total,
            };
            let mut seen: HashSet<usize> = HashSet::from([root]);
            let mut work: Vec<(usize, usize)> = children[root].iter().map(|&c| (c, 1)).collect();
            while let Some((at, depth)) = work.pop() {
                if depth > MAX_DEPTH || !seen.insert(at) || nodes[at].dropped {
                    continue;
                }
                let node = nodes[at];
                progress.child_notes += 1;
                progress.total += 1 + node.tasks_total;
                progress.done += u32::from(node.done) + node.tasks_done;
                progress.tasks += node.tasks_total;
                work.extend(children[at].iter().map(|&c| (c, depth + 1)));
            }
            progress
        })
        .collect()
}

// MARK: Summary

/// A notebook's plan in one line. `today` is the local day.
pub fn summary(plan: &Plan, today: Date) -> PlanSummary {
    let live: Vec<&PlanItem> = plan.items.iter().filter(|item| !item.dropped).collect();
    let done = live.iter().filter(|item| item.done).count() as u32;
    let blocked = live
        .iter()
        .filter(|item| item.blocked && !item.done)
        .count() as u32;
    let next_milestone = live
        .iter()
        .filter(|item| item.milestone && !item.done && !item.locked)
        .filter_map(|item| {
            let day = item.end.as_ref().or(item.start.as_ref())?.date;
            (day >= today).then(|| (day, item.title.clone()))
        })
        .min()
        .map(|(date, title)| NextMilestone {
            days: date.to_days() - today.to_days(),
            title,
            date,
        });
    let text = plan.roles.any().then(|| {
        let mut line = format!("{done} of {} done", live.len());
        if blocked > 0 {
            line.push_str(&format!(" · {blocked} blocked"));
        }
        if let Some(next) = &next_milestone {
            let when = match next.days {
                0 => "today".to_owned(),
                1 => "tomorrow".to_owned(),
                n => format!("in {n} days"),
            };
            line.push_str(&format!(" · next milestone {} {when}", next.title));
        }
        line
    });
    PlanSummary {
        done,
        total: live.len() as u32,
        blocked,
        next_milestone,
        text,
    }
}

// MARK: Moving dates

/// The day a date value is on, whatever its kind; `None` for a value that
/// isn't a well-formed date.
fn day_of(value: &Value) -> Option<Date> {
    plan_date(value).map(|d| d.date)
}

/// `day` as a fresh value for a property of type `kind`, for a note that has
/// none: a time of day starts at midnight, and a zone is UTC.
fn fresh(kind: PropertyType, day: Date) -> Value {
    match kind {
        PropertyType::DateTime => Value::DateTime(format!("{}T00:00", day.iso())),
        PropertyType::DateTimeZone => Value::DateTimeZone(format!("{}T00:00 UTC", day.iso())),
        _ => Value::Date(day.iso()),
    }
}

/// The value of `def` in `props` on `day`: the one it has, moved (so its time
/// and zone stay), or a fresh one when it has none that is a date.
fn on_day(props: &[(String, Value)], def: &PropertyDef, day: Date) -> Value {
    properties::get(props, &def.key)
        .and_then(|value| move_value(value, day))
        .unwrap_or_else(|| fresh(def.kind, day))
}

/// `body` with its dates changed as `edit` says, for a notebook with `roles`;
/// `None` when nothing changes. Pure.
pub fn edited_body(body: &str, roles: &PlanRoles, edit: &DateEdit) -> Option<String> {
    let props = properties::parse(body);
    let current = |def: &Option<PropertyDef>| {
        def.as_ref()
            .and_then(|def| properties::get(&props, &def.key))
            .and_then(day_of)
    };
    let (start_day, end_day) = (current(&roles.start), current(&roles.end));
    // (role, the day to write); a role the notebook lacks is not written.
    let mut writes: Vec<(&PropertyDef, Option<Date>)> = Vec::new();
    fn push<'a>(
        writes: &mut Vec<(&'a PropertyDef, Option<Date>)>,
        def: &'a Option<PropertyDef>,
        day: Option<Date>,
    ) {
        if let Some(def) = def {
            writes.push((def, day));
        }
    }
    match edit {
        DateEdit::Move(days) => {
            push(
                &mut writes,
                &roles.start,
                start_day.map(|d| d.add_days(*days)),
            );
            push(&mut writes, &roles.end, end_day.map(|d| d.add_days(*days)));
        }
        DateEdit::Start(day) => {
            let day = end_day.map_or(*day, |end| (*day).min(end));
            push(&mut writes, &roles.start, Some(day));
        }
        DateEdit::End(day) => {
            let day = start_day.map_or(*day, |start| (*day).max(start));
            push(&mut writes, &roles.end, Some(day));
        }
        DateEdit::Set(day) => {
            push(&mut writes, &roles.start, Some(*day));
            push(&mut writes, &roles.end, Some(*day));
        }
        DateEdit::Clear => {
            push(&mut writes, &roles.start, None);
            push(&mut writes, &roles.end, None);
        }
    }
    let mut out = body.to_owned();
    for (def, day) in writes {
        let value = match (edit, day) {
            // Clearing leaves out a property the note never had.
            (DateEdit::Clear, _) if properties::get(&props, &def.key).is_none() => continue,
            (DateEdit::Clear, _) => Value::Text(String::new()),
            (_, Some(day)) => on_day(&props, def, day),
            // A date the note doesn't have can't be moved.
            (_, None) => continue,
        };
        out = properties::set_property(&out, &def.key, &value);
    }
    (out != body).then_some(out)
}

/// Changes the dates of note `note_id` as `edit` says, in one write that
/// reads the note as it is when the write starts. Time and zone are kept as
/// [`move_value`] keeps them. Returns what puts the note back
/// ([`Store::undo_note_property`]), `None` when nothing changed. A notebook
/// with neither a start nor an end is refused.
pub fn move_dates(
    store: &Store,
    note_id: &str,
    edit: &DateEdit,
    now_ms: i64,
    origin: Origin,
) -> Result<Option<PropertyEdit>> {
    let note = store.note(note_id)?.ok_or(StoreError::NotFound)?;
    let spec = store.notebook_plan(&note.book_id)?;
    let defs = store.notebook_properties(&note.book_id)?;
    let roles = resolve_roles(spec.as_ref(), &defs);
    if roles.start.is_none() && roles.end.is_none() {
        return Err(StoreError::Invalid(
            "This notebook has no start or end property.".into(),
        ));
    }
    let written = store.edit_note_body(note_id, now_ms, origin, |body| {
        edited_body(body, &roles, edit)
    })?;
    Ok(written.changed.then_some(written))
}

#[cfg(test)]
#[path = "plan_tests.rs"]
mod tests;
