//! A notebook's plan on the phone: the Plan settings rows and what saving
//! them writes, a note's blocked-by, blocking and progress, what a board
//! card shows of its plan, the order of a lane, task priority, milestones on
//! the Schedule and the line on a notebook's home.

mod common;

use std::sync::Arc;

use common::*;
use kanso_core::plan::PlanSpec;
use kanso_core::schema::{BoardSpec, PropertyDef, PropertyType};
use kanso_mobile::{
    BoardKind, BoardLane, BoardOrderChoice, CardKey, CardMoved, DayDate, KansoError, ListPlace,
    ListQuery, PlanDraft, PlanLinkState, PlanPick, PlanRole, PlanRolePick, ScheduleRequest,
    ScheduleRowKind, TaskListQuery, TaskPriority, TaskSort,
};
use kanso_store::{Origin, Store};
use kanso_sync::MemoryServer;
use proptest::prelude::*;
use proptest::test_runner::FileFailurePersistence;
use serde_json::json;

fn config(cases: u32) -> ProptestConfig {
    ProptestConfig {
        cases,
        failure_persistence: Some(Box::new(FileFailurePersistence::WithSource("regressions"))),
        ..ProptestConfig::default()
    }
}

fn def(key: &str, kind: PropertyType, options: &[&str]) -> PropertyDef {
    PropertyDef {
        key: key.into(),
        kind,
        options: options.iter().map(|o| (*o).to_owned()).collect(),
    }
}

/// A notebook "Work" with the usual plan properties and a board by `stage`,
/// whose plan fields name the usual keys and `stage: Done` as done. It holds:
/// "API contract" (Done, High), "Design review" (In progress), and
/// "Build the beta" (Planned, High, blocked by both of them and a note that
/// doesn't exist).
fn work() -> (Phone, String, Vec<String>) {
    let mut book_id = String::new();
    let mut ids = Vec::new();
    let phone = phone_with(&Arc::new(MemoryServer::new()), |store| {
        book_id = book(store, "Work");
        store
            .set_notebook_properties(
                &book_id,
                &[
                    def(
                        "stage",
                        PropertyType::Select,
                        &["Planned", "In progress", "Done"],
                    ),
                    def("priority", PropertyType::Select, &["High", "Medium", "Low"]),
                    def("due", PropertyType::Date, &[]),
                    def("blocked-by", PropertyType::List, &[]),
                    def("milestone", PropertyType::Bool, &[]),
                ],
                Origin::Ui,
            )
            .unwrap();
        store
            .set_notebook_board(
                &book_id,
                Some(&BoardSpec {
                    by: "stage".into(),
                    lanes: Vec::new(),
                    show_unset: true,
                    order: Default::default(),
                }),
                Origin::Ui,
            )
            .unwrap();
        store
            .set_plan(
                &book_id,
                Some(&PlanSpec {
                    end: Some("due".into()),
                    priority: Some("priority".into()),
                    blocked_by: Some("blocked-by".into()),
                    milestone: Some("milestone".into()),
                    done: Some(kanso_core::plan::DoneRule {
                        key: "stage".into(),
                        values: vec!["Done".into()],
                    }),
                    ..PlanSpec::default()
                }),
                Vec::new(),
                Origin::Ui,
            )
            .unwrap();
        for (title, body) in [
            (
                "API contract",
                "---\nstage: Done\npriority: High\ndue: 2026-12-10\n---\n- [ ] one\n- [x] two\n",
            ),
            (
                "Design review",
                "---\nstage: In progress\npriority: Medium\ndue: 2026-12-12\n---\nbody",
            ),
            (
                "Build the beta",
                "---\nstage: Planned\npriority: High\ndue: 2026-12-20\nblocked-by:\n  - \"[[Design review]]\"\n  - \"[[API contract]]\"\n  - \"[[Not a note]]\"\n---\nbody",
            ),
            (
                "Beta",
                "---\nstage: Planned\nmilestone: true\ndue: 2999-01-01\n---\nbody",
            ),
        ] {
            ids.push(raw_note(
                store,
                json!({"title": title, "body": body, "bookId": book_id}),
            ));
        }
    });
    (phone, book_id, ids)
}

fn in_book(id: &str) -> ListQuery {
    ListQuery {
        place: ListPlace::Notebook { id: id.into() },
        ..ListQuery::default()
    }
}

