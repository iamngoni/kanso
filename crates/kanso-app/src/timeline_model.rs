//! The Timeline without a window (`timeline_view.rs` draws it; #523): days
//! to pixels and back, the rows of a plan (grouped, folded, in order), where
//! each bar sits, the arrows between a note and what it waits for, which of
//! them run backwards, and what a drag or a key does to a note's dates.
//! Pure: everything here is arithmetic on [`PlanItem`]s, so the properties
//! hold for any dates a note can be given.

use std::collections::{HashMap, HashSet};
use std::ops::Range;

use kanso_core::dates::{Date, MONTHS};
use kanso_engine::plan::{DateEdit, DepTarget, PlanItem, Progress};

/// The height of a row of a note.
pub const ROW_HEIGHT: f32 = 32.;
/// The height of a group's header row.
pub const GROUP_HEIGHT: f32 = 30.;
/// The pinned title column.
pub const TITLE_WIDTH: f32 = 240.;
/// The height of the month band and of the day band of the header.
pub const BAND_HEIGHT: f32 = 22.;
/// The least a bar is drawn wide, so a day at the quarter's zoom is seen.
pub const MIN_BAR: f32 = 6.;
/// How wide the grip of a bar's edge is.
pub const EDGE: f32 = 6.;
/// A bar narrower than this has no edges to grab: only its body.
pub const MIN_RESIZABLE: f32 = 3. * EDGE;
/// The most days the axis spans, so far-off dates can't make it huge.
pub const MAX_AXIS_DAYS: i64 = 3600;
/// What a group's key starts with, so it is never a note's ID.
pub const GROUP_PREFIX: &str = "group:";

// MARK: Zoom and the axis

/// How wide a day is.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub enum Zoom {
    /// 40 px a day.
    Week,
    /// 14 px a day.
    Month,
    /// 5 px a day.
    Quarter,
}

impl Zoom {
    pub const ALL: [Zoom; 3] = [Zoom::Week, Zoom::Month, Zoom::Quarter];

    /// Pixels a day takes.
    pub fn px_per_day(self) -> f32 {
        match self {
            Zoom::Week => 40.,
            Zoom::Month => 14.,
            Zoom::Quarter => 5.,
        }
    }

    pub fn label(self) -> &'static str {
        match self {
            Zoom::Week => "Week",
            Zoom::Month => "Month",
            Zoom::Quarter => "Quarter",
        }
    }
}

/// The days the Timeline lays out left to right: `days` of them from the day
/// `first` (days since 1970-01-01), each [`Zoom::px_per_day`] wide.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Axis {
    pub first: i64,
    pub days: i64,
    pub zoom: Zoom,
}

impl Axis {
    /// An axis from `first` for `days` days.
    pub fn new(first: i64, days: i64, zoom: Zoom) -> Axis {
        Axis {
            first,
            days: days.max(1),
            zoom,
        }
    }

    /// An axis that holds every span and today, with a week before and a
    /// month after, starting on a Monday, at least `min_days` long and never
    /// longer than [`MAX_AXIS_DAYS`] (centred on today when it would be).
    pub fn covering(
        spans: impl IntoIterator<Item = (i64, i64)>,
        today: i64,
        zoom: Zoom,
        min_days: i64,
    ) -> Axis {
        let (mut lo, mut hi) = (today, today);
        for (start, end) in spans {
            lo = lo.min(start);
            hi = hi.max(end);
        }
        let mut first = lo - 7;
        let mut last = hi + 28;
        let half = MAX_AXIS_DAYS / 2;
        first = first.max(today - half);
        last = last.min(today + half);
        // Start on a Monday, as the weeks of the header do.
        first -= Date::from_days(first).weekday() as i64;
        let days = (last - first + 1).max(min_days).min(MAX_AXIS_DAYS);
        Axis::new(first, days, zoom)
    }

    pub fn px(&self) -> f32 {
        self.zoom.px_per_day()
    }

    /// The width of the whole axis.
    pub fn width(&self) -> f32 {
        self.days as f32 * self.px()
    }

    /// The left edge of `day`.
    pub fn x_of(&self, day: i64) -> f32 {
        (day - self.first) as f32 * self.px()
    }

