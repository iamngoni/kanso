//! What the plan's chips, bars and tooltips say, without a window
//! (`plan_chips.rs` draws them): which colour a priority wears, the words of
//! a progress count, and how a blocked card is named. Pure.

use kanso_core::plan::Priority;
use kanso_engine::board::CardPlan;
use kanso_engine::plan::Progress;

/// How loud a priority chip is: the highest is red, the next amber, the rest
/// quiet, so "Urgent, High, Normal, Low" has its first two coloured.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum ChipTone {
    /// The first option: the theme's red.
    Urgent,
    /// The second: the theme's amber.
    Soon,
    /// Every other.
    Quiet,
}

/// The tone of the priority option at `rank` (0 is the highest).
pub fn priority_tone(rank: usize) -> ChipTone {
    match rank {
        0 => ChipTone::Urgent,
        1 => ChipTone::Soon,
        _ => ChipTone::Quiet,
    }
}

/// The tone of a task's `!high`, `!medium` or `!low`: the same ladder.
pub fn task_priority_tone(priority: Priority) -> ChipTone {
    priority_tone(usize::from(priority.rank()) - 1)
}

/// A progress count as a card shows it: `7/12`.
pub fn progress_text(progress: Progress) -> String {
    format!("{}/{}", progress.done, progress.total)
}

/// How much of the bar is filled, from 0 to 1. An empty count is an empty
/// bar.
pub fn progress_fraction(progress: Progress) -> f32 {
    if progress.total == 0 {
        0.
    } else {
        (progress.done as f32 / progress.total as f32).clamp(0., 1.)
    }
}

/// The tooltip of a blocked card: `Blocked by API contract, Design review`.
pub fn blocked_tooltip(titles: &[String]) -> String {
    if titles.is_empty() {
        "Blocked".to_owned()
    } else {
        format!("Blocked by {}", titles.join(", "))
    }
}

/// What a card of `plan` shows as progress: the rolled-up count, when the
/// notebook has a parent role (`rolled_up`) or any child notes, and there is
/// something to count. `None` leaves the card's own task count.
pub fn card_progress(plan: &CardPlan, rolled_up: bool) -> Option<Progress> {
    let progress = plan.progress;
    (rolled_up && progress.total > 0).then_some(progress)
}

/// The toast when a blocked card is dragged into a done lane: `API contract
/// isn't done yet`, naming the first thing it waits for.
pub fn not_done_yet(titles: &[String]) -> String {
    match titles.first() {
        Some(first) => format!("{first} isn't done yet"),
        None => "What it waits for isn't done yet".to_owned(),
    }
}

#[cfg(test)]
#[path = "plan_chips_model_tests.rs"]
mod tests;
