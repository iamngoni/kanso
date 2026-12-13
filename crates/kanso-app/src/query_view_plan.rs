//! What a query view's `progress` and `blocked` columns, and a sort by a
//! select property, need that the notes alone can't say: each listed note's
//! rolled-up progress and whether it is blocked (from its plan), and the
//! options of the select it is sorted by, in their order.

use std::collections::HashSet;

use kanso_core::query_view::{self, Column, PlanCell, Supplied, ViewNote, ViewSpec};
use kanso_core::schema::PropertyType;
use kanso_engine::plan::{PlanItem, PlanQuery, plan};
use kanso_store::Store;

/// Whether `spec` needs the plan: a progress or blocked column, or a sort
/// by one.
fn wants_plan(spec: &ViewSpec) -> bool {
    let plan_column = |column: &Column| matches!(column, Column::Progress | Column::Blocked);
    spec.columns.iter().any(plan_column)
        || spec.sort.as_ref().is_some_and(|s| plan_column(&s.column))
}

/// The key `spec` sorts by when it is a property, in lower case.
fn sorted_property(spec: &ViewSpec) -> Option<String> {
    match spec.sort.as_ref().map(|sort| &sort.column) {
        Some(Column::Property(key)) => Some(key.to_lowercase()),
        _ => None,
    }
}

/// What to give [`query_view::evaluate_with`] for `spec` over `notes`: the
/// plan cell of each note the query lists (read per notebook, a notebook's
/// notes through its own plan fields) and the select options it sorts by.
/// Nothing is read for a query that needs neither.
pub fn supplied_for(
    store: &Store,
    spec: &ViewSpec,
    notes: &[ViewNote],
    self_id: Option<&str>,
) -> Supplied {
    let mut supplied = Supplied::default();
    let (wants, sorted) = (wants_plan(spec), sorted_property(spec));
    if !wants && sorted.is_none() {
        return supplied;
    }
    // The notes the query lists, before its sort and limit cut them.
    let mut open = spec.clone();
    open.sort = None;
    open.limit = None;
    let listed: HashSet<String> = query_view::evaluate(&open, notes, self_id)
        .into_iter()
        .map(|row| row.id)
        .collect();
    let mut books: Vec<String> = Vec::new();
    for note in notes.iter().filter(|n| listed.contains(&n.id)) {
        if !books.contains(&note.book_id) {
            books.push(note.book_id.clone());
        }
    }
    if let Some(key) = sorted {
        for book in &books {
            let defs = store.notebook_properties(book).unwrap_or_default();
            if let Some(def) = defs
                .iter()
                .find(|d| d.kind == PropertyType::Select && d.key.eq_ignore_ascii_case(&key))
            {
                supplied
                    .options
                    .entry(key.clone())
                    .or_insert_with(|| def.options.clone());
            }
        }
    }
    if wants && !books.is_empty() {
        let query = PlanQuery {
            books,
            include_children: false,
            scope: None,
        };
        if let Ok(read) = plan(store, &query) {
            for item in read.items {
                if item.locked || !listed.contains(&item.note_id) {
                    continue;
                }
                let cell = cell_of(&item);
                supplied.plan.insert(item.note_id, cell);
            }
        }
    }
    supplied
}

/// A note's plan cell: its progress when it has anything to count, and
/// whether it waits for another note that isn't done.
fn cell_of(item: &PlanItem) -> PlanCell {
    PlanCell {
        progress: (item.progress.total > 0).then_some((item.progress.done, item.progress.total)),
        blocked: item.blocked && !item.done,
    }
}

#[cfg(test)]
#[path = "query_view_plan_tests.rs"]
mod tests;