    /// The day under `x`: the day whose column holds it.
    pub fn day_at(&self, x: f32) -> i64 {
        self.first + (x / self.px()).floor() as i64
    }

    /// The first day and the day after the last.
    pub fn range(&self) -> Range<i64> {
        self.first..self.first + self.days
    }

    /// The days that show between `left` and `left + width` px.
    pub fn visible_days(&self, left: f32, width: f32) -> Range<i64> {
        let from = self.day_at(left.max(0.)).max(self.first);
        let to = (self.day_at((left + width).max(0.)) + 1).min(self.first + self.days);
        from..to.max(from)
    }
}

/// A mark on the header: a month, a week or a day.
#[derive(Clone, Debug, PartialEq)]
pub struct Tick {
    pub x: f32,
    pub width: f32,
    pub label: String,
    /// The first day it covers.
    pub day: i64,
    /// A Saturday or Sunday (day ticks only).
    pub weekend: bool,
}

const WEEKDAYS: [&str; 7] = ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"];

/// "Dec 12".
pub fn date_label(date: Date) -> String {
    format!("{} {}", &MONTHS[date.month as usize - 1][..3], date.day)
}

/// The months among `days`, as bands: "May 2026", or "May" when narrow.
pub fn month_ticks(axis: &Axis, days: Range<i64>) -> Vec<Tick> {
    let mut ticks = Vec::new();
    if days.is_empty() {
        return ticks;
    }
    let mut month = Date::from_days(days.start);
    month.day = 1;
    let axis_range = axis.range();
    loop {
        let start = month.to_days();
        if start >= days.end {
            break;
        }
        let next = if month.month == 12 {
            Date {
                year: month.year + 1,
                month: 1,
                day: 1,
            }
        } else {
            Date {
                year: month.year,
                month: month.month + 1,
                day: 1,
            }
        };
        let from = start.max(axis_range.start);
        let to = next.to_days().min(axis_range.end);
        if to > from {
            let width = (to - from) as f32 * axis.px();
            let name = MONTHS[month.month as usize - 1];
            let label = if width >= 96. {
                format!("{name} {}", month.year)
            } else if width >= 44. {
                name[..3].to_owned()
            } else {
                String::new()
            };
            ticks.push(Tick {
                x: axis.x_of(from),
                width,
                label,
                day: from,
                weekend: false,
            });
        }
        month = next;
    }
    ticks
}

/// The marks under the months among `days`: a tick a day at the week's
/// zoom ("Th 28"), a tick a week (the day of the month it starts on) at the
/// others. `week_start` is 0 for Monday through 6 for Sunday.
pub fn day_ticks(axis: &Axis, days: Range<i64>, week_start: usize) -> Vec<Tick> {
    let axis_range = axis.range();
    let from = days.start.max(axis_range.start);
    let to = days.end.min(axis_range.end);
    let mut ticks = Vec::new();
    match axis.zoom {
        Zoom::Week => {
            for day in from..to {
                let date = Date::from_days(day);
                ticks.push(Tick {
                    x: axis.x_of(day),
                    width: axis.px(),
                    label: format!("{} {}", WEEKDAYS[date.weekday()], date.day),
                    day,
                    weekend: date.weekday() >= 5,
                });
            }
        }
        Zoom::Month | Zoom::Quarter => {
            let mut day = from;
            // Back to the week's first day, so a week that began before the
            // window still has its tick.
            let back = (Date::from_days(day).weekday() + 7 - week_start % 7) % 7;
            day -= back as i64;
            while day < to {
                let start = day.max(axis_range.start);
                let end = (day + 7).min(axis_range.end);
                if end > start {
                    ticks.push(Tick {
                        x: axis.x_of(start),
                        width: (end - start) as f32 * axis.px(),
                        label: Date::from_days(day).day.to_string(),
                        day,
                        weekend: false,
                    });
                }
                day += 7;
            }
        }
    }
    ticks
}

// MARK: Spans and bars

