//! What a notebook's plan adds to its board (priority, blocked, progress,
//! done lanes and the card order) and to the Schedule (milestones). CI pins
//! the seed with `PROPTEST_RNG_SEED`.

use kanso_core::DocType;
use kanso_core::dates::Date;
use kanso_core::plan::{DoneRule, PlanSpec};
use kanso_core::schema::{BoardOrder, BoardSpec, PropertyDef, PropertyType};
use kanso_engine::board::{Card, Lane, grouped_board, property_board};
use kanso_engine::schedule::{ScheduleKind, ScheduleQuery, schedule};
use kanso_store::{NoteSummary, Origin, Put, Store};
use serde_json::json;

fn def(key: &str, kind: PropertyType, options: &[&str]) -> PropertyDef {
    PropertyDef {
        key: key.into(),
        kind,
        options: options.iter().map(|o| (*o).to_owned()).collect(),
    }
}

fn summary(id: &str) -> NoteSummary {
    NoteSummary {
        id: id.into(),
        rev: String::new(),
        title: id.into(),
        snippet: String::new(),
        book_id: "book:p".into(),
        status: kanso_core::NoteStatus::None,
        tags: Vec::new(),
        pinned: false,
        updated_at: 0,
        created_at: 0,
        tasks_done: 0,
        tasks_total: 0,
        locked: false,
        canvas: false,
    }
}

fn open(order: BoardOrder, with_plan: bool) -> (tempfile::TempDir, Store) {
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
                def("stage", PropertyType::Select, &["Todo", "Done"]),
                def("priority", PropertyType::Select, &["High", "Low"]),
                def("due", PropertyType::Date, &[]),
                def("blocked-by", PropertyType::List, &[]),
                def("parent", PropertyType::Text, &[]),
                def("milestone", PropertyType::Bool, &[]),
            ],
            Origin::Ui,
        )
        .unwrap();
    store
        .set_notebook_board(
            "book:p",
            Some(&BoardSpec {
                by: "stage".into(),
                lanes: Vec::new(),
                show_unset: true,
                order,
            }),
            Origin::Ui,
        )
        .unwrap();
    if with_plan {
        store
            .set_plan(
                "book:p",
                Some(&PlanSpec {
                    end: Some("due".into()),
                    priority: Some("priority".into()),
                    blocked_by: Some("blocked-by".into()),
                    parent: Some("parent".into()),
                    milestone: Some("milestone".into()),
                    done: Some(DoneRule {
                        key: "stage".into(),
                        values: vec!["Done".into()],
                    }),
                    ..PlanSpec::default()
                }),
                Vec::new(),
                Origin::Ui,
            )
            .unwrap();
    }
    (dir, store)
}

fn note(store: &Store, id: &str, title: &str, body: &str) {
    store
        .put(
            DocType::Note,
            json!({"_id": id, "title": title, "bookId": "book:p", "body": body}),
            Put::Upsert,
            Origin::Ui,
        )
        .unwrap();
}

fn titles(store: &Store, order: BoardOrder) -> Vec<String> {
    let group = property_board(store, "book:p").unwrap().unwrap();
    assert_eq!(group.order, order);
    let notes = ["note:a", "note:b", "note:c", "note:d"]
        .into_iter()
        .map(summary)
        .collect();
    let board = grouped_board(store, group, notes).unwrap();
    let todo = board
        .columns()
        .into_iter()
        .find(|(lane, _)| *lane == Lane::Value("Todo".into()))
        .unwrap()
        .1;
    todo.into_iter()
        .map(|ix| match &board.cards[ix] {
            Card::Note(n) => n.id.clone(),
            Card::Task(_) => unreachable!(),
        })
        .collect()
}

fn fill(store: &Store) {
    note(
        store,
        "note:a",
        "A",
        "---\nstage: Todo\npriority: Low\ndue: 2026-12-01\n---\n",
    );
    note(
        store,
        "note:b",
        "B",
        "---\nstage: Todo\npriority: High\ndue: 2026-12-20\n---\n",
    );
    note(
        store,
        "note:c",
        "C",
        "---\nstage: Todo\ndue: 2026-12-05\n---\n",
    );
    note(
        store,
        "note:d",
        "D",
        "---\nstage: Todo\npriority: High\ndue: 2026-12-10\n---\n",
    );
}

#[test]
fn cards_are_ordered_by_priority_then_end_date() {
    let (_dir, store) = open(BoardOrder::Priority, true);
    fill(&store);
    // High first (earlier end first), then Low, then no priority.
    assert_eq!(
        titles(&store, BoardOrder::Priority),
        ["note:d", "note:b", "note:a", "note:c"]
    );
}

#[test]
fn cards_are_ordered_by_end_date_then_priority() {
    let (_dir, store) = open(BoardOrder::End, true);
    fill(&store);
    assert_eq!(
        titles(&store, BoardOrder::End),
        ["note:a", "note:c", "note:d", "note:b"]
    );
}

