//! A notebook's plan on the phone: the Plan settings sheet and what saving
//! it writes, a note's blocked-by, blocking and progress rows, and the
//! summary line of a notebook's home.
//!
//! The rules are `kanso_core::plan` (which property can play which role,
//! what a role defaults to) and `kanso_engine::plan` (what a notebook's
//! notes wait for, and how much is done); this puts them in the words and
//! rows the shell draws. A locked note is read as the engine reads it: a
//! title and nothing else.

use std::collections::HashMap;

use kanso_core::links::normalize_title;
use kanso_core::plan::{self, DEFAULT_BLOCKED_BY, DoneRule, PlanSpec, Role, link_targets, resolve};
use kanso_core::properties::{self, Value};
use kanso_core::schema::{PropertyDef, PropertyType};
use kanso_engine::plan::{DepTarget, LOCKED_TITLE, Plan, PlanItem, PlanQuery};
use kanso_store::{Origin, Store};

use crate::boundary::guard;
use crate::errors::KansoError;
use crate::library::Library;
use crate::plan_model::{
    NotePlan, PlanDoneRow, PlanDraft, PlanLink, PlanLinkState, PlanNoteChoice, PlanPick, PlanRole,
    PlanRolePick, PlanRoleRow, PlanSelect, PlanSettings,
};
use crate::tasks::local_now;

/// The subtitle of Plan settings.
pub const PLAN_SUBTITLE: &str =
    "Which of this notebook's properties the board, Timeline and progress read.";

/// Most notes the Add… picker offers at once.
const MAX_CHOICES: usize = 50;

const ROLES: [PlanRole; 6] = [
    PlanRole::Start,
    PlanRole::End,
    PlanRole::Priority,
    PlanRole::BlockedBy,
    PlanRole::Parent,
    PlanRole::Milestone,
];

fn core_role(role: PlanRole) -> Role {
    match role {
        PlanRole::Start => Role::Start,
        PlanRole::End => Role::End,
        PlanRole::Priority => Role::Priority,
        PlanRole::BlockedBy => Role::BlockedBy,
        PlanRole::Parent => Role::Parent,
        PlanRole::Milestone => Role::Milestone,
    }
}

/// What a role's row says under its label.
fn help(role: PlanRole) -> &'static str {
    match role {
        PlanRole::Start => "When work on a note begins.",
        PlanRole::End => "When a note is due.",
        PlanRole::Priority => "A select whose options run from highest to lowest.",
        PlanRole::BlockedBy => "Links to the notes this one waits for.",
        PlanRole::Parent => "A link to the note this one belongs to.",
        PlanRole::Milestone => "Yes marks a milestone.",
    }
}

/// The words under "Done when".
const DONE_HELP: &str = "Which values mean a note is finished. A completed status always counts.";

fn usual_key(role: PlanRole) -> &'static str {
    core_role(role).default_key().unwrap_or_default()
}

/// The property "New property…" makes for a role: its usual key and a type
/// that fits.
fn usual_def(role: PlanRole) -> PropertyDef {
    let (kind, options) = match role {
        PlanRole::Start | PlanRole::End => (PropertyType::Date, Vec::new()),
        PlanRole::Priority => (
            PropertyType::Select,
            vec!["High".to_owned(), "Medium".to_owned(), "Low".to_owned()],
        ),
        PlanRole::BlockedBy => (PropertyType::List, Vec::new()),
        PlanRole::Parent => (PropertyType::Text, Vec::new()),
        PlanRole::Milestone => (PropertyType::Bool, Vec::new()),
    };
    PropertyDef {
        key: usual_key(role).to_owned(),
        kind,
        options,
    }
}

fn named(spec: &PlanSpec, role: PlanRole) -> Option<&String> {
    match role {
        PlanRole::Start => spec.start.as_ref(),
        PlanRole::End => spec.end.as_ref(),
        PlanRole::Priority => spec.priority.as_ref(),
        PlanRole::BlockedBy => spec.blocked_by.as_ref(),
        PlanRole::Parent => spec.parent.as_ref(),
        PlanRole::Milestone => spec.milestone.as_ref(),
    }
}