fn row(settings: &kanso_mobile::PlanSettings, role: PlanRole) -> &kanso_mobile::PlanRoleRow {
    settings.rows.iter().find(|row| row.role == role).unwrap()
}

fn pick(role: PlanRole, pick: PlanPick) -> PlanRolePick {
    PlanRolePick { role, pick }
}

fn all_unset() -> Vec<PlanRolePick> {
    [
        PlanRole::Start,
        PlanRole::End,
        PlanRole::Priority,
        PlanRole::BlockedBy,
        PlanRole::Parent,
        PlanRole::Milestone,
    ]
    .into_iter()
    .map(|role| pick(role, PlanPick::Unset))
    .collect()
}

// no-prop-test: the rows the sheet shows for a fixed notebook.
#[test]
fn settings_list_each_role_with_the_properties_that_fit() {
    let (phone, book, _) = work();
    let settings = phone.library.plan_settings(&book).unwrap();
    assert_eq!(settings.name, "Work");
    assert_eq!(
        settings.subtitle,
        "Which of this notebook's properties the board, Timeline and progress read."
    );
    let labels: Vec<&str> = settings.rows.iter().map(|r| r.label.as_str()).collect();
    assert_eq!(
        labels,
        [
            "Start",
            "End",
            "Priority",
            "Blocked by",
            "Parent",
            "Milestone"
        ]
    );
    let end = row(&settings, PlanRole::End);
    assert_eq!(end.key.as_deref(), Some("due"));
    assert_eq!(end.help, "When a note is due.");
    assert_eq!(end.candidates, ["due"]);
    assert_eq!(end.usual_key, "due");
    assert!(!end.missing);
    assert_eq!(row(&settings, PlanRole::Start).key, None);
    assert_eq!(
        row(&settings, PlanRole::Priority).candidates,
        ["stage", "priority"]
    );
    assert_eq!(settings.done.key.as_deref(), Some("stage"));
    assert_eq!(settings.done.values, ["Done"]);
    assert_eq!(settings.done.candidates.len(), 2);
    assert_eq!(
        settings.done.help,
        "Which values mean a note is finished. A completed status always counts."
    );
}

// no-prop-test: a notebook with no plan fields reads the usual names.
#[test]
fn a_notebook_without_plan_fields_shows_the_usual_names() {
    let phone = phone_with(&Arc::new(MemoryServer::new()), |store| {
        let id = book(store, "Plain");
        store
            .set_notebook_properties(
                &id,
                &[
                    def("due", PropertyType::Date, &[]),
                    def("priority", PropertyType::Select, &["Urgent", "High"]),
                ],
                Origin::Ui,
            )
            .unwrap();
    });
    let id = phone.library.notebooks().unwrap()[0].id.clone();
    let settings = phone.library.plan_settings(&id).unwrap();
    assert_eq!(row(&settings, PlanRole::End).key.as_deref(), Some("due"));
    assert_eq!(
        row(&settings, PlanRole::Priority).key.as_deref(),
        Some("priority")
    );
    assert_eq!(row(&settings, PlanRole::Start).key, None);
}

// no-prop-test: one save, then what it wrote.
#[test]
fn saving_writes_the_fields_and_the_properties_a_new_row_makes() {
    let (phone, book, _) = work();
    let mut picks = all_unset();
    picks[0] = pick(PlanRole::Start, PlanPick::New);
    picks[1] = pick(PlanRole::End, PlanPick::Key { key: "due".into() });
    picks[4] = pick(PlanRole::Parent, PlanPick::New);
    phone
        .library
        .save_plan(
            &book,
            PlanDraft {
                picks,
                done_key: Some("stage".into()),
                done_values: vec!["Done".into(), "In progress".into()],
            },
        )
        .unwrap();
    let settings = phone.library.plan_settings(&book).unwrap();
    let start = row(&settings, PlanRole::Start);
    assert_eq!(start.key.as_deref(), Some("start"));
    assert!(!start.missing);
    assert_eq!(
        row(&settings, PlanRole::Parent).key.as_deref(),
        Some("parent")
    );
    // Unset roles stay unset though a property has their usual name.
    assert_eq!(row(&settings, PlanRole::Priority).key, None);
    assert_eq!(settings.done.values, ["Done", "In progress"]);
    let store = Store::open(phone.path()).unwrap();
    let kinds: Vec<(String, PropertyType)> = store
        .notebook_properties(&book)
        .unwrap()
        .into_iter()
        .map(|d| (d.key, d.kind))
        .collect();
    assert!(kinds.contains(&("start".into(), PropertyType::Date)));
    assert!(kinds.contains(&("parent".into(), PropertyType::Text)));
}