/// The days a note covers, first to last inclusive: its start to its end; a
/// note with only one of them is that one day. `None` for a note with no
/// dates, a locked one (its dates aren't read) and a dropped one.
pub fn item_span(item: &PlanItem) -> Option<(i64, i64)> {
    if item.locked || item.dropped {
        return None;
    }
    let start = item.start.as_ref().map(|d| d.date.to_days());
    let end = item.end.as_ref().map(|d| d.date.to_days());
    match (start, end) {
        (Some(s), Some(e)) => Some((s.min(e), s.max(e))),
        (Some(day), None) | (None, Some(day)) => Some((day, day)),
        (None, None) => None,
    }
}

/// Where a bar is drawn: left edge and width on the axis. A one-day bar is a
/// day wide, but never narrower than [`MIN_BAR`].
pub fn bar_x(axis: &Axis, span: (i64, i64)) -> (f32, f32) {
    let width = ((span.1 - span.0 + 1) as f32 * axis.px()).max(MIN_BAR);
    (axis.x_of(span.0), width)
}

/// How far into a bar `progress` fills it: the done share of its length.
pub fn fill_width(width: f32, progress: Progress) -> f32 {
    if progress.total == 0 {
        0.
    } else {
        width * (progress.done as f32 / progress.total as f32).clamp(0., 1.)
    }
}

// MARK: Rows

/// How the rows are grouped.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum GroupBy {
    None,
    /// Children under their parent, which is drawn as a bracket.
    Parent,
    /// By the value of a select or person property of the notebook.
    Property(String),
}

impl GroupBy {
    /// The next choice among `choices`, round to the first: for the G key.
    pub fn cycled(&self, choices: &[GroupBy]) -> GroupBy {
        match choices.iter().position(|c| c == self) {
            Some(at) => choices[(at + 1) % choices.len()].clone(),
            None => choices.first().cloned().unwrap_or(GroupBy::None),
        }
    }
}

/// What a row is.
#[derive(Clone, Debug, PartialEq)]
pub enum RowKind {
    /// A group's header: its name, how many notes it holds and how many of
    /// them are done.
    Group {
        key: String,
        label: String,
        count: usize,
        progress: Progress,
        collapsed: bool,
    },
    /// A note. Grouped by parent, `fold` is set on a note that has children.
    Item {
        item: usize,
        depth: usize,
        /// The bar is a bracket over the children, not the note's own dates.
        bracket: bool,
        fold: Option<Fold>,
    },
}

/// A parent row's children, folded away or not.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Fold {
    pub collapsed: bool,
    /// Notes under it, at any depth, that are in the Timeline.
    pub count: usize,
}

/// One row, `y` from the top of the rows.
#[derive(Clone, Debug, PartialEq)]
pub struct Row {
    pub kind: RowKind,
    pub y: f32,
    pub height: f32,
    /// The days its bar covers, when it has one.
    pub span: Option<(i64, i64)>,
}

impl Row {
    /// The note a row is of.
    pub fn item(&self) -> Option<usize> {
        match self.kind {
            RowKind::Item { item, .. } => Some(item),
            RowKind::Group { .. } => None,
        }
    }
}

/// All the rows and where each note is.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct Layout {
    pub rows: Vec<Row>,
    /// The height of all the rows.
    pub height: f32,
    /// The row each note (by its index in the plan) is in.
    pub row_of: HashMap<usize, usize>,
}

/// What [`layout`] is asked for.
pub struct Options<'a> {
    pub group: &'a GroupBy,
    /// Group keys and parent notes' IDs whose rows are folded.
    pub collapsed: &'a HashSet<String>,
    /// Each note's value of the property it is grouped by.
    pub values: &'a HashMap<String, String>,
    /// That property's options in order (a select's); the other values
    /// follow by name.
    pub order: &'a [String],
    /// What the group of notes with no value is called.
    pub none_label: &'a str,
}

/// The order of notes in a group: first day, then priority (the highest
/// first, none last), then title.
fn sort_key(item: &PlanItem, first_day: i64) -> (i64, usize, String) {
    (
        first_day,
        item.priority.as_ref().map_or(usize::MAX, |(rank, _)| *rank),
        item.title.to_lowercase(),
    )
}

