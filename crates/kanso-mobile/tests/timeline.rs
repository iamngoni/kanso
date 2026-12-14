//! A notebook's Timeline on the phone (#523): the rows, bars, arrows, header
//! and Unscheduled tray laid out in days and pixels; the empty states; and
//! what a drag, a drop, Clear dates and Mark done write and Undo takes back.

mod common;

use std::sync::Arc;

use common::*;
use kanso_core::dates::Date;
use kanso_core::schema::{PropertyDef, PropertyType};
use kanso_mobile::{
    CardMoved, KansoError, TimelineChart, TimelineEdit, TimelineEmpty, TimelineGroup,
    TimelineRequest, TimelineRow, TimelineRowKind, TimelineZoom,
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

fn day(year: i32, month: u32, day: u32) -> i64 {
    Date::new(year, month, day).unwrap().to_days()
}

fn set_up_plan_properties(store: &Store, book_id: &str) {
    store
        .set_notebook_properties(
            book_id,
            &[
                def("start", PropertyType::Date, &[]),
                def("due", PropertyType::Date, &[]),
                def("priority", PropertyType::Select, &["High", "Medium", "Low"]),
                def("blocked-by", PropertyType::List, &[]),
                def("parent", PropertyType::Text, &[]),
                def("milestone", PropertyType::Bool, &[]),
            ],
            Origin::Ui,
        )
        .unwrap();
}

struct Project {
    phone: Phone,
    book: String,
    launch: String,
    design: String,
    build: String,
    beta: String,
    notes: String,
}

/// "Launch plan" (Dec 1 to Dec 29), with the children "Design review" (Dec 1
/// to Dec 5, High), "Build the beta" (Dec 4 to Dec 18, waits for Design
/// review, so its arrow runs backwards), the milestone "Beta" (Dec 22), the
/// unscheduled "Write release notes" and a dropped note.
fn project() -> Project {
    let mut ids = Vec::new();
    let mut book_id = String::new();
    let phone = phone_with(&Arc::new(MemoryServer::new()), |store| {
        book_id = book(store, "Projects");
        set_up_plan_properties(store, &book_id);
        for (title, body, status) in [
            (
                "Launch plan",
                "---\nstart: 2026-12-01\ndue: 2026-12-29\n---\n",
                "none",
            ),
            (
                "Design review",
                "---\nstart: 2026-12-01\ndue: 2026-12-05\npriority: High\nparent: \"[[Launch plan]]\"\n---\n- [x] one\n- [ ] two\n",
                "none",
            ),
            (
                "Build the beta",
                "---\nstart: 2026-12-04\ndue: 2026-12-18\npriority: High\nparent: \"[[Launch plan]]\"\nblocked-by:\n  - \"[[Design review]]\"\n---\nbody",
                "none",
            ),
            (
                "Beta",
                "---\ndue: 2026-12-22\nmilestone: true\nparent: \"[[Launch plan]]\"\n---\n",
                "none",
            ),
            (
                "Write release notes",
                "---\npriority: Low\nparent: \"[[Launch plan]]\"\n---\n",
                "none",
            ),
            ("Old idea", "---\ndue: 2026-12-10\n---\n", "dropped"),
        ] {
            ids.push(raw_note(
                store,
                json!({"title": title, "body": body, "bookId": book_id, "status": status}),
            ));
        }
    });
    Project {
        phone,
        book: book_id,
        launch: ids[0].clone(),
        design: ids[1].clone(),
        build: ids[2].clone(),
        beta: ids[3].clone(),
        notes: ids[4].clone(),
    }
}

fn request(book: &str) -> TimelineRequest {
    TimelineRequest {
        book_id: book.into(),
        include_children: true,
        zoom: TimelineZoom::Week,
        group: TimelineGroup::None,
        collapsed: Vec::new(),
        today: day(2026, 12, 10),
        min_days: 10,
    }
}

fn row<'a>(chart: &'a TimelineChart, id: &str) -> &'a TimelineRow {
    chart.rows.iter().find(|row| row.key == id).unwrap()
}