fn set_named(spec: &mut PlanSpec, role: PlanRole, key: Option<String>) {
    match role {
        PlanRole::Start => spec.start = key,
        PlanRole::End => spec.end = key,
        PlanRole::Priority => spec.priority = key,
        PlanRole::BlockedBy => spec.blocked_by = key,
        PlanRole::Parent => spec.parent = key,
        PlanRole::Milestone => spec.milestone = key,
    }
}

fn find<'a>(defs: &'a [PropertyDef], key: &str) -> Option<&'a PropertyDef> {
    defs.iter()
        .find(|def| def.key.eq_ignore_ascii_case(key.trim()))
}

fn resolved(roles: &plan::PlanRoles, role: PlanRole) -> Option<&PropertyDef> {
    match role {
        PlanRole::Start => roles.start.as_ref(),
        PlanRole::End => roles.end.as_ref(),
        PlanRole::Priority => roles.priority.as_ref(),
        PlanRole::BlockedBy => roles.blocked_by.as_ref(),
        PlanRole::Parent => roles.parent.as_ref(),
        PlanRole::Milestone => roles.milestone.as_ref(),
    }
}

impl Library {
    pub(crate) fn book_name(&self, book_id: &str) -> Result<String, KansoError> {
        self.inner
            .store
            .books()?
            .into_iter()
            .find(|book| book.id == book_id)
            .map(|book| book.name)
            .ok_or(KansoError::NotFound)
    }

    /// Plan settings for notebook `book_id`: each role with the property
    /// that plays it now (the usual name when the notebook names none and
    /// has that property), the properties that could, and the done rule.
    pub fn plan_settings(&self, book_id: &str) -> Result<PlanSettings, KansoError> {
        guard(|| {
            let store = &self.inner.store;
            let name = self.book_name(book_id)?;
            let defs = store.notebook_properties(book_id)?;
            let spec = store.notebook_plan(book_id)?;
            let roles = resolve(spec.as_ref(), &defs);
            let rows = ROLES
                .into_iter()
                .map(|role| {
                    let wanted = spec.as_ref().and_then(|spec| named(spec, role));
                    let def = resolved(&roles, role);
                    PlanRoleRow {
                        role,
                        label: core_role(role).label().to_owned(),
                        help: help(role).to_owned(),
                        key: wanted.cloned().or_else(|| def.map(|def| def.key.clone())),
                        missing: wanted.is_some() && def.is_none(),
                        candidates: defs
                            .iter()
                            .filter(|def| plan::fits(core_role(role), def.kind))
                            .map(|def| def.key.clone())
                            .collect(),
                        usual_key: usual_key(role).to_owned(),
                    }
                })
                .collect();
            let rule = spec.as_ref().and_then(|spec| spec.done.as_ref());
            let done = PlanDoneRow {
                label: Role::Done.label().to_owned(),
                help: DONE_HELP.to_owned(),
                key: rule.map(|rule| rule.key.clone()),
                missing: rule.is_some() && roles.done.is_none(),
                candidates: defs
                    .iter()
                    .filter(|def| def.kind == PropertyType::Select)
                    .map(|def| PlanSelect {
                        key: def.key.clone(),
                        options: def.options.clone(),
                    })
                    .collect(),
                values: roles
                    .done
                    .as_ref()
                    .map(|done| done.values.clone())
                    .unwrap_or_default(),
            };
            Ok(PlanSettings {
                book_id: book_id.to_owned(),
                name,
                subtitle: PLAN_SUBTITLE.to_owned(),
                rows,
                done,
            })
        })
    }