// no-prop-test: the refusal's words and that nothing is written.
#[test]
fn a_refused_draft_says_why_and_writes_nothing() {
    let (phone, book, _) = work();
    let mut picks = all_unset();
    picks[1] = pick(
        PlanRole::End,
        PlanPick::Key {
            key: "priority".into(),
        },
    );
    picks[0] = pick(PlanRole::Start, PlanPick::New);
    let err = phone
        .library
        .save_plan(
            &book,
            PlanDraft {
                picks,
                done_key: None,
                done_values: Vec::new(),
            },
        )
        .unwrap_err();
    let KansoError::Invalid { message } = err else {
        panic!("expected a refusal, got {err:?}");
    };
    assert_eq!(
        message,
        "The property 'priority' can't be the End: it isn't a date."
    );
    let settings = phone.library.plan_settings(&book).unwrap();
    assert_eq!(row(&settings, PlanRole::End).key.as_deref(), Some("due"));
    let store = Store::open(phone.path()).unwrap();
    assert!(
        !store
            .notebook_properties(&book)
            .unwrap()
            .iter()
            .any(|d| d.key == "start")
    );
}

// no-prop-test: a role whose property was retyped reads "(missing)".
#[test]
fn a_role_whose_property_went_is_missing() {
    let (phone, book, _) = work();
    let store = Store::open(phone.path()).unwrap();
    store
        .set_notebook_properties(
            &book,
            &[def("stage", PropertyType::Select, &["Planned", "Done"])],
            Origin::Ui,
        )
        .unwrap();
    let settings = phone.library.plan_settings(&book).unwrap();
    let end = row(&settings, PlanRole::End);
    assert_eq!(end.key.as_deref(), Some("due"));
    assert!(end.missing);
    assert!(end.candidates.is_empty());
}

// no-prop-test: "Use the usual names" for a fixed notebook.
#[test]
fn the_usual_names_make_what_is_missing() {
    let (phone, book, _) = work();
    let draft = phone.library.plan_usual_names(&book).unwrap();
    let of = |role: PlanRole| {
        draft
            .picks
            .iter()
            .find(|p| p.role == role)
            .unwrap()
            .pick
            .clone()
    };
    assert_eq!(of(PlanRole::End), PlanPick::Key { key: "due".into() });
    assert_eq!(of(PlanRole::Start), PlanPick::New);
    assert_eq!(of(PlanRole::Parent), PlanPick::New);
    assert_eq!(draft.done_key.as_deref(), Some("stage"));
    phone.library.save_plan(&book, draft).unwrap();
    let settings = phone.library.plan_settings(&book).unwrap();
    for row in &settings.rows {
        assert_eq!(row.key.as_deref(), Some(row.usual_key.as_str()));
        assert!(!row.missing);
    }
}

// no-prop-test: the card data of a fixed plan.
#[test]
fn cards_carry_priority_blocked_and_progress() {
    let (phone, book, _) = work();
    let board = phone
        .library
        .board(BoardKind::Notes, in_book(&book))
        .unwrap();
    assert_eq!(board.plan_book.as_deref(), Some(book.as_str()));
    let card = |title: &str| {
        board
            .columns
            .iter()
            .flat_map(|c| c.cards.iter())
            .find(|c| c.title == title)
            .unwrap()
    };
    let beta = card("Build the beta");
    assert!(beta.blocked);
    // Done and missing notes hold nothing back.
    assert_eq!(beta.blocked_by, ["Design review"]);
    let priority = beta.priority.as_ref().unwrap();
    assert_eq!((priority.label.as_str(), priority.rank), ("High", 0));
    let api = card("API contract");
    assert!(!api.blocked);
    let progress = api.progress.unwrap();
    assert_eq!((progress.done, progress.total), (1, 2));
    assert_eq!(card("Design review").priority.as_ref().unwrap().rank, 1);
    assert!(card("Design review").progress.is_none());
}