fn titles(chart: &TimelineChart) -> Vec<&str> {
    chart.rows.iter().map(|row| row.title.as_str()).collect()
}

// no-prop-test: a fixed notebook read through every part of the layout.
#[test]
fn rows_are_in_order_with_bars_sized_by_the_zoom() {
    let p = project();
    let chart = p.phone.library.timeline(request(&p.book)).unwrap();
    // First day, then priority, then title; the dropped note and the note
    // with no days are not rows.
    assert_eq!(
        titles(&chart),
        ["Design review", "Launch plan", "Build the beta", "Beta"]
    );
    assert_eq!(chart.px_per_day, 40.);
    assert_eq!(chart.book_name, "Projects");
    assert_eq!(chart.today, day(2026, 12, 10));
    let design = row(&chart, &p.design);
    assert_eq!(design.kind, TimelineRowKind::Note);
    assert_eq!(design.first_day, Some(day(2026, 12, 1)));
    assert_eq!(design.last_day, Some(day(2026, 12, 5)));
    // Inclusive: five days at 40 px.
    assert_eq!(design.width, 200.);
    assert_eq!(design.x, (day(2026, 12, 1) - chart.first_day) as f32 * 40.);
    assert_eq!(design.priority_label.as_deref(), Some("High"));
    assert_eq!(design.priority_rank, Some(0));
    assert_eq!((design.progress_done, design.progress_total), (1, 2));
    // A single date is a one-day bar, and a milestone is flagged.
    let beta = row(&chart, &p.beta);
    assert!(beta.milestone);
    assert_eq!(beta.first_day, beta.last_day);
    assert_eq!(beta.width, 40.);
    // Rows are 32 px, stacked.
    assert_eq!(chart.height, 4. * 32.);
    assert!(
        chart
            .rows
            .windows(2)
            .all(|w| w[1].y == w[0].y + w[0].height)
    );
    // Header: months and days over the whole axis.
    assert!(!chart.month_ticks.is_empty());
    assert_eq!(chart.day_ticks.len() as i64, chart.days);
    assert_eq!(chart.width, chart.days as f32 * 40.);
    assert_eq!(Date::from_days(chart.first_day).weekday(), 0);

    let month = p
        .phone
        .library
        .timeline(TimelineRequest {
            zoom: TimelineZoom::Month,
            ..request(&p.book)
        })
        .unwrap();
    assert_eq!(month.px_per_day, 14.);
    assert_eq!(row(&month, &p.design).width, 5. * 14.);
    let quarter = p
        .phone
        .library
        .timeline(TimelineRequest {
            zoom: TimelineZoom::Quarter,
            ..request(&p.book)
        })
        .unwrap();
    assert_eq!(quarter.px_per_day, 5.);
    // One day is never narrower than six pixels.
    assert_eq!(row(&quarter, &p.beta).width, 6.);
}

// no-prop-test: a fixed notebook's arrows and tray.
#[test]
fn an_arrow_runs_red_when_the_blocked_note_starts_before_its_blocker_ends() {
    let p = project();
    let chart = p.phone.library.timeline(request(&p.book)).unwrap();
    let blocked = row(&chart, &p.build);
    assert!(blocked.blocked);
    assert_eq!(blocked.blocked_by, ["Design review"]);
    assert_eq!(chart.arrows.len(), 1);
    let arrow = &chart.arrows[0];
    assert_eq!(arrow.blocker_id, p.design);
    assert_eq!(arrow.blocked_id, p.build);
    // Dec 4 is before Dec 5, when Design review ends.
    assert!(arrow.conflict);
    assert_eq!(
        arrow.warning.as_deref(),
        Some("Starts before Design review ends (Dec 5)")
    );
    assert!(arrow.points.len() >= 4);
    // Move the blocker earlier: the arrow runs forward and is not red.
    p.phone
        .library
        .move_plan_dates(&p.design, TimelineEdit::Move { days: -5 })
        .unwrap();
    let chart = p.phone.library.timeline(request(&p.book)).unwrap();
    assert!(!chart.arrows[0].conflict);
    assert_eq!(chart.arrows[0].warning, None);
}