    /// The rows "Use the usual names" sets: each role to the property with
    /// its usual key, made when the notebook has none by that name (a
    /// property of that name whose type doesn't fit leaves the role off).
    /// The done rule stays as it is.
    pub fn plan_usual_names(&self, book_id: &str) -> Result<PlanDraft, KansoError> {
        guard(|| {
            let store = &self.inner.store;
            let defs = store.notebook_properties(book_id)?;
            let spec = store.notebook_plan(book_id)?;
            let roles = resolve(spec.as_ref(), &defs);
            let picks = ROLES
                .into_iter()
                .map(|role| {
                    let pick = match find(&defs, usual_key(role)) {
                        Some(def) if plan::fits(core_role(role), def.kind) => PlanPick::Key {
                            key: def.key.clone(),
                        },
                        Some(_) => PlanPick::Unset,
                        None => PlanPick::New,
                    };
                    PlanRolePick { role, pick }
                })
                .collect();
            Ok(PlanDraft {
                picks,
                done_key: roles.done.as_ref().map(|done| done.def.key.clone()),
                done_values: roles
                    .done
                    .as_ref()
                    .map(|done| done.values.clone())
                    .unwrap_or_default(),
            })
        })
    }

    /// Saves `draft` as notebook `book_id`'s plan fields, with the
    /// properties its "New property…" picks need, in one write. A refused
    /// draft ([`KansoError::Invalid`], in the core's words: "The property
    /// 'x' can't be the End: it isn't a date.") writes nothing.
    pub fn save_plan(&self, book_id: &str, draft: PlanDraft) -> Result<(), KansoError> {
        guard(|| {
            let store = &self.inner.store;
            let defs = store.notebook_properties(book_id)?;
            let mut spec = PlanSpec::default();
            let mut new_props: Vec<PropertyDef> = Vec::new();
            for PlanRolePick { role, pick } in draft.picks {
                let key = match pick {
                    PlanPick::Unset => None,
                    PlanPick::Key { key } => Some(key),
                    PlanPick::New => {
                        let def = usual_def(role);
                        if find(&defs, &def.key).is_none() {
                            new_props.push(def.clone());
                        }
                        Some(def.key)
                    }
                };
                set_named(&mut spec, role, key);
            }
            spec.done = draft.done_key.map(|key| DoneRule {
                key,
                values: draft.done_values,
            });
            store.set_plan(book_id, Some(&spec), new_props, Origin::Ui)?;
            Ok(())
        })
    }