// no-prop-test: a blocked card goes in a done lane with words and undo.
#[test]
fn moving_a_blocked_card_to_done_says_what_it_waits_for() {
    let (phone, book, ids) = work();
    let done = BoardLane::Value {
        value: "Done".into(),
    };
    let moved = phone
        .library
        .move_card(CardKey::Note { id: ids[2].clone() }, done, 1)
        .unwrap();
    let CardMoved::Changed { message, undo } = moved else {
        panic!("expected a move, got {moved:?}");
    };
    assert_eq!(message.as_deref(), Some("Design review isn't done yet"));
    let board = phone
        .library
        .board(BoardKind::Notes, in_book(&book))
        .unwrap();
    let lane = |name: &str| -> Vec<String> {
        board
            .columns
            .iter()
            .find(|c| c.label == name)
            .unwrap()
            .cards
            .iter()
            .map(|c| c.title.clone())
            .collect()
    };
    assert!(lane("Done").contains(&"Build the beta".to_owned()));
    phone.library.undo(undo.unwrap()).unwrap();
    let board = phone
        .library
        .board(BoardKind::Notes, in_book(&book))
        .unwrap();
    assert!(
        !board
            .columns
            .iter()
            .find(|c| c.label == "Done")
            .unwrap()
            .cards
            .iter()
            .any(|c| c.title == "Build the beta")
    );
}

// no-prop-test: a card that waits for nothing moves with the usual words.
#[test]
fn moving_an_unblocked_card_to_done_is_quiet() {
    let (phone, _, ids) = work();
    let moved = phone
        .library
        .move_card(
            CardKey::Note { id: ids[1].clone() },
            BoardLane::Value {
                value: "Done".into(),
            },
            1,
        )
        .unwrap();
    let CardMoved::Changed { message, .. } = moved else {
        panic!("expected a move");
    };
    assert_eq!(message.as_deref(), Some("Moved to Done."));
}

// no-prop-test: the order setting for a fixed lane.
#[test]
fn a_board_orders_its_cards_as_the_setting_says() {
    let (phone, book, _) = work();
    let planned = |library: &kanso_mobile::Library| -> Vec<String> {
        library
            .board(BoardKind::Notes, in_book(&book))
            .unwrap()
            .columns
            .into_iter()
            .find(|c| c.label == "Planned")
            .unwrap()
            .cards
            .into_iter()
            .map(|c| c.title)
            .collect()
    };
    // Manual: as the notes came.
    let manual = planned(&phone.library);
    assert_eq!(
        phone
            .library
            .board(BoardKind::Notes, in_book(&book))
            .unwrap()
            .setup
            .unwrap()
            .order,
        BoardOrderChoice::Manual
    );
    assert_eq!(manual.len(), 2);
    phone
        .library
        .set_board_order(&book, BoardOrderChoice::Priority)
        .unwrap();
    // High (Build the beta) before no priority (Beta).
    assert_eq!(planned(&phone.library), ["Build the beta", "Beta"]);
    phone
        .library
        .set_board_order(&book, BoardOrderChoice::End)
        .unwrap();
    assert_eq!(planned(&phone.library), ["Build the beta", "Beta"]);
    assert_eq!(
        phone
            .library
            .board(BoardKind::Notes, in_book(&book))
            .unwrap()
            .setup
            .unwrap()
            .order,
        BoardOrderChoice::End
    );
}

// no-prop-test: a note's links for a fixed plan.
#[test]
fn a_notes_plan_lists_what_it_waits_for_and_what_waits_for_it() {
    let (phone, _, ids) = work();
    let beta = phone.library.note_plan(&ids[2]).unwrap().unwrap();
    assert_eq!(beta.blocked_by_key.as_deref(), Some("blocked-by"));
    let states: Vec<(&str, PlanLinkState)> = beta
        .blocked_by
        .iter()
        .map(|l| (l.title.as_str(), l.state))
        .collect();
    assert_eq!(
        states,
        [
            ("Design review", PlanLinkState::Open),
            ("API contract", PlanLinkState::Done),
            ("Not a note", PlanLinkState::Missing),
        ]
    );
    assert!(beta.blocked);
    assert!(beta.circular.is_none());
    let design = phone.library.note_plan(&ids[1]).unwrap().unwrap();
    assert_eq!(design.blocking.len(), 1);
    assert_eq!(design.blocking[0].title, "Build the beta");
    let api = phone.library.note_plan(&ids[0]).unwrap().unwrap();
    assert_eq!((api.done, api.total, api.tasks), (1, 2, 2));
}