/// The notes that have days, as the Unscheduled tray holds them: no start
/// and no end, not locked and not dropped; the highest priority first, then
/// by title.
pub fn unscheduled(items: &[PlanItem]) -> Vec<usize> {
    let mut found: Vec<usize> = (0..items.len())
        .filter(|&ix| {
            let item = &items[ix];
            !item.locked && !item.dropped && item.start.is_none() && item.end.is_none()
        })
        .collect();
    found.sort_by_key(|&ix| sort_key(&items[ix], 0));
    found
}

/// The rows of `items`: grouped as asked, in order, with their heights and
/// the days of each bar. Only notes with days are rows (the others are in
/// [`unscheduled`]); grouped by parent, a note with none stays as the parent
/// of the ones that have.
pub fn layout(items: &[PlanItem], options: &Options) -> Layout {
    let drafts = match options.group {
        GroupBy::None => flat(items),
        GroupBy::Parent => by_parent(items, options.collapsed),
        GroupBy::Property(_) => by_property(items, options),
    };
    let mut layout = Layout::default();
    let mut y = 0.;
    for (kind, span) in drafts {
        let height = match kind {
            RowKind::Group { .. } => GROUP_HEIGHT,
            RowKind::Item { .. } => ROW_HEIGHT,
        };
        if let RowKind::Item { item, .. } = kind {
            layout.row_of.insert(item, layout.rows.len());
        }
        layout.rows.push(Row {
            kind,
            y,
            height,
            span,
        });
        y += height;
    }
    layout.height = y;
    layout
}

type Draft = (RowKind, Option<(i64, i64)>);
/// A note's index and its days.
type Placed = (usize, (i64, i64));

fn plain(item: usize, depth: usize) -> RowKind {
    RowKind::Item {
        item,
        depth,
        bracket: false,
        fold: None,
    }
}

fn flat(items: &[PlanItem]) -> Vec<Draft> {
    sorted_scheduled(items)
        .into_iter()
        .map(|(ix, span)| (plain(ix, 0), Some(span)))
        .collect()
}

/// The notes with days, in order.
fn sorted_scheduled(items: &[PlanItem]) -> Vec<(usize, (i64, i64))> {
    let mut found: Vec<(usize, (i64, i64))> = items
        .iter()
        .enumerate()
        .filter_map(|(ix, item)| item_span(item).map(|span| (ix, span)))
        .collect();
    found.sort_by_key(|&(ix, span)| sort_key(&items[ix], span.0));
    found
}

fn by_property(items: &[PlanItem], options: &Options) -> Vec<Draft> {
    let mut groups: HashMap<String, Vec<Placed>> = HashMap::new();
    for (ix, span) in sorted_scheduled(items) {
        let value = options
            .values
            .get(&items[ix].note_id)
            .map(|v| v.trim().to_owned())
            .unwrap_or_default();
        groups.entry(value).or_default().push((ix, span));
    }
    let mut names: Vec<String> = groups.keys().filter(|v| !v.is_empty()).cloned().collect();
    names.sort_by(|a, b| {
        let place = |name: &String| options.order.iter().position(|o| o == name);
        match (place(a), place(b)) {
            (Some(a), Some(b)) => a.cmp(&b),
            (Some(_), None) => std::cmp::Ordering::Less,
            (None, Some(_)) => std::cmp::Ordering::Greater,
            (None, None) => a.to_lowercase().cmp(&b.to_lowercase()),
        }
    });
    if groups.contains_key("") {
        names.push(String::new());
    }
    let mut drafts = Vec::new();
    for name in names {
        let members = &groups[&name];
        let key = format!("{GROUP_PREFIX}{name}");
        let collapsed = options.collapsed.contains(&key);
        let done = members.iter().filter(|(ix, _)| items[*ix].done).count();
        let label = if name.is_empty() {
            options.none_label.to_owned()
        } else {
            name.clone()
        };
        drafts.push((
            RowKind::Group {
                key,
                label,
                count: members.len(),
                progress: Progress {
                    done: done as u32,
                    total: members.len() as u32,
                    ..Progress::default()
                },
                collapsed,
            },
            None,
        ));
        if !collapsed {
            drafts.extend(members.iter().map(|&(ix, span)| (plain(ix, 0), Some(span))));
        }
    }
    drafts
}