#[test]
fn a_manual_board_keeps_the_order_the_notes_came_in() {
    let (_dir, store) = open(BoardOrder::Manual, true);
    fill(&store);
    assert_eq!(
        titles(&store, BoardOrder::Manual),
        ["note:a", "note:b", "note:c", "note:d"]
    );
}

#[test]
fn a_board_without_plan_roles_has_no_plan_cards() {
    // The notebook has properties with the usual names but the board's
    // order only needs them, so a priority order still works without a
    // saved plan.
    let (_dir, store) = open(BoardOrder::Priority, false);
    fill(&store);
    assert_eq!(
        titles(&store, BoardOrder::Priority),
        ["note:d", "note:b", "note:a", "note:c"]
    );
    // And a notebook with no such properties adds nothing.
    let dir = tempfile::tempdir().unwrap();
    let bare = Store::open(dir.path().join("kanso.db")).unwrap();
    bare.put(
        DocType::Book,
        json!({"_id": "book:p", "name": "P"}),
        Put::Upsert,
        Origin::Ui,
    )
    .unwrap();
    note(&bare, "note:a", "A", "x");
    assert!(
        kanso_engine::board::card_plans(&bare, &[summary("note:a")])
            .unwrap()
            .is_empty()
    );
}

#[test]
fn cards_carry_priority_blocked_and_progress() {
    let (_dir, store) = open(BoardOrder::Manual, true);
    note(
        &store,
        "note:a",
        "Design",
        "---\nstage: Todo\npriority: High\n---\n",
    );
    note(
        &store,
        "note:b",
        "Build",
        "---\nstage: Todo\nblocked-by: [\"[[Design]]\"]\nparent: \"[[Plan]]\"\n---\n- [x] one\n- [ ] two\n",
    );
    note(&store, "note:c", "Plan", "---\nstage: Todo\n---\n");
    let group = property_board(&store, "book:p").unwrap().unwrap();
    assert_eq!(group.done_lanes, ["Done"]);
    assert!(group.is_done_lane(&Lane::Value("Done".into())));
    assert!(!group.is_done_lane(&Lane::Value("Todo".into())));
    let notes = ["note:a", "note:b", "note:c"]
        .into_iter()
        .map(summary)
        .collect();
    let board = grouped_board(&store, group, notes).unwrap();
    let plan_of = |id: &str| {
        let card = board
            .cards
            .iter()
            .find(|c| matches!(c, Card::Note(n) if n.id == id))
            .unwrap();
        board.plan_of(card).unwrap().clone()
    };
    assert_eq!(plan_of("note:a").priority, Some((0, "High".into())));
    let build = plan_of("note:b");
    assert!(build.blocked);
    assert_eq!(build.blocked_by_titles, ["Design"]);
    assert_eq!((build.progress.done, build.progress.total), (1, 2));
    // Plan rolls the child up.
    let top = plan_of("note:c");
    assert_eq!(
        (
            top.progress.done,
            top.progress.total,
            top.progress.child_notes
        ),
        (1, 3, 1)
    );
    assert!(!top.blocked);
}

#[test]
fn a_milestone_is_flagged_on_the_schedule() {
    let (_dir, store) = open(BoardOrder::Manual, true);
    note(
        &store,
        "note:m",
        "Beta",
        "---\nmilestone: true\ndue: 2026-12-22\n---\n",
    );
    note(
        &store,
        "note:w",
        "Work",
        "---\nmilestone: false\ndue: 2026-12-22\n---\n",
    );
    let from = Date::new(2026, 12, 1).unwrap();
    let to = Date::new(2027, 1, 1).unwrap();
    let items = schedule(&store, &ScheduleQuery::new(from..to)).unwrap();
    let notes: Vec<(&str, bool)> = items
        .iter()
        .filter(|i| i.kind == ScheduleKind::Note)
        .map(|i| (i.note_title.as_str(), i.milestone))
        .collect();
    assert_eq!(notes, [("Beta", true), ("Work", false)]);
}

#[test]
fn a_date_move_is_undone_the_way_a_board_move_is() {
    let (_dir, store) = open(BoardOrder::Manual, true);
    let body = "---\ndue: 2026-12-10T09:30\n---\nText\n";
    note(&store, "note:a", "A", body);
    let undo = kanso_engine::plan::move_dates(
        &store,
        "note:a",
        &kanso_engine::plan::DateEdit::Move(4),
        10_000,
        Origin::Ui,
    )
    .unwrap()
    .expect("the date moved");
    let moved = store.note("note:a").unwrap().unwrap().body;
    assert!(moved.contains("2026-12-14T09:30"), "{moved}");
    assert!(kanso_engine::board::undo_move(&store, &undo).unwrap());
    assert_eq!(store.note("note:a").unwrap().unwrap().body, body);
    // Moving by nothing writes nothing and leaves nothing to undo.
    let none = kanso_engine::plan::move_dates(
        &store,
        "note:a",
        &kanso_engine::plan::DateEdit::Move(0),
        20_000,
        Origin::Ui,
    )
    .unwrap();
    assert!(none.is_none());
}
