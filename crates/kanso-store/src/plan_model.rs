//! What a notebook's plan hands the desktop, the phone and the API: its
//! notes with their dates, priority, dependencies and progress. How it is
//! worked out is `plan.rs`.

use kanso_core::dates::Date;
use kanso_core::plan::PlanRoles;

/// The title a locked note goes by in a plan.
pub const LOCKED_TITLE: &str = "Locked note";
/// What a note the reader can't see is called.
pub const NOT_SHARED_TITLE: &str = "A note you can't see";
/// Most notes one plan reads; the rest set [`Plan::truncated`].
pub const MAX_ITEMS: usize = 5000;
/// Deepest a note's children are followed when its progress is counted.
pub const MAX_DEPTH: usize = 32;

/// What [`crate::plan::plan`] is asked for.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct PlanQuery {
    /// The notebooks whose notes are planned.
    pub books: Vec<String>,
    /// The notebooks inside them too.
    pub include_children: bool,
    /// The notebooks the reader may see; `None` for all of them. A note
    /// outside them is never read, and a link to one is
    /// [`DepTarget::NotShared`].
    pub scope: Option<Vec<String>>,
}

/// A date a note holds, with the time and zone as written.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PlanDate {
    /// The day (in the zone, for a zoned value).
    pub date: Date,
    /// `(hour, minute)` on the wall clock of `zone` (or the local one).
    pub time: Option<(u32, u32)>,
    pub zone: Option<String>,
}

/// What a note waits for.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum DepTarget {
    /// The note's ID.
    Note(String),
    /// No note has this title.
    Missing(String),
    /// A note outside what the reader may see: it blocks without a name.
    NotShared,
}

/// One note a note waits for.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Dependency {
    pub target: DepTarget,
    /// What the target is called ([`LOCKED_TITLE`] for a locked note,
    /// [`NOT_SHARED_TITLE`] for one the reader can't see).
    pub title: String,
    /// The target is done, or was dropped, and so holds nothing back.
    pub done: bool,
    /// The link is part of a loop (A waits for B, which waits for A): it
    /// blocks nothing, so a loop can't freeze the plan.
    pub circular: bool,
}

/// How much of a note's work is done: its own tasks, its child notes and
/// everything under them.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct Progress {
    pub done: u32,
    /// Tasks and child notes in all.
    pub total: u32,
    /// Child notes at any depth, dropped ones not counted.
    pub child_notes: u32,
    /// Tasks in the note and in those child notes.
    pub tasks: u32,
}

/// One note in a plan.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PlanItem {
    pub note_id: String,
    /// The note's title; [`LOCKED_TITLE`] for a locked note.
    pub title: String,
    pub book_id: String,
    /// Sealed, or in a locked notebook: no dates, tasks or properties are
    /// read.
    pub locked: bool,
    pub start: Option<PlanDate>,
    pub end: Option<PlanDate>,
    /// The priority option's place in its select (0 is the highest) and the
    /// option.
    pub priority: Option<(usize, String)>,
    pub milestone: bool,
    pub done: bool,
    /// The note's status is Dropped: it counts toward no progress, holds
    /// nothing back and is not in the summary. It is kept here so a view
    /// can leave it out or grey it.
    pub dropped: bool,
    /// The note this one belongs to, when it is in the plan.
    pub parent: Option<String>,
    pub blocked_by: Vec<Dependency>,
    /// The notes that wait for this one.
    pub blocking: Vec<String>,
    pub blocked: bool,
    pub progress: Progress,
}

/// The notes of some notebooks, read for what the plan says of them.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Plan {
    /// The first notebook's plan fields, defaults applied. Each note is read
    /// by its own notebook's.
    pub roles: PlanRoles,
    pub items: Vec<PlanItem>,
    /// Each loop of dependencies, as the notes' IDs in the order they wait
    /// for one another.
    pub cycles: Vec<Vec<String>>,
    /// More than [`MAX_ITEMS`] notes were there; the rest are left out.
    pub truncated: bool,
}

/// A change to a note's dates.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum DateEdit {
    /// Start and end by this many days, keeping the time and zone of each.
    Move(i64),
    /// The start on this day; it stops at the end's day.
    Start(Date),
    /// The end on this day; it stops at the start's day.
    End(Date),
    /// Start and end (the ones the notebook has) both on this day.
    Set(Date),
    /// Start and end emptied.
    Clear,
}

/// The milestone a notebook is working toward.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct NextMilestone {
    pub title: String,
    pub date: Date,
    /// Days from today; 0 for today.
    pub days: i64,
}

/// A notebook's plan in one line: "12 of 30 done · 3 blocked · next
/// milestone Beta in 6 days".
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PlanSummary {
    /// Notes done, of the notes in the plan (dropped ones left out).
    pub done: u32,
    pub total: u32,
    /// Notes not done that wait for another.
    pub blocked: u32,
    pub next_milestone: Option<NextMilestone>,
    /// The line, or `None` when the notebook has no plan fields.
    pub text: Option<String>,
}