// no-prop-test: the tray of a fixed notebook.
#[test]
fn the_tray_holds_notes_with_no_dates() {
    let p = project();
    let chart = p.phone.library.timeline(request(&p.book)).unwrap();
    assert_eq!(chart.tray.len(), 1);
    assert_eq!(chart.tray[0].note_id, p.notes);
    assert_eq!(chart.tray[0].title, "Write release notes");
    assert_eq!(chart.tray[0].priority_label.as_deref(), Some("Low"));
    // Dropping it on a day gives it that day, and it is a bar.
    let target = day(2026, 12, 14);
    let moved = p
        .phone
        .library
        .move_plan_dates(&p.notes, TimelineEdit::Set { day: target })
        .unwrap();
    assert!(matches!(moved, CardMoved::Changed { undo: Some(_), .. }));
    let chart = p.phone.library.timeline(request(&p.book)).unwrap();
    assert!(chart.tray.is_empty());
    let bar = row(&chart, &p.notes);
    assert_eq!((bar.first_day, bar.last_day), (Some(target), Some(target)));
}

// no-prop-test: a fixed notebook grouped by parent.
#[test]
fn grouped_by_parent_the_children_sit_under_a_bracket() {
    let p = project();
    let chart = p
        .phone
        .library
        .timeline(TimelineRequest {
            group: TimelineGroup::Parent,
            ..request(&p.book)
        })
        .unwrap();
    assert_eq!(chart.group, TimelineGroup::Parent);
    assert!(
        chart
            .groups
            .iter()
            .any(|g| g.group == TimelineGroup::Parent)
    );
    let launch = row(&chart, &p.launch);
    assert!(launch.bracket && launch.foldable);
    assert_eq!(launch.depth, 0);
    assert_eq!(row(&chart, &p.design).depth, 1);
    assert_eq!(titles(&chart)[0], "Launch plan");
    // Folded: the children are gone and the parent says so.
    let folded = p
        .phone
        .library
        .timeline(TimelineRequest {
            group: TimelineGroup::Parent,
            collapsed: vec![p.launch.clone()],
            ..request(&p.book)
        })
        .unwrap();
    assert_eq!(folded.rows.len(), 1);
    assert!(folded.rows[0].collapsed);
}

// no-prop-test: a grouping the notebook doesn't offer falls back.
#[test]
fn a_grouping_the_notebook_does_not_offer_is_dropped() {
    let p = project();
    let chart = p
        .phone
        .library
        .timeline(TimelineRequest {
            group: TimelineGroup::Property {
                key: "stage".into(),
            },
            ..request(&p.book)
        })
        .unwrap();
    assert_eq!(chart.group, TimelineGroup::None);
    let labels: Vec<_> = chart.groups.iter().map(|g| g.label.as_str()).collect();
    assert_eq!(labels, ["None", "Parent"]);
}

// no-prop-test: a board property groups the rows, in the property's order.
#[test]
fn grouped_by_a_board_property_the_groups_follow_its_options() {
    let mut book_id = String::new();
    let phone = phone_with(&Arc::new(MemoryServer::new()), |store| {
        book_id = book(store, "Work");
        let mut defs = vec![
            def("stage", PropertyType::Select, &["Planned", "Doing", "Done"]),
            def("due", PropertyType::Date, &[]),
        ];
        defs.push(def("start", PropertyType::Date, &[]));
        store
            .set_notebook_properties(&book_id, &defs, Origin::Ui)
            .unwrap();
        store
            .set_notebook_board(
                &book_id,
                Some(&kanso_core::schema::BoardSpec {
                    by: "stage".into(),
                    lanes: Vec::new(),
                    show_unset: true,
                    order: Default::default(),
                }),
                Origin::Ui,
            )
            .unwrap();
        for (title, stage) in [("A", "Doing"), ("B", "Planned"), ("C", "")] {
            let stage_line = if stage.is_empty() {
                String::new()
            } else {
                format!("stage: {stage}\n")
            };
            raw_note(
                store,
                json!({"title": title, "bookId": book_id,
                    "body": format!("---\n{stage_line}due: 2026-12-10\n---\n")}),
            );
        }
    });
    let chart = phone
        .library
        .timeline(TimelineRequest {
            group: TimelineGroup::Property {
                key: "stage".into(),
            },
            ..request(&book_id)
        })
        .unwrap();
    assert_eq!(
        titles(&chart),
        ["Planned", "B", "Doing", "A", "No stage", "C"]
    );
    assert_eq!(chart.rows[0].kind, TimelineRowKind::Group);
    assert_eq!(chart.rows[0].group_count, 1);
    assert_eq!(
        chart.group.clone(),
        TimelineGroup::Property {
            key: "stage".into()
        }
    );
    // Folding a group hides its notes.
    let folded = phone
        .library
        .timeline(TimelineRequest {
            group: chart.group.clone(),
            collapsed: vec!["group:Doing".into()],
            ..request(&book_id)
        })
        .unwrap();
    assert_eq!(titles(&folded), ["Planned", "B", "Doing", "No stage", "C"]);
    assert!(folded.rows[2].collapsed);
}

