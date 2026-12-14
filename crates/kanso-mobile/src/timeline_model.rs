//! What the Timeline hands the phone (#523): the rows, the header, the
//! arrows and the Unscheduled tray already laid out in day numbers and
//! pixels, so the shell only draws them. The rules (zoom, grouping, row
//! order, arrows and which of them run backwards, what a drag writes) are
//! `kanso_engine::timeline`, which the desktop draws its Timeline from too.
//!
//! A day is its number of days since 1970-01-01, as `i64`; an `x` is in
//! logical pixels from the left edge of the first day.

/// How wide a day is.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum TimelineZoom {
    /// 40 px a day.
    Week,
    /// 14 px a day.
    Month,
    /// 5 px a day.
    Quarter,
}

/// How the rows are grouped.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum TimelineGroup {
    None,
    /// Children under their parent, which is drawn as a bracket.
    Parent,
    /// By the value of a select or person property of the notebook.
    Property {
        key: String,
    },
}

/// What the Timeline is asked for.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct TimelineRequest {
    /// The notebook the Timeline is of.
    pub book_id: String,
    /// The notebooks inside it too ("Include notebooks inside").
    pub include_children: bool,
    pub zoom: TimelineZoom,
    pub group: TimelineGroup,
    /// Group keys and parent notes' IDs whose rows are folded.
    pub collapsed: Vec<String>,
    /// Today, as a day number.
    pub today: i64,
    /// How many days the screen shows at least, so the axis fills it.
    pub min_days: u32,
}

/// What a row is.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum TimelineRowKind {
    /// A group's header.
    Group,
    /// A note.
    Note,
}

/// A mark on the header: a month, a week or a day.
#[derive(Clone, Debug, PartialEq)]
pub struct TimelineTick {
    pub x: f32,
    pub width: f32,
    /// "May 2026", "May", "Th 28" or the day of the month of a week; empty
    /// when too narrow for words.
    pub label: String,
    /// The first day it covers.
    pub day: i64,
    /// A Saturday or Sunday (day ticks at the week's zoom only).
    pub weekend: bool,
}

/// One row, `y` from the top of the rows.
#[derive(Clone, Debug, PartialEq)]
pub struct TimelineRow {
    pub kind: TimelineRowKind,
    pub y: f32,
    pub height: f32,
    /// A group's key (it starts with `group:`), or the note's ID.
    pub key: String,
    /// A group's name, or the note's title.
    pub title: String,
    /// Group header: its notes, how many are done, and whether it is folded.
    pub group_count: u32,
    pub group_done: u32,
    /// A group's header is folded, or a parent's children are.
    pub collapsed: bool,
    /// Notes: how far a parent is indented.
    pub depth: u32,
    /// A parent with children: its bar is a bracket over them, and it can't
    /// be dragged.
    pub bracket: bool,
    /// A parent with children can be folded; this is how many notes are
    /// under it.
    pub foldable: bool,
    pub fold_count: u32,
    /// The days the bar covers, first to last, when the row has one.
    pub first_day: Option<i64>,
    pub last_day: Option<i64>,
    /// Where the bar is drawn on the axis.
    pub x: f32,
    pub width: f32,
    /// The priority option's place in its select (0 is the highest).
    pub priority_rank: Option<u32>,
    pub priority_label: Option<String>,
    pub milestone: bool,
    pub done: bool,
    pub blocked: bool,
    /// The notes it waits for, for "Blocked by A, B".
    pub blocked_by: Vec<String>,
    /// The share of its work that is done.
    pub progress_done: u32,
    pub progress_total: u32,
    /// The notebook's colour, `0xRRGGBB`.
    pub color: Option<u32>,
    /// The notebook the note is in.
    pub book_id: String,
}

/// A point on the chart.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct TimelinePoint {
    pub x: f32,
    pub y: f32,
}

/// An arrow from the end of the note a note waits for to the note's start.
#[derive(Clone, Debug, PartialEq)]
pub struct TimelineArrow {
    pub blocker_id: String,
    pub blocked_id: String,
    /// The corners of the line, from the blocker's end to the blocked's
    /// start, on the axis and the rows.
    pub points: Vec<TimelinePoint>,
    /// The blocked note starts on or before the day its blocker ends.
    pub conflict: bool,
    /// "Starts before API contract ends (Dec 12)", for a conflict.
    pub warning: Option<String>,
}

/// A note in the Unscheduled tray.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct TimelineTrayItem {
    pub note_id: String,
    pub title: String,
    pub priority_rank: Option<u32>,
    pub priority_label: Option<String>,
    pub color: Option<u32>,
}

/// A way to group the rows the notebook offers.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct TimelineGroupChoice {
    pub group: TimelineGroup,
    /// "None", "Parent", "Stage".
    pub label: String,
}

/// Which empty state a Timeline with no bars shows.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum TimelineEmpty {
    /// The notebook has neither a start nor an end property.
    NoRole,
    /// It has, and no note has a date yet.
    NoDates,
}

/// The Timeline of a notebook, laid out.
#[derive(Clone, Debug, PartialEq)]
pub struct TimelineChart {
    pub book_id: String,
    pub book_name: String,
    pub zoom: TimelineZoom,
    pub px_per_day: f32,
    /// The first day of the axis and how many there are.
    pub first_day: i64,
    pub days: i64,
    /// The width of the axis and the height of all the rows.
    pub width: f32,
    pub height: f32,
    pub today: i64,
    /// The month bands and the day or week marks under them.
    pub month_ticks: Vec<TimelineTick>,
    pub day_ticks: Vec<TimelineTick>,
    pub rows: Vec<TimelineRow>,
    pub arrows: Vec<TimelineArrow>,
    pub tray: Vec<TimelineTrayItem>,
    /// What the notebook can be grouped by, and what the rows are grouped
    /// by (the request's, or None when the notebook no longer offers it).
    pub groups: Vec<TimelineGroupChoice>,
    pub group: TimelineGroup,
    pub empty: Option<TimelineEmpty>,
    /// The notebook has a start or an end property, so a note can be given
    /// dates by dragging.
    pub has_dates: bool,
    /// More than 5,000 notes were there; the rest are left out.
    pub truncated: bool,
}

/// A change to a note's dates.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum TimelineEdit {
    /// Start and end by this many days, keeping the time and zone of each.
    Move { days: i64 },
    /// The start on this day; it stops at the end's day.
    Start { day: i64 },
    /// The end on this day; it stops at the start's day.
    End { day: i64 },
    /// Start and end (the ones the notebook has) both on this day: what
    /// dropping a note from Unscheduled does.
    Set { day: i64 },
    /// Start and end emptied.
    Clear,
}
