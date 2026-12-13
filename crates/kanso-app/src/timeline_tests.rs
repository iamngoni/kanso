//! The Timeline in a headless window (#523, step 5): bars, the milestone,
//! the today line, arrows (one of them red), the Unscheduled tray, dragging
//! a bar's body and edges, the keys and Cmd-Z, dropping from the tray,
//! Mark done and the empty states.

use gpui_kit::{Entity, Modifiers, MouseButton, TestAppContext, point, px};
use kanso_core::DocType;
use kanso_core::dates::Date;
use kanso_core::model::NoteStatus;
use kanso_core::plan::{DoneRule, PlanSpec};
use kanso_core::schema::{PropertyDef, PropertyType};
use kanso_store::{Origin, Put};
use serde_json::json;

use crate::clock::Clock;
use crate::timeline_model::{GroupBy, Zoom};
use crate::timeline_view::{Empty, ShowTimeline, TimelineView};
use crate::ui_tests::{Fixture, settle, setup};

const UNDO: &str = if cfg!(target_os = "macos") {
    "cmd-z"
} else {
    "ctrl-z"
};

fn d(year: i32, month: u32, day: u32) -> Date {
    Date::new(year, month, day).unwrap()
}

fn def(key: &str, kind: PropertyType, options: &[&str]) -> PropertyDef {
    PropertyDef {
        key: key.into(),
        kind,
        options: options.iter().map(|o| (*o).to_owned()).collect(),
    }
}

fn body(f: &Fixture, id: &str) -> String {
    f.store.note(id).unwrap().unwrap().body
}

fn draw(_: &Fixture, vcx: &mut gpui_kit::VisualTestContext) {
    vcx.run_until_parked();
    vcx.update(|window, cx| {
        _ = window.draw(cx);
        window.refresh();
    });
    vcx.run_until_parked();
}

fn make(f: &Fixture, book: &str, id: &str, title: &str, front: &str) {
    f.store
        .put(
            DocType::Note,
            json!({
                "_id": id, "title": title, "bookId": book,
                "body": format!("---\n{front}---\n# {title}\n"),
            }),
            Put::Upsert,
            Origin::Ui,
        )
        .unwrap();
}

/// The fixture's notebook, made a Projects-style notebook with notes
/// around Thursday 12 November 2026: a launch with a design review, a build
/// that starts before the review ends (a red arrow), a ship that waits for
/// the build (a grey one), a milestone, two notes with no dates and a done
/// one.
fn seed(f: &Fixture, vcx: &mut gpui_kit::VisualTestContext) -> String {
    let now = d(2026, 11, 12).to_days() * 86_400_000 + 9 * 3_600_000;
    vcx.update(|_, cx| cx.set_global(Clock::fixed(now, 0)));
    vcx.update(|_, cx| {
        crate::workspace::bind_keys(cx);
        crate::timeline_view::bind_keys(cx);
    });
    let book = f.store.note(&f.notes[0]).unwrap().unwrap().book_id;
    f.store
        .set_notebook_properties(
            &book,
            &[
                def(
                    "stage",
                    PropertyType::Select,
                    &["Backlog", "Planned", "In progress", "Done"],
                ),
                def("priority", PropertyType::Select, &["High", "Medium", "Low"]),
                def("start", PropertyType::Date, &[]),
                def("due", PropertyType::Date, &[]),
                def("blocked-by", PropertyType::List, &[]),
                def("parent", PropertyType::Text, &[]),
                def("milestone", PropertyType::Bool, &[]),
            ],
            Origin::Ui,
        )
        .unwrap();
    f.store
        .set_plan(
            &book,
            Some(&PlanSpec {
                start: Some("start".into()),
                end: Some("due".into()),
                priority: Some("priority".into()),
                blocked_by: Some("blocked-by".into()),
                parent: Some("parent".into()),
                milestone: Some("milestone".into()),
                done: Some(DoneRule {
                    key: "stage".into(),
                    values: vec!["Done".into()],
                }),
            }),
            Vec::new(),
            Origin::Ui,
        )
        .unwrap();
    f.store
        .set_notebook_board(
            &book,
            Some(&kanso_core::schema::BoardSpec {
                by: "stage".into(),
                lanes: Vec::new(),
                show_unset: true,
                order: kanso_core::schema::BoardOrder::Manual,
            }),
            Origin::Ui,
        )
        .unwrap();
    for id in &f.notes {
        f.store.delete(id, Origin::Ui).unwrap();
    }
    make(
        f,
        &book,
        "note:launch",
        "Launch plan",
        "stage: Planned\npriority: High\nstart: 2026-11-09\ndue: 2026-11-30\n",
    );
    make(
        f,
        &book,
        "note:design",
        "Design review",
        "stage: In progress\npriority: High\nparent: \"[[Launch plan]]\"\nstart: 2026-11-10\ndue: 2026-11-13\n",
    );
    make(
        f,
        &book,
        "note:build",
        "Build the beta",
        "stage: Planned\npriority: Medium\nparent: \"[[Launch plan]]\"\nstart: 2026-11-12\ndue: 2026-11-20\nblocked-by: [\"[[Design review]]\"]\n",
    );
    make(
        f,
        &book,
        "note:ship",
        "Ship it",
        "stage: Backlog\nparent: \"[[Launch plan]]\"\nstart: 2026-11-23\ndue: 2026-11-25\nblocked-by: [\"[[Build the beta]]\"]\n",
    );
    make(
        f,
        &book,
        "note:beta",
        "Beta",
        "stage: Planned\nparent: \"[[Launch plan]]\"\nmilestone: true\ndue: 2026-11-27\n",
    );
    make(
        f,
        &book,
        "note:notes",
        "Release notes",
        "stage: Backlog\nparent: \"[[Launch plan]]\"\n",
    );
    make(f, &book, "note:retro", "Retro", "stage: Backlog\n");
    make(
        f,
        &book,
        "note:kickoff",
        "Kickoff",
        "stage: Done\nstart: 2026-11-02\ndue: 2026-11-06\n",
    );
    book
}

