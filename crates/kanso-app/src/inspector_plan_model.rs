//! What the inspector says of a note's plan, without a window
//! (`inspector_plan.rs` draws it): the Blocked by chips and their marks,
//! the Blocking list, the loop warning, the Progress words, the titles the
//! note picker offers, and what adding a blocker writes. Pure.

use kanso_core::links::normalize_title;
use kanso_core::plan::link_targets;
use kanso_core::properties::Value;
use kanso_core::schema::PropertyType;
use kanso_engine::plan::{DepTarget, Dependency, PlanItem, Progress};

/// Most titles the note picker lists at once.
pub const PICKER_ROWS: usize = 6;

/// What a chip says of its note.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Mark {
    /// Done: a check.
    Done,
    /// Not done: a red dot.
    NotDone,
    /// No note has this title: struck through.
    Missing,
}

/// A note in a Blocked by or Blocking row.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Chip {
    pub title: String,
    /// The note, when it can be opened from here.
    pub note: Option<String>,
    /// `None` while the plan has not read the link yet (just added).
    pub mark: Option<Mark>,
    pub tooltip: Option<String>,
}

/// A note's place in its plan as the inspector draws it, read when the note
/// was saved.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct NotePlan {
    pub note_id: String,
    /// The key of the blocked-by property, when the notebook has one.
    pub blocked_key: Option<String>,
    /// That property's type.
    pub blocked_kind: Option<PropertyType>,
    pub item: PlanItem,
    /// The notes that wait for this one: title, ID and whether done.
    pub blocking: Vec<(String, String, bool)>,
    /// The titles around the loop this note is in, in the order they wait.
    pub cycle: Option<Vec<String>>,
    pub has_parent_role: bool,
}

/// The chips of the notes `value` links to: each with what the plan read of
/// it, or no mark for a link the plan has not read yet.
pub fn blocked_chips(value: Option<&Value>, deps: &[Dependency]) -> Vec<Chip> {
    let targets = value.map(link_targets).unwrap_or_default();
    targets
        .into_iter()
        .map(|title| {
            let norm = normalize_title(&title);
            let dep = deps.iter().find(|dep| normalize_title(&dep.title) == norm);
            match dep {
                Some(dep) => chip_of(dep),
                None => Chip {
                    title,
                    note: None,
                    mark: None,
                    tooltip: None,
                },
            }
        })
        .collect()
}

fn chip_of(dep: &Dependency) -> Chip {
    match &dep.target {
        DepTarget::Note(id) => Chip {
            title: dep.title.clone(),
            note: Some(id.clone()),
            mark: Some(if dep.done { Mark::Done } else { Mark::NotDone }),
            tooltip: None,
        },
        DepTarget::Missing(title) => Chip {
            title: title.clone(),
            note: None,
            mark: Some(Mark::Missing),
            tooltip: Some(missing_tooltip(title)),
        },
        DepTarget::NotShared => Chip {
            title: dep.title.clone(),
            note: None,
            mark: Some(Mark::NotDone),
            tooltip: None,
        },
    }
}

/// The tooltip of a struck-through chip.
pub fn missing_tooltip(title: &str) -> String {
    format!("No note called \u{201c}{title}\u{201d}")
}

/// The chips of the notes that wait for the note.
pub fn blocking_chips(blocking: &[(String, String, bool)]) -> Vec<Chip> {
    blocking
        .iter()
        .map(|(title, id, done)| Chip {
            title: title.clone(),
            note: Some(id.clone()),
            mark: Some(if *done { Mark::Done } else { Mark::NotDone }),
            tooltip: None,
        })
        .collect()
}

/// The warning for a loop: `Circular: A → B → A`, from the titles in the
/// order they wait for one another.
pub fn circular_text(titles: &[String]) -> String {
    let mut path: Vec<&str> = titles.iter().map(String::as_str).collect();
    if let Some(first) = titles.first() {
        path.push(first);
    }
    format!("Circular: {}", path.join(" \u{2192} "))
}

/// The two lines of a Progress row: `7 of 12 done`, and what is counted:
/// `3 child notes, 9 tasks`.
pub fn progress_words(progress: Progress) -> (String, String) {
    let counted = format!(
        "{}, {}",
        crate::text_stats::plural(progress.child_notes as usize, "child note", "child notes"),
        crate::text_stats::plural(progress.tasks as usize, "task", "tasks"),
    );
    (
        format!("{} of {} done", progress.done, progress.total),
        counted,
    )
}

/// The titles the note picker lists for `query`: those that contain it
/// (the ones that start with it first), not `exclude` (the note itself and
/// what it already waits for) and not a title a link can't hold. Case
/// doesn't matter.
pub fn matching_titles(titles: &[String], query: &str, exclude: &[String]) -> Vec<String> {
    let query = normalize_title(query);
    let excluded: Vec<String> = exclude.iter().map(|t| normalize_title(t)).collect();
    let mut starts: Vec<String> = Vec::new();
    let mut inside: Vec<String> = Vec::new();
    for title in titles {
        let norm = normalize_title(title);
        if norm.is_empty()
            || title.contains(['[', ']', '|', '\n'])
            || excluded.contains(&norm)
            || starts
                .iter()
                .chain(&inside)
                .any(|t| normalize_title(t) == norm)
        {
            continue;
        }
        if norm.starts_with(&query) {
            starts.push(title.clone());
        } else if norm.contains(&query) {
            inside.push(title.clone());
        }
    }
    starts.extend(inside);
    starts.truncate(PICKER_ROWS);
    starts
}

/// The value of a blocked-by property after `title` is added to it as
/// `[[title]]`: a list gets another item, text gets it after what is there,
/// and no value starts a list (or text, for a text property). A title the
/// value links already leaves it as it is.
pub fn with_link(current: Option<&Value>, title: &str, kind: PropertyType) -> Value {
    let link = format!("[[{title}]]");
    let norm = normalize_title(title);
    if let Some(value) = current
        && link_targets(value)
            .iter()
            .any(|t| normalize_title(t) == norm)
    {
        return value.clone();
    }
    match current {
        Some(Value::List(items)) => {
            let mut items = items.clone();
            items.push(Value::Text(link));
            Value::List(items)
        }
        Some(Value::Text(text)) if !text.trim().is_empty() => {
            Value::Text(format!("{}, {link}", text.trim().trim_end_matches(',')))
        }
        _ if kind == PropertyType::List => Value::List(vec![Value::Text(link)]),
        _ => Value::Text(link),
    }
}

#[cfg(test)]
#[path = "inspector_plan_model_tests.rs"]
mod tests;
