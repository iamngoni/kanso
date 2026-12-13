//! What a notebook's plan hands the phone: the Plan settings sheet, a note's
//! plan for its property section, and the picks that save the fields. The
//! rules are `kanso_core::plan` and `kanso_engine::plan`; `plan.rs` builds
//! these from them.

/// The roles of a plan that a property is picked for. The done rule is its
/// own row ([`PlanDoneRow`]).
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum PlanRole {
    Start,
    End,
    Priority,
    BlockedBy,
    Parent,
    Milestone,
}

/// One row of Plan settings: a role and the property that plays it.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PlanRoleRow {
    pub role: PlanRole,
    /// "Start", "Blocked by".
    pub label: String,
    /// "When work on a note begins."
    pub help: String,
    /// The property now playing the role (`None` for none). It is kept even
    /// when `missing`.
    pub key: Option<String>,
    /// The notebook's plan names `key`, but it is gone or is of a type that
    /// no longer fits: the row reads "(missing)".
    pub missing: bool,
    /// The properties that fit the role.
    pub candidates: Vec<String>,
    /// The key "New property…" makes, and "Use the usual names" sets.
    pub usual_key: String,
}

/// A select property the done rule can read, with its options.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PlanSelect {
    pub key: String,
    pub options: Vec<String>,
}

/// The "Done when" row: a select and the values of it that mean finished.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PlanDoneRow {
    pub label: String,
    pub help: String,
    pub key: Option<String>,
    pub missing: bool,
    /// The selects of the notebook, with their options.
    pub candidates: Vec<PlanSelect>,
    /// The values counted as done now.
    pub values: Vec<String>,
}

/// Plan settings for a notebook, as they are now.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PlanSettings {
    pub book_id: String,
    pub name: String,
    /// "Which of this notebook's properties the board, Timeline and
    /// progress read."
    pub subtitle: String,
    pub rows: Vec<PlanRoleRow>,
    pub done: PlanDoneRow,
}

/// What a row's picker picked.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum PlanPick {
    /// None: the role is not used.
    Unset,
    /// One of the notebook's properties.
    Key { key: String },
    /// "New property…": the property with the role's usual key and type is
    /// made when the settings are saved.
    New,
}

/// A role and what it is set to.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PlanRolePick {
    pub role: PlanRole,
    pub pick: PlanPick,
}

/// The sheet's rows as the person left them, to save.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PlanDraft {
    pub picks: Vec<PlanRolePick>,
    pub done_key: Option<String>,
    pub done_values: Vec<String>,
}

/// What a note's link in a plan stands for.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum PlanLinkState {
    /// The note is done: a check.
    Done,
    /// The note is not done: a red dot.
    Open,
    /// No note has this title: the chip is struck through.
    Missing,
    /// A note the reader can't see.
    Hidden,
}

/// A note a note waits for or is waited for by.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PlanLink {
    /// The note it opens; `None` for a missing or hidden one.
    pub note_id: Option<String>,
    pub title: String,
    pub state: PlanLinkState,
}

/// A note's plan: what its property section shows besides its properties.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct NotePlan {
    /// The property that holds what the note waits for; `None` when the
    /// notebook has no blocked-by role (the row is not shown).
    pub blocked_by_key: Option<String>,
    pub blocked_by: Vec<PlanLink>,
    pub blocking: Vec<PlanLink>,
    /// "Circular: A → B → A" when the note is part of a loop.
    pub circular: Option<String>,
    pub blocked: bool,
    pub done: u32,
    pub total: u32,
    pub child_notes: u32,
    pub tasks: u32,
}

/// A note the Add… picker offers.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PlanNoteChoice {
    pub id: String,
    pub title: String,
    /// The notebook, as a name.
    pub notebook: String,
}