/// The union of two spans.
fn join(a: Option<(i64, i64)>, b: Option<(i64, i64)>) -> Option<(i64, i64)> {
    match (a, b) {
        (Some(a), Some(b)) => Some((a.0.min(b.0), a.1.max(b.1))),
        (a, None) => a,
        (None, b) => b,
    }
}

fn by_parent(items: &[PlanItem], collapsed: &HashSet<String>) -> Vec<Draft> {
    let at: HashMap<&str, usize> = items
        .iter()
        .enumerate()
        .filter(|(_, item)| !item.locked && !item.dropped)
        .map(|(ix, item)| (item.note_id.as_str(), ix))
        .collect();
    let parent_of = |ix: usize| -> Option<usize> {
        items[ix]
            .parent
            .as_deref()
            .and_then(|id| at.get(id).copied())
            .filter(|&p| p != ix)
    };
    // Notes with days, and the notes above them, so a child's bracket has a
    // parent to be under.
    let mut keep = vec![false; items.len()];
    for (ix, item) in items.iter().enumerate() {
        if item_span(item).is_none() {
            continue;
        }
        let mut at_ix = Some(ix);
        let mut steps = 0;
        while let Some(i) = at_ix {
            if keep[i] || steps > kanso_engine::plan::MAX_DEPTH {
                break;
            }
            keep[i] = true;
            steps += 1;
            at_ix = parent_of(i);
        }
    }
    let mut children: HashMap<usize, Vec<usize>> = HashMap::new();
    let mut roots: Vec<usize> = Vec::new();
    for ix in (0..items.len()).filter(|&ix| keep[ix]) {
        match parent_of(ix).filter(|&p| keep[p]) {
            Some(parent) => children.entry(parent).or_default().push(ix),
            None => roots.push(ix),
        }
    }
    // A loop of parents has no root: take its notes as roots, once each.
    let mut reached = vec![false; items.len()];
    let mut stack: Vec<usize> = roots.clone();
    while let Some(ix) = stack.pop() {
        if std::mem::replace(&mut reached[ix], true) {
            continue;
        }
        stack.extend(children.get(&ix).into_iter().flatten().copied());
    }
    for ix in 0..items.len() {
        if !keep[ix] || reached[ix] {
            continue;
        }
        roots.push(ix);
        let mut stack = vec![ix];
        while let Some(i) = stack.pop() {
            if std::mem::replace(&mut reached[i], true) {
                continue;
            }
            stack.extend(children.get(&i).into_iter().flatten().copied());
        }
    }
    // The days each note's row covers: its own, or its children's together.
    let mut order: Vec<usize> = Vec::new();
    let mut seen = vec![false; items.len()];
    let mut stack: Vec<usize> = roots.clone();
    while let Some(ix) = stack.pop() {
        if std::mem::replace(&mut seen[ix], true) {
            continue;
        }
        order.push(ix);
        stack.extend(children.get(&ix).into_iter().flatten().copied());
    }
    let mut span: Vec<Option<(i64, i64)>> = items.iter().map(item_span).collect();
    let mut under: Vec<usize> = vec![0; items.len()];
    let mut bracket = vec![false; items.len()];
    for &ix in order.iter().rev() {
        let mut together = None;
        let mut count = 0;
        for &child in children.get(&ix).into_iter().flatten() {
            if child == ix {
                continue;
            }
            together = join(together, span[child]);
            count += 1 + under[child];
        }
        under[ix] = count;
        if together.is_some() {
            span[ix] = together;
            bracket[ix] = true;
        }
    }
    let key = |ix: usize| sort_key(&items[ix], span[ix].map_or(i64::MAX, |s| s.0));
    roots.sort_by_key(|&ix| key(ix));
    for list in children.values_mut() {
        list.sort_by_key(|&ix| key(ix));
    }
    // Rows, a parent before its children.
    let mut drafts = Vec::new();
    let mut emitted = vec![false; items.len()];
    let mut stack: Vec<(usize, usize)> = roots.iter().rev().map(|&ix| (ix, 0)).collect();
    while let Some((ix, depth)) = stack.pop() {
        if std::mem::replace(&mut emitted[ix], true) {
            continue;
        }
        // A note with no days of its own and none under it (its only
        // children loop back to it) has nothing to draw; what is under it
        // still shows.
        if span[ix].is_none() {
            stack.extend(
                children
                    .get(&ix)
                    .into_iter()
                    .flatten()
                    .rev()
                    .map(|&child| (child, depth)),
            );
            continue;
        }
        let kids = children.get(&ix).map_or(0, Vec::len);
        let is_collapsed = kids > 0 && collapsed.contains(&items[ix].note_id);
        let fold = (kids > 0).then(|| Fold {
            collapsed: is_collapsed,
            count: under[ix],
        });
        drafts.push((
            RowKind::Item {
                item: ix,
                depth: depth.min(8),
                bracket: bracket[ix],
                fold,
            },
            span[ix],
        ));
        if !is_collapsed {
            stack.extend(
                children
                    .get(&ix)
                    .into_iter()
                    .flatten()
                    .rev()
                    .map(|&child| (child, depth + 1)),
            );
        }
    }
    drafts
}

