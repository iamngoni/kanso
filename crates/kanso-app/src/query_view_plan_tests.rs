use kanso_core::DocType;
use kanso_core::plan::PlanSpec;
use kanso_core::properties::Value;
use kanso_core::query_view::{evaluate_with, parse};
use kanso_core::schema::{PropertyDef, PropertyType};
use kanso_store::{Origin, Put, Store};
use serde_json::json;

use super::*;

fn def(key: &str, kind: PropertyType, options: &[&str]) -> PropertyDef {
    PropertyDef {
        key: key.into(),
        kind,
        options: options.iter().map(|o| (*o).to_owned()).collect(),
    }
}

/// A notebook with priority, parent and blocked-by, and a launch note with
/// two children (one done by status) and a task, plus one note it waits for.
fn seed() -> (tempfile::TempDir, Store) {
    let dir = tempfile::tempdir().unwrap();
    let store = Store::open(dir.path().join("kanso.db")).unwrap();
    store
        .put(
            DocType::Book,
            json!({"_id": "book:p", "name": "Projects"}),
            Put::Upsert,
            Origin::Ui,
        )
        .unwrap();
    store
        .set_notebook_properties(
            "book:p",
            &[
                def("priority", PropertyType::Select, &["High", "Medium", "Low"]),
                def("parent", PropertyType::Text, &[]),
                def("blocked-by", PropertyType::List, &[]),
            ],
            Origin::Ui,
        )
        .unwrap();
    store
        .set_plan(
            "book:p",
            Some(&PlanSpec {
                priority: Some("priority".into()),
                blocked_by: Some("blocked-by".into()),
                parent: Some("parent".into()),
                ..PlanSpec::default()
            }),
            Vec::new(),
            Origin::Ui,
        )
        .unwrap();
    let note = |id: &str, title: &str, body: &str, status: &str| {
        store
            .put(
                DocType::Note,
                json!({"_id": id, "title": title, "body": body, "bookId": "book:p", "status": status}),
                Put::Upsert,
                Origin::Ui,
            )
            .unwrap();
    };
    note("note:launch", "Launch", "- [ ] ship\n", "active");
    note(
        "note:design",
        "Design",
        "---\nparent: \"[[Launch]]\"\npriority: Low\n---\n",
        "completed",
    );
    note(
        "note:build",
        "Build",
        "---\nparent: \"[[Launch]]\"\npriority: High\nblocked-by: [\"[[Spec]]\"]\n---\n",
        "active",
    );
    note(
        "note:spec",
        "Spec",
        "---\npriority: Medium\n---\n",
        "active",
    );
    (dir, store)
}

fn notes_of(store: &Store) -> Vec<ViewNote> {
    store
        .query_view_notes_with_body(false)
        .unwrap()
        .into_iter()
        .map(ViewNote::from)
        .collect()
}

#[test]
fn progress_and_blocked_columns_come_from_the_plan() {
    let (_dir, store) = seed();
    let notes = notes_of(&store);
    let spec = parse("from: book:Projects\ncolumns: progress, blocked\nsort: title").unwrap();
    let supplied = supplied_for(&store, &spec, &notes, None);
    let rows = evaluate_with(&spec, &notes, None, &supplied);
    let cell = |title: &str, column: usize| {
        rows.iter()
            .find(|row| row.title == title)
            .and_then(|row| row.cells[column].clone())
    };
    // Launch counts its task and its two children: the completed one is done.
    assert_eq!(cell("Launch", 0), Some(Value::Text("1/3".into())));
    assert_eq!(cell("Build", 1), Some(Value::Text("Blocked".into())));
    assert_eq!(cell("Spec", 1), None);
    assert_eq!(cell("Spec", 0), None);
}

#[test]
fn a_sort_by_a_select_follows_its_options_not_the_alphabet() {
    let (_dir, store) = seed();
    let notes = notes_of(&store);
    let spec =
        parse("from: book:Projects has:priority\ncolumns: priority\nsort: priority").unwrap();
    let supplied = supplied_for(&store, &spec, &notes, None);
    assert_eq!(
        supplied.options.get("priority").map(Vec::as_slice),
        Some(["High".to_owned(), "Medium".to_owned(), "Low".to_owned()].as_slice())
    );
    let titles: Vec<String> = evaluate_with(&spec, &notes, None, &supplied)
        .into_iter()
        .map(|row| row.title)
        .collect();
    assert_eq!(titles, ["Build", "Spec", "Design"]);
}

#[test]
fn a_query_that_needs_neither_reads_nothing() {
    let (_dir, store) = seed();
    let notes = notes_of(&store);
    let spec = parse("from: book:Projects\ncolumns: updated\nsort: title").unwrap();
    assert_eq!(
        supplied_for(&store, &spec, &notes, None),
        Supplied::default()
    );
}