fn open(f: &Fixture, vcx: &mut gpui_kit::VisualTestContext, book: &str) -> Entity<TimelineView> {
    let library = vcx.read(|cx| f.workspace.read(cx).library.clone());
    library.update(vcx, |library, cx| {
        library.reload(cx);
        library.set_filter(crate::library::Filter::Book(book.to_owned()), cx)
    });
    settle(f, vcx);
    vcx.dispatch_action(ShowTimeline);
    settle(f, vcx);
    let view = vcx.read(|cx| f.workspace.read(cx).timeline.clone().unwrap());
    view.update(vcx, |view, cx| view.reload_now(cx));
    settle(f, vcx);
    view
}

/// `debug_bounds` names its target for the life of the program.
fn leak(name: String) -> &'static str {
    Box::leak(name.into_boxed_str())
}

fn bar(
    view: &Entity<TimelineView>,
    vcx: &mut gpui_kit::VisualTestContext,
    id: &str,
) -> gpui_kit::Bounds<gpui_kit::Pixels> {
    let ix = view
        .read_with(vcx, |view, _| view.item_ix(id))
        .expect("the note is in the plan");
    vcx.debug_bounds(leak(format!("timeline-bar-{ix}")))
        .unwrap_or_else(|| panic!("{id} has a bar on screen"))
}

fn drag(
    f: &Fixture,
    vcx: &mut gpui_kit::VisualTestContext,
    from: gpui_kit::Point<gpui_kit::Pixels>,
    to: gpui_kit::Point<gpui_kit::Pixels>,
) {
    vcx.simulate_mouse_down(from, MouseButton::Left, Modifiers::none());
    for step in 1..=10 {
        let t = step as f32 / 10.;
        let at = point(from.x + (to.x - from.x) * t, from.y + (to.y - from.y) * t);
        vcx.simulate_mouse_move(at, MouseButton::Left, Modifiers::none());
        draw(f, vcx);
    }
    vcx.simulate_mouse_up(to, MouseButton::Left, Modifiers::none());
    settle(f, vcx);
}

const DAY: f32 = 40.;