// no-prop-test: the two empty states and the notebooks inside.
#[test]
fn the_empty_states_and_the_notebooks_inside() {
    let mut bare = String::new();
    let mut dateless = String::new();
    let mut outer = String::new();
    let phone = phone_with(&Arc::new(MemoryServer::new()), |store| {
        bare = book(store, "Bare");
        raw_note(store, json!({"title": "x", "bookId": bare}));
        dateless = book(store, "Dateless");
        store
            .set_notebook_properties(
                &dateless,
                &[def("due", PropertyType::Date, &[])],
                Origin::Ui,
            )
            .unwrap();
        raw_note(store, json!({"title": "y", "bookId": dateless}));
        outer = book(store, "Outer");
        let inner = store
            .put(
                kanso_core::DocType::Book,
                json!({"name": "Inner", "parentBookId": outer}),
                kanso_store::Put::Upsert,
                Origin::Ui,
            )
            .unwrap()
            .id;
        for id in [&outer, &inner] {
            store
                .set_notebook_properties(id, &[def("due", PropertyType::Date, &[])], Origin::Ui)
                .unwrap();
        }
        raw_note(
            store,
            json!({"title": "inside", "bookId": inner, "body": "---\ndue: 2026-12-10\n---\n"}),
        );
    });
    let chart = phone.library.timeline(request(&bare)).unwrap();
    assert_eq!(chart.empty, Some(TimelineEmpty::NoRole));
    assert!(!chart.has_dates);
    let chart = phone.library.timeline(request(&dateless)).unwrap();
    assert_eq!(chart.empty, Some(TimelineEmpty::NoDates));
    assert!(chart.has_dates);
    assert_eq!(chart.tray.len(), 1);
    // "Include notebooks inside" decides whether the inner note shows.
    let with = phone.library.timeline(request(&outer)).unwrap();
    assert_eq!(titles(&with), ["inside"]);
    let without = phone
        .library
        .timeline(TimelineRequest {
            include_children: false,
            ..request(&outer)
        })
        .unwrap();
    assert_eq!(without.empty, Some(TimelineEmpty::NoDates));
}