/// The row of the visible rows, among `rows`, between `top` and `top +
/// height` px, with one row of slack either side.
pub fn visible_rows(layout: &Layout, top: f32, height: f32) -> Range<usize> {
    let first = layout
        .rows
        .partition_point(|row| row.y + row.height <= top)
        .saturating_sub(1);
    let last = layout
        .rows
        .partition_point(|row| row.y < top + height)
        .saturating_add(1)
        .min(layout.rows.len());
    first.min(last)..last
}

/// The note the keyboard moves to from `current`, `delta` notes down (or
/// up): group headers are stepped over. `None` when there are no notes.
pub fn step_item(layout: &Layout, current: Option<usize>, delta: isize) -> Option<usize> {
    let items: Vec<usize> = layout.rows.iter().filter_map(Row::item).collect();
    if items.is_empty() {
        return None;
    }
    let at = current.and_then(|c| items.iter().position(|&i| i == c));
    let next = match at {
        Some(at) => (at as isize + delta).clamp(0, items.len() as isize - 1) as usize,
        None if delta < 0 => items.len() - 1,
        None => 0,
    };
    Some(items[next])
}

// MARK: Arrows

/// An arrow from the end of the note a note waits for to the note's start.
#[derive(Clone, Debug, PartialEq)]
pub struct Arrow {
    /// The notes, by index in the plan.
    pub blocker: usize,
    pub blocked: usize,
    /// The line's corners from the blocker's end to the blocked's start, on
    /// the axis and the rows.
    pub points: Vec<(f32, f32)>,
    /// The blocked note starts before the blocker ends.
    pub conflict: bool,
    /// "Starts before API contract ends (Dec 12)", for a conflict.
    pub warning: Option<String>,
}

/// Whether a note over `blocked` days starts before the note over `blocker`
/// ends: its arrow would run backwards.
pub fn starts_before(blocker: (i64, i64), blocked: (i64, i64)) -> bool {
    blocked.0 <= blocker.1
}

/// The corners of a line from `(x1, y1)` to `(x2, y2)`: across, down and
/// across when there is room, round the rows when the end is before the
/// start.
pub fn route(from: (f32, f32), to: (f32, f32)) -> Vec<(f32, f32)> {
    const STUB: f32 = 8.;
    let ((x1, y1), (x2, y2)) = (from, to);
    if x2 - x1 >= 2. * STUB {
        let mid = x1 + STUB.max((x2 - x1) / 2.).min(x2 - x1 - STUB);
        vec![(x1, y1), (mid, y1), (mid, y2), (x2, y2)]
    } else {
        let down = if y2 >= y1 { 1. } else { -1. };
        let around = y1 + down * ROW_HEIGHT / 2.;
        vec![
            (x1, y1),
            (x1 + STUB, y1),
            (x1 + STUB, around),
            (x2 - STUB, around),
            (x2 - STUB, y2),
            (x2, y2),
        ]
    }
}