// no-prop-test: drives one window; `timeline_model` carries the properties.
#[gpui_kit::test]
fn the_timeline_opens_with_bars_a_milestone_the_today_line_arrows_and_the_tray(
    cx: &mut TestAppContext,
) {
    let f = setup(cx);
    let mut vcx = gpui_kit::VisualTestContext::from_window(f.window, cx);
    let book = seed(&f, &mut vcx);
    let view = open(&f, &mut vcx, &book);
    assert!(vcx.debug_bounds("timeline-overlay").is_some());
    assert!(vcx.debug_bounds("timeline-today-line").is_some());
    assert!(vcx.debug_bounds("timeline-today-mark").is_some());
    for id in [
        "note:launch",
        "note:design",
        "note:build",
        "note:ship",
        "note:beta",
    ] {
        bar(&view, &mut vcx, id);
    }
    // A bar runs from start to end, a day to a column.
    let build = bar(&view, &mut vcx, "note:build");
    assert_eq!(f32::from(build.size.width), 9. * DAY);
    // The milestone is a diamond on its due date, not a bar.
    view.read_with(&vcx, |view, _| {
        let ix = view.item_ix("note:beta").unwrap();
        assert!(view.items()[ix].milestone);
        assert_eq!(
            view.span_of("note:beta"),
            Some((d(2026, 11, 27).to_days(), d(2026, 11, 27).to_days()))
        );
        // Two arrows: Design to Build runs backwards (red), Build to Ship
        // runs on.
        assert_eq!(view.arrow_count(), 2);
        assert_eq!(
            view.red_arrows(),
            ["Starts before Design review ends (Nov 13)"]
        );
        assert_eq!(view.tray_ids(), ["note:notes", "note:retro"]);
        assert!(!view.tray_open, "the tray starts closed");
    });
    // The tray's header counts, and opens on a click.
    let toggle = vcx.debug_bounds("timeline-tray-toggle").expect("a tray");
    vcx.simulate_click(toggle.center(), Modifiers::none());
    settle(&f, &mut vcx);
    assert!(view.read_with(&vcx, |view, _| view.tray_open));
    assert!(vcx.debug_bounds("timeline-tray-0").is_some());
    assert!(vcx.debug_bounds("timeline-tray-1").is_some());
}

// no-prop-test: drives one window with the pointer.
#[gpui_kit::test]
fn dragging_a_bar_moves_start_and_end_together_and_cmd_z_puts_them_back(cx: &mut TestAppContext) {
    let f = setup(cx);
    let mut vcx = gpui_kit::VisualTestContext::from_window(f.window, cx);
    let book = seed(&f, &mut vcx);
    let view = open(&f, &mut vcx, &book);
    let before = body(&f, "note:build");
    let at = bar(&view, &mut vcx, "note:build").center();
    drag(&f, &mut vcx, at, point(at.x + px(3. * DAY), at.y));
    let after = body(&f, "note:build");
    assert!(after.contains("start: 2026-11-15\n"), "{after}");
    assert!(after.contains("due: 2026-11-23\n"), "{after}");
    // The bar is where it was dropped, and the footer offers Undo.
    assert_eq!(
        view.read_with(&vcx, |view, _| view.span_of("note:build")),
        Some((d(2026, 11, 15).to_days(), d(2026, 11, 23).to_days()))
    );
    assert!(vcx.debug_bounds("timeline-undo").is_some());
    // One Cmd-Z puts both back exactly.
    vcx.simulate_keystrokes(UNDO);
    settle(&f, &mut vcx);
    assert_eq!(body(&f, "note:build"), before);
    assert_eq!(
        view.read_with(&vcx, |view, _| view.span_of("note:build")),
        Some((d(2026, 11, 12).to_days(), d(2026, 11, 20).to_days()))
    );
}

// no-prop-test: drives one window with the pointer.
#[gpui_kit::test]
fn dragging_an_edge_changes_only_that_date_and_stops_at_the_other(cx: &mut TestAppContext) {
    let f = setup(cx);
    let mut vcx = gpui_kit::VisualTestContext::from_window(f.window, cx);
    let book = seed(&f, &mut vcx);
    let view = open(&f, &mut vcx, &book);
    // The right edge of Build, one day later: only its end moves.
    let b = bar(&view, &mut vcx, "note:build");
    let edge = point(b.origin.x + b.size.width - px(2.), b.center().y);
    drag(&f, &mut vcx, edge, point(edge.x + px(DAY), edge.y));
    let after = body(&f, "note:build");
    assert!(after.contains("start: 2026-11-12\n"), "{after}");
    assert!(after.contains("due: 2026-11-21\n"), "{after}");
    // The left edge of Design, dragged far past its end, stops on the end's
    // day.
    let d_bar = bar(&view, &mut vcx, "note:design");
    let edge = point(d_bar.origin.x + px(2.), d_bar.center().y);
    drag(&f, &mut vcx, edge, point(edge.x + px(8. * DAY), edge.y));
    let after = body(&f, "note:design");
    assert!(after.contains("start: 2026-11-13\n"), "{after}");
    assert!(after.contains("due: 2026-11-13\n"), "{after}");
}

