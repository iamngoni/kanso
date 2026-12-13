//! The plan data types, declared again for the generator, as `types.rs`
//! does for the rest. What the fields mean is said where the facade
//! declares them (`crates/kanso-mobile/src/plan_model.rs`).

use flutter_rust_bridge::frb;
// Public: the generated code names these types by this module's path.
pub use kanso_mobile::{
    NotePlan, PlanDoneRow, PlanDraft, PlanLink, PlanLinkState, PlanNoteChoice, PlanPick, PlanRole,
    PlanRolePick, PlanRoleRow, PlanSelect, PlanSettings,
};

#[frb(mirror(PlanRole))]
pub enum _PlanRole {
    Start,
    End,
    Priority,
    BlockedBy,
    Parent,
    Milestone,
}

#[frb(mirror(PlanRoleRow))]
pub struct _PlanRoleRow {
    pub role: PlanRole,
    pub label: String,
    pub help: String,
    pub key: Option<String>,
    pub missing: bool,
    pub candidates: Vec<String>,
    pub usual_key: String,
}

#[frb(mirror(PlanSelect))]
pub struct _PlanSelect {
    pub key: String,
    pub options: Vec<String>,
}

#[frb(mirror(PlanDoneRow))]
pub struct _PlanDoneRow {
    pub label: String,
    pub help: String,
    pub key: Option<String>,
    pub missing: bool,
    pub candidates: Vec<PlanSelect>,
    pub values: Vec<String>,
}

#[frb(mirror(PlanSettings))]
pub struct _PlanSettings {
    pub book_id: String,
    pub name: String,
    pub subtitle: String,
    pub rows: Vec<PlanRoleRow>,
    pub done: PlanDoneRow,
}

#[frb(mirror(PlanPick))]
pub enum _PlanPick {
    Unset,
    Key { key: String },
    New,
}

#[frb(mirror(PlanRolePick))]
pub struct _PlanRolePick {
    pub role: PlanRole,
    pub pick: PlanPick,
}

#[frb(mirror(PlanDraft))]
pub struct _PlanDraft {
    pub picks: Vec<PlanRolePick>,
    pub done_key: Option<String>,
    pub done_values: Vec<String>,
}

#[frb(mirror(PlanLinkState))]
pub enum _PlanLinkState {
    Done,
    Open,
    Missing,
    Hidden,
}

#[frb(mirror(PlanLink))]
pub struct _PlanLink {
    pub note_id: Option<String>,
    pub title: String,
    pub state: PlanLinkState,
}

#[frb(mirror(NotePlan))]
pub struct _NotePlan {
    pub blocked_by_key: Option<String>,
    pub blocked_by: Vec<PlanLink>,
    pub blocking: Vec<PlanLink>,
    pub circular: Option<String>,
    pub blocked: bool,
    pub done: u32,
    pub total: u32,
    pub child_notes: u32,
    pub tasks: u32,
}

#[frb(mirror(PlanNoteChoice))]
pub struct _PlanNoteChoice {
    pub id: String,
    pub title: String,
    pub notebook: String,
}
