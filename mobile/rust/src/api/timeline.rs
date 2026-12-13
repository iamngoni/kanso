//! The Timeline of a notebook: its notes as bars over days, laid out, and
//! the writes that move them.

use kanso_mobile::{CardMoved, KansoError, TimelineChart, TimelineEdit, TimelineRequest};

use super::library::KansoLibrary;

impl KansoLibrary {
    /// The Timeline of `request`'s notebook: rows, header, arrows and the
    /// Unscheduled tray, in day numbers and pixels.
    pub fn timeline(&self, request: TimelineRequest) -> Result<TimelineChart, KansoError> {
        self.0.timeline(request)
    }

    /// Changes a note's dates as `edit` says, keeping the time and zone of
    /// each date. The change can be taken back with `undo` under the ticket
    /// it returns.
    pub fn move_plan_dates(
        &self,
        note_id: String,
        edit: TimelineEdit,
    ) -> Result<CardMoved, KansoError> {
        self.0.move_plan_dates(&note_id, edit)
    }

    /// Marks a note done: the notebook's done value, or the status Completed
    /// when it has no done rule. Takes the same Undo as a move.
    pub fn mark_plan_done(&self, note_id: String) -> Result<CardMoved, KansoError> {
        self.0.mark_plan_done(&note_id)
    }
}