// no-prop-test: drives one window with the keyboard.
#[gpui_kit::test]
fn the_keys_move_the_selected_bar_or_one_end_and_each_cmd_z_takes_back_one_step(
    cx: &mut TestAppContext,
) {
    let f = setup(cx);
    let mut vcx = gpui_kit::VisualTestContext::from_window(f.window, cx);
    let book = seed(&f, &mut vcx);
    let view = open(&f, &mut vcx, &book);
    view.update(&mut vcx, |view, cx| {
        view.select(Some("note:ship".into()), cx)
    });
    let original = body(&f, "note:ship");
    vcx.simulate_keystrokes("right");
    settle(&f, &mut vcx);
    let moved = body(&f, "note:ship");
    assert!(moved.contains("start: 2026-11-24\n") && moved.contains("due: 2026-11-26\n"));
    vcx.simulate_keystrokes("shift-right");
    settle(&f, &mut vcx);
    let longer = body(&f, "note:ship");
    assert!(longer.contains("start: 2026-11-24\n") && longer.contains("due: 2026-11-27\n"));
    vcx.simulate_keystrokes("alt-left");
    settle(&f, &mut vcx);
    let earlier = body(&f, "note:ship");
    assert!(earlier.contains("start: 2026-11-23\n") && earlier.contains("due: 2026-11-27\n"));
    // The end can't go before the start: ⇧← four times stops at a day.
    for _ in 0..8 {
        vcx.simulate_keystrokes("shift-left");
    }
    settle(&f, &mut vcx);
    let stopped = body(&f, "note:ship");
    assert!(stopped.contains("start: 2026-11-23\n") && stopped.contains("due: 2026-11-23\n"));
    // Cmd-Z takes back the last change, one step at a time.
    vcx.simulate_keystrokes(UNDO);
    settle(&f, &mut vcx);
    assert!(body(&f, "note:ship").contains("due: 2026-11-24\n"));
    // J and K move between the bars; 1, 2 and 3 zoom; G groups.
    vcx.simulate_keystrokes("j");
    assert_ne!(
        view.read_with(&vcx, |view, _| view.selected.clone()),
        Some("note:ship".to_owned())
    );
    vcx.simulate_keystrokes("2");
    assert_eq!(view.read_with(&vcx, |view, _| view.zoom), Zoom::Month);
    vcx.simulate_keystrokes("3");
    assert_eq!(view.read_with(&vcx, |view, _| view.zoom), Zoom::Quarter);
    vcx.simulate_keystrokes("1");
    assert_eq!(view.read_with(&vcx, |view, _| view.zoom), Zoom::Week);
    vcx.simulate_keystrokes("g");
    settle(&f, &mut vcx);
    assert_eq!(
        view.read_with(&vcx, |view, _| view.group.clone()),
        GroupBy::Parent
    );
    vcx.simulate_keystrokes("g");
    settle(&f, &mut vcx);
    assert_eq!(
        view.read_with(&vcx, |view, _| view.group.clone()),
        GroupBy::Property("stage".into())
    );
    vcx.simulate_keystrokes("g");
    settle(&f, &mut vcx);
    assert_eq!(
        view.read_with(&vcx, |view, _| view.group.clone()),
        GroupBy::None
    );
    let _ = original;
    // Escape closes it.
    vcx.simulate_keystrokes("escape");
    settle(&f, &mut vcx);
    assert!(vcx.debug_bounds("timeline-overlay").is_none());
}