// no-prop-test: the writes of each kind of edit on a fixed note.
#[test]
fn edits_write_dates_and_undo_puts_them_back() {
    let p = project();
    let library = &p.phone.library;
    let dates = |library: &kanso_mobile::Library| {
        let chart = library.timeline(request(&p.book)).unwrap();
        let r = row(&chart, &p.design);
        (r.first_day.unwrap(), r.last_day.unwrap())
    };
    let (start, end) = dates(library);
    // Move: both ends, the length kept.
    let CardMoved::Changed {
        undo: Some(ticket),
        message,
    } = library
        .move_plan_dates(&p.design, TimelineEdit::Move { days: 3 })
        .unwrap()
    else {
        panic!("moved")
    };
    assert_eq!(message.as_deref(), Some("Moved “Design review”"));
    assert_eq!(dates(library), (start + 3, end + 3));
    assert_eq!(library.undo(ticket).unwrap(), 1);
    assert_eq!(dates(library), (start, end));
    // Resize: one end only; an end stops at the other one.
    library
        .move_plan_dates(&p.design, TimelineEdit::End { day: end + 4 })
        .unwrap();
    assert_eq!(dates(library), (start, end + 4));
    library
        .move_plan_dates(&p.design, TimelineEdit::End { day: start - 10 })
        .unwrap();
    assert_eq!(dates(library), (start, start));
    library
        .move_plan_dates(&p.design, TimelineEdit::Start { day: start - 3 })
        .unwrap();
    assert_eq!(dates(library), (start - 3, start));
    // A start past the end stops at the end's day.
    library
        .move_plan_dates(&p.design, TimelineEdit::Start { day: start + 9 })
        .unwrap();
    assert_eq!(dates(library), (start, start));
    // Nothing moves: nothing is kept for Undo.
    assert_eq!(
        library
            .move_plan_dates(&p.design, TimelineEdit::Move { days: 0 })
            .unwrap(),
        CardMoved::Unchanged
    );
    // Clear dates puts the note in the tray.
    let CardMoved::Changed { undo, .. } = library
        .move_plan_dates(&p.design, TimelineEdit::Clear)
        .unwrap()
    else {
        panic!("cleared")
    };
    let chart = library.timeline(request(&p.book)).unwrap();
    assert!(chart.tray.iter().any(|t| t.note_id == p.design));
    assert_eq!(library.undo(undo.unwrap()).unwrap(), 1);
    let chart = library.timeline(request(&p.book)).unwrap();
    assert!(chart.tray.iter().all(|t| t.note_id != p.design));
    // A note that isn't there.
    assert_eq!(
        library
            .move_plan_dates("note:nope", TimelineEdit::Clear)
            .unwrap(),
        CardMoved::Missing
    );
}

// no-prop-test: a notebook with no start or end refuses a drop.
#[test]
fn a_notebook_with_no_start_or_end_refuses_a_move() {
    let mut note_id = String::new();
    let phone = phone_with(&Arc::new(MemoryServer::new()), |store| {
        note_id = raw_note(store, json!({"title": "x"}));
    });
    let err = phone
        .library
        .move_plan_dates(&note_id, TimelineEdit::Set { day: 20000 })
        .unwrap_err();
    assert!(matches!(err, KansoError::Invalid { .. }), "{err:?}");
}

// no-prop-test: Mark done with and without a done rule, and its Undo.
#[test]
fn mark_done_sets_the_done_value_or_the_status_and_undo_takes_it_back() {
    let p = project();
    let library = &p.phone.library;
    // No done rule in this notebook: the status Completed.
    let CardMoved::Changed {
        undo: Some(ticket),
        message,
    } = library.mark_plan_done(&p.design).unwrap()
    else {
        panic!("done")
    };
    assert_eq!(message.as_deref(), Some("Marked “Design review” done"));
    let chart = library.timeline(request(&p.book)).unwrap();
    assert!(row(&chart, &p.design).done);
    // Its dependent no longer waits.
    assert!(!row(&chart, &p.build).blocked);
    assert_eq!(
        library.mark_plan_done(&p.design).unwrap(),
        CardMoved::Unchanged
    );
    assert_eq!(library.undo(ticket).unwrap(), 1);
    let chart = library.timeline(request(&p.book)).unwrap();
    assert!(!row(&chart, &p.design).done);
    assert!(row(&chart, &p.build).blocked);

    // A done rule: its first value is written to its property.
    let mut book_id = String::new();
    let mut note_id = String::new();
    let phone = phone_with(&Arc::new(MemoryServer::new()), |store| {
        book_id = book(store, "Work");
        store
            .set_notebook_properties(
                &book_id,
                &[
                    def("stage", PropertyType::Select, &["Doing", "Done"]),
                    def("due", PropertyType::Date, &[]),
                ],
                Origin::Ui,
            )
            .unwrap();
        store
            .set_plan(
                &book_id,
                Some(&kanso_core::plan::PlanSpec {
                    end: Some("due".into()),
                    done: Some(kanso_core::plan::DoneRule {
                        key: "stage".into(),
                        values: vec!["Done".into()],
                    }),
                    ..Default::default()
                }),
                Vec::new(),
                Origin::Ui,
            )
            .unwrap();
        note_id = raw_note(
            store,
            json!({"title": "T", "bookId": book_id,
                "body": "---\nstage: Doing\ndue: 2026-12-10\n---\n"}),
        );
    });
    let CardMoved::Changed {
        undo: Some(ticket), ..
    } = phone.library.mark_plan_done(&note_id).unwrap()
    else {
        panic!("done")
    };
    let chart = phone.library.timeline(request(&book_id)).unwrap();
    assert!(row(&chart, &note_id).done);
    assert_eq!(phone.library.undo(ticket).unwrap(), 1);
    let chart = phone.library.timeline(request(&book_id)).unwrap();
    assert!(!row(&chart, &note_id).done);
}