// no-prop-test: a notebook with no plan fields has no plan to show.
#[test]
fn a_note_in_an_unplanned_notebook_has_no_plan() {
    let phone = lone_phone();
    let id = note(&phone.library, "Plain", "body");
    assert!(phone.library.note_plan(&id).unwrap().is_none());
}

// no-prop-test: a loop of two notes, worded for the inspector.
#[test]
fn a_loop_is_named_and_blocks_nothing() {
    let (phone, _, ids) = work();
    let store = Store::open(phone.path()).unwrap();
    store
        .set_note_property(
            &ids[1],
            "blocked-by",
            &kanso_core::properties::Value::List(vec![kanso_core::properties::Value::Text(
                "[[Build the beta]]".into(),
            )]),
            2,
            Origin::Ui,
        )
        .unwrap();
    let design = phone.library.note_plan(&ids[1]).unwrap().unwrap();
    assert_eq!(
        design.circular.as_deref(),
        Some("Circular: Design review → Build the beta → Design review")
    );
    assert!(!design.blocked);
}

// no-prop-test: the picker's list for a fixed library.
#[test]
fn the_picker_offers_other_notes_by_title() {
    let (phone, _, ids) = work();
    let all = phone.library.plan_note_choices(&ids[2], "").unwrap();
    assert_eq!(all.len(), 3);
    assert!(all.iter().all(|c| c.id != ids[2]));
    assert!(all.iter().all(|c| c.notebook == "Work"));
    let some = phone.library.plan_note_choices(&ids[2], "design").unwrap();
    assert_eq!(some.len(), 1);
    assert_eq!(some[0].title, "Design review");
}

// no-prop-test: refusals of the blocked-by writes.
#[test]
fn a_note_cannot_wait_for_itself_or_without_the_property() {
    let (phone, _, ids) = work();
    assert!(matches!(
        phone.library.add_blocker(&ids[0], &ids[0], 1),
        Err(KansoError::Invalid { .. })
    ));
    let plain = lone_phone();
    let a = note(&plain.library, "A", "");
    let b = note(&plain.library, "B", "");
    assert!(matches!(
        plain.library.add_blocker(&a, &b, 1),
        Err(KansoError::Invalid { .. })
    ));
}

proptest! {
    #![proptest_config(config(24))]

    // Adding a blocker links it once, and removing it takes only it away.
    #[test]
    fn adding_then_removing_a_blocker_round_trips(title in "[A-Za-z][A-Za-z0-9 ]{0,18}[A-Za-z0-9]") {
        prop_assume!(!["API contract", "Design review", "Build the beta", "Beta", "Not a note"]
            .iter().any(|t| t.eq_ignore_ascii_case(title.trim())));
        let (phone, _, ids) = work();
        let store = Store::open(phone.path()).unwrap();
        let book_id = store.books().unwrap()[0].id.clone();
        let blocker = raw_note(&store, json!({"title": title, "body": "x", "bookId": book_id}));
        let before = phone.library.note_plan(&ids[3]).unwrap().unwrap().blocked_by.len();
        phone.library.add_blocker(&ids[3], &blocker, 10).unwrap();
        // Twice is once.
        phone.library.add_blocker(&ids[3], &blocker, 11).unwrap();
        let with = phone.library.note_plan(&ids[3]).unwrap().unwrap();
        prop_assert_eq!(with.blocked_by.len(), before + 1);
        let link = with.blocked_by.last().unwrap();
        prop_assert_eq!(link.title.trim(), title.trim());
        phone.library.remove_blocker(&ids[3], &title, 12).unwrap();
        let without = phone.library.note_plan(&ids[3]).unwrap().unwrap();
        prop_assert_eq!(without.blocked_by.len(), before);
    }
}

fn now() -> kanso_core::dates::DateTime {
    kanso_core::dates::DateTime {
        date: kanso_core::dates::Date::new(2026, 10, 20).unwrap(),
        hour: 10,
        minute: 0,
        second: 0,
    }
}