// no-prop-test: drives one window with the pointer.
#[gpui_kit::test]
fn dropping_a_note_from_the_tray_on_a_day_gives_it_that_day(cx: &mut TestAppContext) {
    let f = setup(cx);
    let mut vcx = gpui_kit::VisualTestContext::from_window(f.window, cx);
    let book = seed(&f, &mut vcx);
    let view = open(&f, &mut vcx, &book);
    view.update(&mut vcx, |view, cx| view.toggle_tray(cx));
    settle(&f, &mut vcx);
    let chip = vcx
        .debug_bounds("timeline-tray-0")
        .expect("the tray lists Release notes first")
        .center();
    let chart = vcx.debug_bounds("timeline-chart").expect("the chart");
    let target = point(chart.origin.x + px(5. * DAY + 3.), chart.origin.y + px(60.));
    let day = view
        .read_with(&vcx, |view, _| view.day_under(target))
        .expect("a day under the pointer");
    drag(&f, &mut vcx, chip, target);
    let after = body(&f, "note:notes");
    let iso = Date::from_days(day).iso();
    assert!(after.contains(&format!("start: {iso}\n")), "{after}");
    assert!(after.contains(&format!("due: {iso}\n")), "{after}");
    assert_eq!(
        view.read_with(&vcx, |view, _| view.span_of("note:notes")),
        Some((day, day))
    );
    assert_eq!(
        view.read_with(&vcx, |view, _| view.tray_ids()),
        ["note:retro"]
    );
    // Undo sends it back to the tray, its front matter as it was.
    vcx.simulate_keystrokes(UNDO);
    settle(&f, &mut vcx);
    assert!(!body(&f, "note:notes").contains("start:"));
    assert_eq!(
        view.read_with(&vcx, |view, _| view.tray_ids()),
        ["note:notes", "note:retro"]
    );
}

// no-prop-test: drives one window.
#[gpui_kit::test]
fn mark_done_sets_the_done_value_or_completes_the_note_and_undo_puts_it_back(
    cx: &mut TestAppContext,
) {
    let f = setup(cx);
    let mut vcx = gpui_kit::VisualTestContext::from_window(f.window, cx);
    let book = seed(&f, &mut vcx);
    let view = open(&f, &mut vcx, &book);
    let before = body(&f, "note:ship");
    view.update(&mut vcx, |view, cx| view.mark_done("note:ship", cx));
    settle(&f, &mut vcx);
    assert!(body(&f, "note:ship").contains("stage: Done\n"));
    assert!(view.read_with(&vcx, |view, _| {
        let ix = view.item_ix("note:ship").unwrap();
        view.items()[ix].done
    }));
    vcx.simulate_keystrokes(UNDO);
    settle(&f, &mut vcx);
    assert_eq!(body(&f, "note:ship"), before);

    // A notebook with no done rule completes the note's status instead.
    f.store
        .put(
            DocType::Book,
            json!({"_id": "book:plain", "name": "Plain"}),
            Put::Upsert,
            Origin::Ui,
        )
        .unwrap();
    f.store
        .set_notebook_properties(
            "book:plain",
            &[def("due", PropertyType::Date, &[])],
            Origin::Ui,
        )
        .unwrap();
    make(
        &f,
        "book:plain",
        "note:plain",
        "Plain note",
        "due: 2026-11-14\n",
    );
    view.update(&mut vcx, |view, cx| {
        view.show(Some("book:plain".into()), cx);
        view.reload_now(cx)
    });
    settle(&f, &mut vcx);
    view.update(&mut vcx, |view, cx| view.mark_done("note:plain", cx));
    settle(&f, &mut vcx);
    assert_eq!(
        f.store.note("note:plain").unwrap().unwrap().status,
        NoteStatus::Completed
    );
    vcx.simulate_keystrokes(UNDO);
    settle(&f, &mut vcx);
    assert_ne!(
        f.store.note("note:plain").unwrap().unwrap().status,
        NoteStatus::Completed
    );
}

// no-prop-test: drives one window.
#[gpui_kit::test]
fn clear_dates_sends_a_note_to_the_tray_and_the_notice_shows_when_truncated(
    cx: &mut TestAppContext,
) {
    let f = setup(cx);
    let mut vcx = gpui_kit::VisualTestContext::from_window(f.window, cx);
    let book = seed(&f, &mut vcx);
    let view = open(&f, &mut vcx, &book);
    view.update(&mut vcx, |view, cx| view.clear_dates("note:ship", cx));
    settle(&f, &mut vcx);
    let after = body(&f, "note:ship");
    assert!(!after.contains("2026-11-23"), "{after}");
    assert!(view.read_with(&vcx, |view, _| {
        view.tray_ids().contains(&"note:ship".to_owned())
    }));
    assert!(vcx.debug_bounds("timeline-truncated").is_none());
    view.update(&mut vcx, |view, cx| {
        view.mark_truncated();
        cx.notify()
    });
    settle(&f, &mut vcx);
    assert!(vcx.debug_bounds("timeline-truncated").is_some());
}

