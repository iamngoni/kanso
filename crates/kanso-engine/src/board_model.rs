//! What a board grouped by a property is made of: the property, its lanes,
//! and what writing a move there leaves to undo. The board itself, and how
//! it lays cards out, is `board.rs`.

use kanso_core::properties::Value;
use kanso_core::plan::PlanSpec;
use kanso_core::schema::{BoardOrder, BoardSpec, PropertyDef, PropertyType};
use kanso_store::PropertyEdit;

use crate::board::Lane;
use crate::plan_model::Progress;

/// A board's grouping by a property: the key its notes carry and the lanes
/// that name its values, left to right. Read from the notebook's
/// `kansoBoard` and `kansoProperties`.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PropertyBoard {
    /// The front-matter key a card's lane is read from and a move writes.
    pub key: String,
    /// The lanes, in order. A select property's options when the board names
    /// none of its own.
    pub values: Vec<String>,
    /// Whether the lane of notes with no value shows when it is empty.
    pub show_unset: bool,
    /// The lanes (values of `key`) whose notes are done, from the
    /// notebook's plan fields; none when its done rule reads another
    /// property.
    pub done_lanes: Vec<String>,
    /// How the cards in a lane are ordered.
    pub order: BoardOrder,
}

impl PropertyBoard {
    /// The grouping `spec` asks for, with `defs` (the notebook's property
    /// list) saying which values a select property has when the board
    /// lists none.
    pub fn from_spec(spec: &BoardSpec, defs: &[PropertyDef]) -> PropertyBoard {
        PropertyBoard::from_spec_with_plan(spec, defs, None)
    }

    /// [`PropertyBoard::from_spec`], with the notebook's plan fields saying
    /// which lanes are done.
    pub fn from_spec_with_plan(
        spec: &BoardSpec,
        defs: &[PropertyDef],
        plan: Option<&PlanSpec>,
    ) -> PropertyBoard {
        let values = if spec.lanes.is_empty() {
            defs.iter()
                .find(|def| def.kind == PropertyType::Select && def.key == spec.by)
                .map(|def| def.options.clone())
                .unwrap_or_default()
        } else {
            spec.lanes.clone()
        };
        PropertyBoard {
            key: spec.by.clone(),
            values,
            show_unset: spec.show_unset,
            done_lanes: plan
                .and_then(|plan| plan.done.as_ref())
                .filter(|done| done.key.eq_ignore_ascii_case(&spec.by))
                .map(|done| done.values.clone())
                .unwrap_or_default(),
            order: spec.order,
        }
    }

    /// Whether `lane` is one of the done lanes.
    pub fn is_done_lane(&self, lane: &Lane) -> bool {
        matches!(lane, Lane::Value(value) if self.done_lanes.contains(value))
    }

    /// The lane a note whose property has `value` is in: the lane of that
    /// value, "no value" for a missing or empty one, and the unlisted lane
    /// for a value that is none of the lanes (one a person typed by hand, or
    /// from a lane since removed). Never nothing: a note always has a lane.
    pub fn place(&self, value: Option<&Value>) -> Lane {
        let Some(value) = value.filter(|value| !value.is_empty()) else {
            return Lane::Unset;
        };
        let text = value.text();
        match self.values.iter().find(|lane| **lane == text) {
            Some(lane) if !value.is_raw() => Lane::Value(lane.clone()),
            _ => Lane::Unlisted,
        }
    }

    /// The words on a lane's head: "No stage" for the lane of notes with no
    /// value, "Unlisted stage" for those with a value no lane has.
    pub fn label(&self, lane: &Lane) -> String {
        match lane {
            Lane::Value(value) => value.clone(),
            Lane::Unset => format!("No {}", self.key),
            Lane::Unlisted => format!("Unlisted {}", self.key),
            other => other.label(),
        }
    }
}

/// A move written to a note's property, to put back in one step.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct MoveUndo {
    pub edit: PropertyEdit,
}

/// What a note's plan adds to its card on a board grouped by a property.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct CardPlan {
    /// The priority option's place in its select (0 is the highest) and the
    /// option.
    pub priority: Option<(usize, String)>,
    /// The note waits for another that is not done.
    pub blocked: bool,
    /// What it waits for, by name, for the card's tooltip.
    pub blocked_by_titles: Vec<String>,
    /// Its own tasks and its child notes, rolled up.
    pub progress: Progress,
    /// The day its end falls on, as days from the epoch: what "End date"
    /// ordering sorts by.
    pub end_day: Option<i64>,
}
