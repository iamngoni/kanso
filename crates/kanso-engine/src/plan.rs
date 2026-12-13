//! A notebook's plan without a window: its notes with their dates, priority,
//! what each waits for, and how much of its work is done. The board's cards,
//! the Timeline, the inspector and the local API all read this. The rules
//! are in `kanso_store::plan` (so the local API server can read a plan too,
//! as it makes starters); this is where the engine and the apps reach them,
//! with the one change a window needs: a date move comes back as what
//! [`crate::board::undo_move`] puts back, as a board move does.

pub use kanso_store::plan::*;

use kanso_store::{Origin, Store, StoreError};

pub use crate::board_model::MoveUndo;

/// Changes the dates of note `note_id` as `edit` says, in one write that
/// reads the note as it is when the write starts. Time and zone are kept as
/// [`kanso_core::reschedule::move_value`] keeps them. Returns what puts the
/// note back ([`crate::board::undo_move`]), `None` when nothing changed. A
/// notebook with neither a start nor an end is refused.
pub fn move_dates(
    store: &Store,
    note_id: &str,
    edit: &DateEdit,
    now_ms: i64,
    origin: Origin,
) -> Result<Option<MoveUndo>, StoreError> {
    Ok(
        kanso_store::plan::move_dates(store, note_id, edit, now_ms, origin)?
            .map(|edit| MoveUndo { edit }),
    )
}
