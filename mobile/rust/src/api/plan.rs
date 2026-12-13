//! A notebook's plan: the Plan settings sheet, a note's blocked-by,
//! blocking and progress rows, and the order of a board's cards.

use kanso_mobile::{
    BoardOrderChoice, KansoError, NotePlan, PlanDraft, PlanNoteChoice, PlanSettings,
};

use super::library::KansoLibrary;

impl KansoLibrary {
    /// Plan settings for notebook `book_id`: each role with the property
    /// that plays it, the properties that could, and the done rule.
    pub fn plan_settings(&self, book_id: String) -> Result<PlanSettings, KansoError> {
        self.0.plan_settings(&book_id)
    }

    /// The rows "Use the usual names" sets.
    pub fn plan_usual_names(&self, book_id: String) -> Result<PlanDraft, KansoError> {
        self.0.plan_usual_names(&book_id)
    }

    /// Saves the sheet's rows, with the properties they make, in one write.
    pub fn save_plan(&self, book_id: String, draft: PlanDraft) -> Result<(), KansoError> {
        self.0.save_plan(&book_id, draft)
    }

    /// The order of the cards in each lane of notebook `book_id`'s board.
    pub fn set_board_order(
        &self,
        book_id: String,
        order: BoardOrderChoice,
    ) -> Result<(), KansoError> {
        self.0.set_board_order(&book_id, order)
    }

    /// Note `id`'s blocked-by, blocking and progress; `None` when its
    /// notebook has no plan fields.
    pub fn note_plan(&self, id: String) -> Result<Option<NotePlan>, KansoError> {
        self.0.note_plan(&id)
    }

    /// The notes the Add… picker offers for `query`.
    pub fn plan_note_choices(
        &self,
        id: String,
        query: String,
    ) -> Result<Vec<PlanNoteChoice>, KansoError> {
        self.0.plan_note_choices(&id, &query)
    }

    /// Makes note `id` wait for note `blocker_id`.
    pub fn add_blocker(
        &self,
        id: String,
        blocker_id: String,
        now_ms: i64,
    ) -> Result<(), KansoError> {
        self.0.add_blocker(&id, &blocker_id, now_ms)
    }

    /// Takes the link to the note called `title` out of note `id`'s
    /// blocked-by.
    pub fn remove_blocker(&self, id: String, title: String, now_ms: i64) -> Result<(), KansoError> {
        self.0.remove_blocker(&id, &title, now_ms)
    }
}