    /// Note `id`'s plan: what it waits for and what waits for it, its
    /// progress, and the loop it is in. `None` when the note's notebook has
    /// no plan fields or the note is locked.
    pub fn note_plan(&self, id: &str) -> Result<Option<NotePlan>, KansoError> {
        guard(|| {
            let store = &self.inner.store;
            let Some(note) = store.note(id)? else {
                return Err(KansoError::NotFound);
            };
            let plan = kanso_engine::plan::plan(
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
            let Some(item) = plan.items.iter().find(|item| item.note_id == id) else {
                return Ok(None);
            };
            if item.locked {
                return Ok(None);
            }
            Ok(Some(note_plan_of(&plan, item)))
        })
    }

    /// The notes the Add… picker offers for note `id`'s blocked-by: those
    /// whose title has `query` in it (any, when empty), other than the note
    /// itself, the trash and the locked.
    pub fn plan_note_choices(
        &self,
        id: &str,
        query: &str,
    ) -> Result<Vec<PlanNoteChoice>, KansoError> {
        guard(|| {
            let store = &self.inner.store;
            let books: HashMap<String, String> = store
                .books()?
                .into_iter()
                .map(|book| (book.id, book.name))
                .collect();
            let locked_books = store.locked_books()?;
            let needle = normalize_title(query);
            let mut out = Vec::new();
            for (note_id, title, book_id) in store.note_titles_with_books()? {
                if out.len() >= MAX_CHOICES {
                    break;
                }
                if note_id == id
                    || title.trim().is_empty()
                    || !normalize_title(&title).contains(&needle)
                    || locked_books.contains(&book_id)
                    || store.note_is_locked(&note_id)?
                {
                    continue;
                }
                out.push(PlanNoteChoice {
                    notebook: books.get(&book_id).cloned().unwrap_or_default(),
                    id: note_id,
                    title,
                });
            }
            Ok(out)
        })
    }

    /// Makes note `id` wait for note `blocker_id`: `[[Title]]` joins its
    /// blocked-by property (made when the note has none yet). A note that
    /// already waits for it, the note itself, and a notebook with no
    /// blocked-by property are left alone ([`KansoError::Invalid`] for the
    /// last two).
    pub fn add_blocker(&self, id: &str, blocker_id: &str, now_ms: i64) -> Result<(), KansoError> {
        guard(|| {
            if id == blocker_id {
                return Err(KansoError::invalid("A note can't wait for itself."));
            }
            let store = &self.inner.store;
            let blocker = self.stored(blocker_id)?;
            let (def, _) = self.blocked_by_def(id)?;
            let link = format!("[[{}]]", blocker.title);
            let wanted = normalize_title(&blocker.title);
            store.edit_note_body(id, now_ms, Origin::Ui, |body| {
                let props = properties::parse(body);
                let current = properties::get(&props, &def.key);
                let waits = current.is_some_and(|value| {
                    link_targets(value)
                        .iter()
                        .any(|title| normalize_title(title) == wanted)
                });
                if waits {
                    return None;
                }
                let next = match (def.kind, current) {
                    (PropertyType::List, Some(Value::List(items))) => {
                        let mut items = items.clone();
                        items.push(Value::Text(link.clone()));
                        Value::List(items)
                    }
                    (PropertyType::List, _) => Value::List(vec![Value::Text(link.clone())]),
                    (_, Some(Value::Text(text))) if !text.trim().is_empty() => {
                        Value::Text(format!("{} {link}", text.trim()))
                    }
                    _ => Value::Text(link.clone()),
                };
                Some(properties::set_property(body, &def.key, &next))
            })?;
            Ok(())
        })
    }

    /// Takes the link to the note called `title` out of note `id`'s
    /// blocked-by property.
    pub fn remove_blocker(&self, id: &str, title: &str, now_ms: i64) -> Result<(), KansoError> {
        guard(|| {
            let store = &self.inner.store;
            let (def, _) = self.blocked_by_def(id)?;
            let wanted = normalize_title(title);
            let links_to = |text: &str| {
                link_targets(&Value::Text(text.to_owned()))
                    .iter()
                    .any(|target| normalize_title(target) == wanted)
            };
            store.edit_note_body(id, now_ms, Origin::Ui, |body| {
                let props = properties::parse(body);
                let next = match properties::get(&props, &def.key)? {
                    Value::List(items) => {
                        let kept: Vec<Value> = items
                            .iter()
                            .filter(|item| !matches!(item, Value::Text(text) if links_to(text)))
                            .cloned()
                            .collect();
                        if kept.len() == items.len() {
                            return None;
                        }
                        Value::List(kept)
                    }
                    Value::Text(text) => {
                        let kept = words_without_link(text, &wanted);
                        if kept == *text {
                            return None;
                        }
                        Value::Text(kept)
                    }
                    _ => return None,
                };
                Some(properties::set_property(body, &def.key, &next))
            })?;
            Ok(())
        })
    }

    /// The property that holds what note `id` waits for, and its notebook.
    fn blocked_by_def(&self, id: &str) -> Result<(PropertyDef, String), KansoError> {
        let store = &self.inner.store;
        let note = self.stored(id)?;
        if store.note_is_locked(id)? || store.locked_books()?.contains(&note.book_id) {
            return Err(KansoError::Locked);
        }
        let defs = store.notebook_properties(&note.book_id)?;
        let spec = store.notebook_plan(&note.book_id)?;
        resolve(spec.as_ref(), &defs)
            .blocked_by
            .map(|def| (def, note.book_id))
            .ok_or_else(|| {
                KansoError::invalid(format!(
                    "This notebook has no “{DEFAULT_BLOCKED_BY}” property to hold what a note waits for."
                ))
            })
    }
}

/// `text` with the `[[…]]` that names the title `wanted` (normalized) taken
/// out, and the spaces around it closed up.
fn words_without_link(text: &str, wanted: &str) -> String {
    let mut out = String::new();
    let mut rest = text;
    while let Some(start) = rest.find("[[") {
        let Some(len) = rest[start..].find("]]") else {
            break;
        };
        let end = start + len + 2;
        let inner = &rest[start + 2..end - 2];
        let title = inner.split('|').next().unwrap_or_default();
        out.push_str(&rest[..start]);
        if normalize_title(title) != wanted {
            out.push_str(&rest[start..end]);
        }
        rest = &rest[end..];
    }
    out.push_str(rest);
    out.split_whitespace().collect::<Vec<_>>().join(" ")
}

fn titles(plan: &Plan) -> HashMap<&str, &PlanItem> {
    plan.items
        .iter()
        .map(|item| (item.note_id.as_str(), item))
        .collect()
}

fn note_plan_of(plan: &Plan, item: &PlanItem) -> NotePlan {
    let by_id = titles(plan);
    let blocked_by = item
        .blocked_by
        .iter()
        .map(|dep| match &dep.target {
            DepTarget::Note(id) => PlanLink {
                note_id: Some(id.clone()),
                title: dep.title.clone(),
                state: if dep.done {
                    PlanLinkState::Done
                } else {
                    PlanLinkState::Open
                },
            },
            DepTarget::Missing(title) => PlanLink {
                note_id: None,
                title: title.clone(),
                state: PlanLinkState::Missing,
            },
            DepTarget::NotShared => PlanLink {
                note_id: None,
                title: dep.title.clone(),
                state: PlanLinkState::Hidden,
            },
        })
        .collect();
    let blocking = item
        .blocking
        .iter()
        .filter_map(|id| by_id.get(id.as_str()))
        .map(|other| PlanLink {
            note_id: Some(other.note_id.clone()),
            title: if other.locked {
                LOCKED_TITLE.to_owned()
            } else {
                other.title.clone()
            },
            state: if other.done {
                PlanLinkState::Done
            } else {
                PlanLinkState::Open
            },
        })
        .collect();
    let circular = plan
        .cycles
        .iter()
        .find(|cycle| cycle.contains(&item.note_id))
        .map(|cycle| {
            let at = cycle
                .iter()
                .position(|id| *id == item.note_id)
                .unwrap_or_default();
            let mut names: Vec<&str> = cycle[at..]
                .iter()
                .chain(&cycle[..at])
                .filter_map(|id| by_id.get(id.as_str()).map(|other| other.title.as_str()))
                .collect();
            if let Some(first) = names.first().copied() {
                names.push(first);
            }
            format!("Circular: {}", names.join(" → "))
        });
    NotePlan {
        blocked_by_key: plan.roles.blocked_by.as_ref().map(|def| def.key.clone()),
        blocked_by,
        blocking,
        circular,
        blocked: item.blocked,
        done: item.progress.done,
        total: item.progress.total,
        child_notes: item.progress.child_notes,
        tasks: item.progress.tasks,
    }
}

/// The one line of a notebook's home ("12 of 30 done · 3 blocked · next
/// milestone Beta in 6 days"), empty when it has no plan fields.
pub(crate) fn summary_line(store: &Store, book_id: &str) -> Result<String, KansoError> {
    let plan = kanso_engine::plan::plan(
        store,
        &PlanQuery {
            books: vec![book_id.to_owned()],
            include_children: true,
            scope: None,
        },
    )?;
    Ok(kanso_engine::plan::summary(&plan, local_now().date)
        .text
        .unwrap_or_default())
}