// no-prop-test: drives one window.
#[gpui_kit::test]
fn a_notebook_with_no_start_or_end_says_so_and_offers_plan_settings(cx: &mut TestAppContext) {
    let f = setup(cx);
    let mut vcx = gpui_kit::VisualTestContext::from_window(f.window, cx);
    let book = seed(&f, &mut vcx);
    f.store
        .set_notebook_properties(
            &book,
            &[def("stage", PropertyType::Select, &["A"])],
            Origin::Ui,
        )
        .unwrap();
    f.store
        .set_plan(&book, None, Vec::new(), Origin::Ui)
        .unwrap();
    let view = open(&f, &mut vcx, &book);
    assert_eq!(
        view.read_with(&vcx, |view, _| view.empty()),
        Some(Empty::NoRole)
    );
    assert!(vcx.debug_bounds("timeline-empty").is_some());
    let button = vcx
        .debug_bounds("timeline-empty-settings")
        .expect("the Plan settings… button");
    vcx.simulate_click(button.center(), Modifiers::none());
    settle(&f, &mut vcx);
    assert!(
        vcx.read(|cx| f.workspace.read(cx).plan_settings.is_some()),
        "the sheet opened"
    );
}

// no-prop-test: drives one window.
#[gpui_kit::test]
fn a_notebook_whose_notes_have_no_dates_says_so_and_keeps_the_tray(cx: &mut TestAppContext) {
    let f = setup(cx);
    let mut vcx = gpui_kit::VisualTestContext::from_window(f.window, cx);
    let book = seed(&f, &mut vcx);
    for id in [
        "note:launch",
        "note:design",
        "note:build",
        "note:ship",
        "note:beta",
        "note:kickoff",
    ] {
        f.store.delete(id, Origin::Ui).unwrap();
    }
    let view = open(&f, &mut vcx, &book);
    assert_eq!(
        view.read_with(&vcx, |view, _| view.empty()),
        Some(Empty::NoDates)
    );
    assert!(vcx.debug_bounds("timeline-empty").is_some());
    assert!(vcx.debug_bounds("timeline-empty-settings").is_none());
    assert!(vcx.debug_bounds("timeline-tray-toggle").is_some());
}

// no-prop-test: drives one window.
#[gpui_kit::test]
fn grouped_by_parent_children_sit_under_a_fold_that_hides_them(cx: &mut TestAppContext) {
    let f = setup(cx);
    let mut vcx = gpui_kit::VisualTestContext::from_window(f.window, cx);
    let book = seed(&f, &mut vcx);
    let view = open(&f, &mut vcx, &book);
    view.update(&mut vcx, |view, cx| view.set_group(GroupBy::Parent, cx));
    settle(&f, &mut vcx);
    let launch = view
        .read_with(&vcx, |view, _| view.item_ix("note:launch"))
        .unwrap();
    assert!(
        vcx.debug_bounds(leak(format!("timeline-fold-{launch}")))
            .is_some()
    );
    let rows =
        |vcx: &mut gpui_kit::VisualTestContext| view.read_with(vcx, |view, _| view.row_count());
    let open_rows = rows(&mut vcx);
    view.update(&mut vcx, |view, cx| view.toggle_fold("note:launch", cx));
    settle(&f, &mut vcx);
    assert!(rows(&mut vcx) < open_rows);
}

// no-prop-test: drives one window.
#[gpui_kit::test]
fn the_toolbar_toggle_leaves_out_the_notebooks_inside(cx: &mut TestAppContext) {
    let f = setup(cx);
    let mut vcx = gpui_kit::VisualTestContext::from_window(f.window, cx);
    let book = seed(&f, &mut vcx);
    f.store
        .put(
            DocType::Book,
            json!({"_id": "book:inside", "name": "Inside", "parentBookId": book}),
            Put::Upsert,
            Origin::Ui,
        )
        .unwrap();
    make(
        &f,
        "book:inside",
        "note:inner",
        "Inner",
        "due: 2026-11-18\n",
    );
    let view = open(&f, &mut vcx, &book);
    assert!(view.read_with(&vcx, |view, _| view.item_ix("note:inner").is_some()));
    assert!(view.read_with(&vcx, |view, _| view.include_children));
    view.update(&mut vcx, |view, cx| {
        view.set_children(false, cx);
        view.reload_now(cx)
    });
    settle(&f, &mut vcx);
    assert!(view.read_with(&vcx, |view, _| view.item_ix("note:inner").is_none()));
}