// no-prop-test: task priority for fixed tasks.
#[test]
fn tasks_carry_their_priority_and_can_be_filtered_and_sorted() {
    let phone = lone_phone();
    note(
        &phone.library,
        "Plan",
        "- [ ] Low thing !low @2026-10-25\n- [ ] Plain @2026-10-24\n- [ ] Big thing !HIGH @2026-10-26\n- [ ] Mid !medium @2026-10-23\n",
    );
    let all = phone
        .library
        .tasks_at(TaskListQuery::default(), now())
        .unwrap();
    let items: Vec<_> = all.groups.iter().flat_map(|g| g.items.iter()).collect();
    let big = items
        .iter()
        .find(|i| i.text.starts_with("Big thing"))
        .unwrap();
    assert_eq!(big.priority, Some(TaskPriority::High));
    assert_eq!(big.text, "Big thing");
    let plain = items.iter().find(|i| i.text == "Plain").unwrap();
    assert_eq!(plain.priority, None);

    let high = phone
        .library
        .tasks_at(
            TaskListQuery {
                priority: Some(TaskPriority::High),
                ..TaskListQuery::default()
            },
            now(),
        )
        .unwrap();
    let texts: Vec<_> = high
        .groups
        .iter()
        .flat_map(|g| g.items.iter().map(|i| i.text.as_str()))
        .collect();
    assert_eq!(texts, ["Big thing"]);

    let sorted = phone
        .library
        .tasks_at(
            TaskListQuery {
                sort: TaskSort::Priority,
                ..TaskListQuery::default()
            },
            now(),
        )
        .unwrap();
    let upcoming = sorted
        .groups
        .iter()
        .find(|g| g.label == "Upcoming")
        .unwrap();
    let order: Vec<&str> = upcoming.items.iter().map(|i| i.text.as_str()).collect();
    assert_eq!(order, ["Big thing", "Mid", "Low thing", "Plain"]);
}

// no-prop-test: the priority and milestone marks of a fixed Schedule.
#[test]
fn the_schedule_marks_milestones_and_task_priority() {
    let (phone, _, _) = work();
    note(&phone.library, "Tasks", "- [ ] Ship !high @2999-01-02\n");
    let day = |y, m, d| DayDate {
        year: y,
        month: m,
        day: d,
    };
    let rows = phone
        .library
        .schedule(ScheduleRequest {
            from: day(2999, 1, 1),
            until: day(2999, 2, 1),
            books: None,
            date_keys: None,
            include_done: true,
        })
        .unwrap();
    let beta = rows.iter().find(|r| r.title == "Beta").unwrap();
    assert!(beta.milestone);
    assert_eq!(beta.kind, ScheduleRowKind::Note);
    let ship = rows.iter().find(|r| r.title == "Ship").unwrap();
    assert_eq!(ship.priority, Some(TaskPriority::High));
    assert!(!ship.milestone);
}

// no-prop-test: the `!` list for fixed lines.
#[test]
fn typing_a_bang_in_a_task_offers_the_priorities() {
    use kanso_mobile::{Library, LocalTime};
    let at = LocalTime {
        year: 2026,
        month: 10,
        day: 20,
        hour: 10,
        minute: 0,
        second: 0,
    };
    let offered = |before: &str| -> Option<Vec<String>> {
        Library::date_choices(before, at)
            .unwrap()
            .map(|c| c.choices.into_iter().map(|c| c.insert).collect())
    };
    assert_eq!(
        offered("- [ ] Ship !h").unwrap(),
        ["!high"],
        "!h offers !high"
    );
    assert_eq!(
        offered("- [ ] Ship !").unwrap(),
        ["!high", "!medium", "!low"]
    );
    assert_eq!(offered("- [ ] Ship !m").unwrap(), ["!medium"]);
    // A whole one, a word with a bang inside it and a plain line offer none.
    assert!(offered("- [ ] Ship !high").is_none());
    assert!(offered("- [ ] Ship wow!h").is_none());
    assert!(offered("Ship !h").is_none());
}

// no-prop-test: the line on a notebook's home for a fixed plan.
#[test]
fn a_notebooks_home_says_how_much_is_done() {
    let (phone, book, _) = work();
    let panel = phone
        .library
        .notebook_home()
        .open(&book)
        .unwrap()
        .expect("the homepage");
    assert!(
        panel
            .header
            .plan_line
            .starts_with("1 of 4 done · 1 blocked"),
        "{}",
        panel.header.plan_line
    );
    assert!(panel.header.plan_line.contains("next milestone Beta"));
    let plain = lone_phone();
    let id = {
        let store = Store::open(plain.path()).unwrap();
        book_in(&store)
    };
    let panel = plain.library.notebook_home().open(&id).unwrap().unwrap();
    assert_eq!(panel.header.plan_line, "");
}

fn book_in(store: &Store) -> String {
    book(store, "Plain")
}