proptest! {
    #![proptest_config(config(24))]

    /// Invariant: whatever drag is made, the note's end is never before its
    /// start, Undo puts the dates exactly back, and a note whose dates did
    /// not change leaves nothing to undo.
    #[test]
    fn prop_a_drag_keeps_the_end_after_the_start_and_undo_restores(
        kind in 0usize..4,
        amount in -40i64..40,
    ) {
        let p = project();
        let library = &p.phone.library;
        let before = library.timeline(request(&p.book)).unwrap();
        let was = row(&before, &p.build);
        let (start, end) = (was.first_day.unwrap(), was.last_day.unwrap());
        let edit = match kind {
            0 => TimelineEdit::Move { days: amount },
            1 => TimelineEdit::Start { day: start + amount },
            2 => TimelineEdit::End { day: end + amount },
            _ => TimelineEdit::Set { day: start + amount },
        };
        let moved = library.move_plan_dates(&p.build, edit).unwrap();
        let after = library.timeline(request(&p.book)).unwrap();
        let now = row(&after, &p.build);
        prop_assert!(now.first_day.unwrap() <= now.last_day.unwrap());
        match moved {
            CardMoved::Changed { undo: Some(ticket), .. } => {
                prop_assert_eq!(library.undo(ticket).unwrap(), 1);
                let back = library.timeline(request(&p.book)).unwrap();
                let restored = row(&back, &p.build);
                prop_assert_eq!(
                    (restored.first_day, restored.last_day),
                    (Some(start), Some(end))
                );
            }
            CardMoved::Unchanged => {
                prop_assert_eq!((now.first_day, now.last_day), (Some(start), Some(end)));
            }
            other => prop_assert!(false, "{:?}", other),
        }
    }

    /// Invariant: rows are stacked with no gaps, every bar lies on the axis
    /// at its zoom, and the axis is as wide as asked at least, at any zoom
    /// and today.
    #[test]
    fn prop_bars_lie_on_the_axis_at_every_zoom(
        zoom in 0usize..3,
        today in 19_900i64..21_000,
        min_days in 1u32..200,
    ) {
        let p = project();
        let zoom = [TimelineZoom::Week, TimelineZoom::Month, TimelineZoom::Quarter][zoom];
        let chart = p
            .phone
            .library
            .timeline(TimelineRequest { zoom, today, min_days, ..request(&p.book) })
            .unwrap();
        prop_assert!(chart.days >= i64::from(min_days));
        prop_assert!(chart.rows.windows(2).all(|w| w[1].y == w[0].y + w[0].height));
        for row in chart.rows.iter().filter(|r| r.kind == TimelineRowKind::Note) {
            let (first, last) = (row.first_day.unwrap(), row.last_day.unwrap());
            prop_assert!(first >= chart.first_day);
            prop_assert!(last < chart.first_day + chart.days);
            prop_assert_eq!(row.x, (first - chart.first_day) as f32 * chart.px_per_day);
            prop_assert!(row.width >= (last - first + 1) as f32 * chart.px_per_day);
        }
    }
}