/// The arrows between the notes in `layout`: one for each note a note waits
/// for that is a row too (loops and links to notes that aren't in the
/// Timeline are left out).
pub fn arrows(items: &[PlanItem], layout: &Layout, axis: &Axis) -> Vec<Arrow> {
    let at: HashMap<&str, usize> = items
        .iter()
        .enumerate()
        .map(|(ix, item)| (item.note_id.as_str(), ix))
        .collect();
    let mut found = Vec::new();
    for (blocked, item) in items.iter().enumerate() {
        let Some(&to_row) = layout.row_of.get(&blocked) else {
            continue;
        };
        let Some(to_span) = layout.rows[to_row].span else {
            continue;
        };
        for dependency in &item.blocked_by {
            let DepTarget::Note(id) = &dependency.target else {
                continue;
            };
            if dependency.circular {
                continue;
            }
            let Some(&blocker) = at.get(id.as_str()) else {
                continue;
            };
            let Some(&from_row) = layout.row_of.get(&blocker) else {
                continue;
            };
            let Some(from_span) = layout.rows[from_row].span else {
                continue;
            };
            let centre = |row: usize| layout.rows[row].y + layout.rows[row].height / 2.;
            let from = (axis.x_of(from_span.1 + 1), centre(from_row));
            let to = (axis.x_of(to_span.0), centre(to_row));
            let conflict = starts_before(from_span, to_span);
            let warning = conflict.then(|| {
                format!(
                    "Starts before {} ends ({})",
                    items[blocker].title,
                    date_label(Date::from_days(from_span.1))
                )
            });
            found.push(Arrow {
                blocker,
                blocked,
                points: route(from, to),
                conflict,
                warning,
            });
        }
    }
    found
}

// MARK: Editing

/// What a press on a bar takes hold of.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Grab {
    /// The body: start and end move together.
    Body,
    /// The left edge: the start.
    Start,
    /// The right edge: the end.
    End,
}

/// What a press `across` px into a bar `width` px wide takes hold of.
pub fn grab_at(across: f32, width: f32) -> Grab {
    if width < MIN_RESIZABLE {
        Grab::Body
    } else if across <= EDGE {
        Grab::Start
    } else if across >= width - EDGE {
        Grab::End
    } else {
        Grab::Body
    }
}

/// The days a bar over `span` covers once `grab` is dragged `delta` days.
/// An edge stops at the other one, so the end is never before the start.
pub fn dragged_span(span: (i64, i64), grab: Grab, delta: i64) -> (i64, i64) {
    let (start, end) = span;
    match grab {
        Grab::Body => (start + delta, end + delta),
        Grab::Start => ((start + delta).min(end), end),
        Grab::End => (start, (end + delta).max(start)),
    }
}

/// What dragging `grab` by `delta` days writes; `None` when nothing moves.
pub fn drag_edit(span: (i64, i64), grab: Grab, delta: i64) -> Option<DateEdit> {
    let (start, end) = dragged_span(span, grab, delta);
    if (start, end) == span {
        return None;
    }
    Some(match grab {
        Grab::Body => DateEdit::Move(delta),
        Grab::Start => DateEdit::Start(Date::from_days(start)),
        Grab::End => DateEdit::End(Date::from_days(end)),
    })
}

/// A key's change to the selected bar: ←/→ move it, ⇧ with them its end,
/// ⌥ with them its start.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Nudge {
    Move(i64),
    End(i64),
    Start(i64),
}

/// What a nudge writes to a note over `span`.
pub fn key_edit(span: (i64, i64), nudge: Nudge) -> Option<DateEdit> {
    match nudge {
        Nudge::Move(days) => drag_edit(span, Grab::Body, days),
        Nudge::Start(days) => drag_edit(span, Grab::Start, days),
        Nudge::End(days) => drag_edit(span, Grab::End, days),
    }
}

/// What dropping a note from the Unscheduled tray on `day` writes.
pub fn drop_edit(day: i64) -> DateEdit {
    DateEdit::Set(Date::from_days(day))
}

#[cfg(test)]
#[path = "timeline_model_tests.rs"]
mod tests;
