//! The Timeline's data types, declared again for the generator, as
//! `types.rs` does for the rest. What the fields mean is said where the
//! facade declares them (`crates/kanso-mobile/src/timeline_model.rs`).

use flutter_rust_bridge::frb;
// Public: the generated code names these types by this module's path.
pub use kanso_mobile::{
    TimelineArrow, TimelineChart, TimelineEdit, TimelineEmpty, TimelineGroup, TimelineGroupChoice,
    TimelinePoint, TimelineRequest, TimelineRow, TimelineRowKind, TimelineTick, TimelineTrayItem,
    TimelineZoom,
};

#[frb(mirror(TimelineZoom))]
pub enum _TimelineZoom {
    Week,
    Month,
    Quarter,
}

#[frb(mirror(TimelineGroup))]
pub enum _TimelineGroup {
    None,
    Parent,
    Property { key: String },
}

#[frb(mirror(TimelineRequest))]
pub struct _TimelineRequest {
    pub book_id: String,
    pub include_children: bool,
    pub zoom: TimelineZoom,
    pub group: TimelineGroup,
    pub collapsed: Vec<String>,
    pub today: i64,
    pub min_days: u32,
}

#[frb(mirror(TimelineRowKind))]
pub enum _TimelineRowKind {
    Group,
    Note,
}

#[frb(mirror(TimelineTick))]
pub struct _TimelineTick {
    pub x: f32,
    pub width: f32,
    pub label: String,
    pub day: i64,
    pub weekend: bool,
}

#[frb(mirror(TimelineRow))]
pub struct _TimelineRow {
    pub kind: TimelineRowKind,
    pub y: f32,
    pub height: f32,
    pub key: String,
    pub title: String,
    pub group_count: u32,
    pub group_done: u32,
    pub collapsed: bool,
    pub depth: u32,
    pub bracket: bool,
    pub foldable: bool,
    pub fold_count: u32,
    pub first_day: Option<i64>,
    pub last_day: Option<i64>,
    pub x: f32,
    pub width: f32,
    pub priority_rank: Option<u32>,
    pub priority_label: Option<String>,
    pub milestone: bool,
    pub done: bool,
    pub blocked: bool,
    pub blocked_by: Vec<String>,
    pub progress_done: u32,
    pub progress_total: u32,
    pub color: Option<u32>,
    pub book_id: String,
}

#[frb(mirror(TimelinePoint))]
pub struct _TimelinePoint {
    pub x: f32,
    pub y: f32,
}

#[frb(mirror(TimelineArrow))]
pub struct _TimelineArrow {
    pub blocker_id: String,
    pub blocked_id: String,
    pub points: Vec<TimelinePoint>,
    pub conflict: bool,
    pub warning: Option<String>,
}

#[frb(mirror(TimelineTrayItem))]
pub struct _TimelineTrayItem {
    pub note_id: String,
    pub title: String,
    pub priority_rank: Option<u32>,
    pub priority_label: Option<String>,
    pub color: Option<u32>,
}

#[frb(mirror(TimelineGroupChoice))]
pub struct _TimelineGroupChoice {
    pub group: TimelineGroup,
    pub label: String,
}

#[frb(mirror(TimelineEmpty))]
pub enum _TimelineEmpty {
    NoRole,
    NoDates,
}

#[frb(mirror(TimelineChart))]
pub struct _TimelineChart {
    pub book_id: String,
    pub book_name: String,
    pub zoom: TimelineZoom,
    pub px_per_day: f32,
    pub first_day: i64,
    pub days: i64,
    pub width: f32,
    pub height: f32,
    pub today: i64,
    pub month_ticks: Vec<TimelineTick>,
    pub day_ticks: Vec<TimelineTick>,
    pub rows: Vec<TimelineRow>,
    pub arrows: Vec<TimelineArrow>,
    pub tray: Vec<TimelineTrayItem>,
    pub groups: Vec<TimelineGroupChoice>,
    pub group: TimelineGroup,
    pub empty: Option<TimelineEmpty>,
    pub has_dates: bool,
    pub truncated: bool,
}

#[frb(mirror(TimelineEdit))]
pub enum _TimelineEdit {
    Move { days: i64 },
    Start { day: i64 },
    End { day: i64 },
    Set { day: i64 },
    Clear,
}
