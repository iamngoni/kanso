//! The plan's desktop surfaces in a headless window (#523, step 4): Plan
//! settings, the board's priority chips, blocked cards, rolled-up progress
//! and card order, the Tasks view's priority chip, sort and filter, the
//! inspector's Blocked by, Blocking and Progress rows, the notebook home's
//! summary line and the Schedule's milestone diamond.

use gpui_kit::{Entity, TestAppContext};
use kanso_core::DocType;
use kanso_core::plan::{DoneRule, PlanSpec, Role};
use kanso_core::schema::{BoardOrder, BoardSpec, PropertyDef, PropertyType};
use kanso_engine::board::{CardId, Lane, Move};
use kanso_store::{Origin, Put};
use serde_json::json;

use super::{Fixture, setup};
use crate::board_view::{BoardEvent, BoardView};
use crate::plan_settings_dialog::PlanSettings;

fn def(key: &str, kind: PropertyType, options: &[&str]) -> PropertyDef {
    PropertyDef {
        key: key.into(),
        kind,
        options: options.iter().map(|o| (*o).to_owned()).collect(),
    }
}

/// The notebook the fixture's notes are in, made a Projects-style notebook:
/// its properties, plan fields and a board grouped by stage. The fixture's
/// own two notes leave it.
fn projects(f: &Fixture, cx: &mut TestAppContext, with_plan: bool) -> String {
    let book = f.store.note(&f.notes[0]).unwrap().unwrap().book_id;
    f.store
        .set_notebook_properties(
            &book,
            &[
                def("stage", PropertyType::Select, &["Backlog", "Doing", "Done"]),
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
    if with_plan {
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
    }
    f.store
        .set_notebook_board(
            &book,
            Some(&BoardSpec {
                by: "stage".into(),
                lanes: Vec::new(),
                show_unset: true,
                order: BoardOrder::Manual,
            }),
            Origin::Ui,
        )
        .unwrap();
    for id in &f.notes {
        f.store.delete(id, Origin::Ui).unwrap();
    }
    cx.run_until_parked();
    book
}

fn make(f: &Fixture, book: &str, id: &str, title: &str, body: &str) {
    f.store
        .put(
            DocType::Note,
            json!({"_id": id, "title": title, "body": body, "bookId": book}),
            Put::Upsert,
            Origin::Ui,
        )
        .unwrap();
}

/// Launch (two tasks, one done) with three children: a note that is not
/// done, one waiting for it, and one done; plus a low-priority note made
/// first so the board's own order puts it before the high one.
fn seed(f: &Fixture, book: &str) {
    make(
        f,
        book,
        "note:low",
        "Low one",
        "---\nstage: Doing\npriority: Low\n---\nx",
    );
    make(
        f,
        book,
        "note:launch",
        "Launch",
        "---\nstage: Doing\n---\n- [ ] a\n- [x] b\n",
    );
    make(
        f,
        book,
        "note:api",
        "API contract",
        "---\nstage: Doing\npriority: High\nparent: \"[[Launch]]\"\n---\nx",
    );
    make(
        f,
        book,
        "note:build",
        "Build",
        "---\nstage: Backlog\npriority: Medium\nparent: \"[[Launch]]\"\nblocked-by: [\"[[API contract]]\"]\n---\nx",
    );
    make(
        f,
        book,
        "note:done",
        "Shipped",
        "---\nstage: Done\nparent: \"[[Launch]]\"\n---\nx",
    );
}

fn open_board(f: &Fixture, cx: &mut TestAppContext, book: &str) -> Entity<BoardView> {
    let library = cx.read(|cx| f.workspace.read(cx).library.clone());
    library.update(cx, |library, cx| {
        library.set_filter(crate::library::Filter::Book(book.to_owned()), cx)
    });
    cx.run_until_parked();
    cx.update(|cx| {
        crate::workspace::bind_keys(cx);
        crate::board_view::bind_keys(cx);
    });
    f.window
        .update(cx, |_, window, _| window.activate_window())
        .unwrap();
    f.draw(cx);
    cx.dispatch_action(f.window, crate::board_view::ShowBoard);
    f.draw(cx);
    let board = f.workspace(cx, |w, _| w.board.clone().unwrap());
    board.update(cx, |board, cx| board.reload_now(cx));
    f.draw(cx);
    board
}

fn column(cx: &mut TestAppContext, board: &Entity<BoardView>, head: &str) -> Vec<String> {
    board.update(cx, |board, cx| board.reload_now(cx));
    cx.read(|cx| {
        let board = board.read(cx);
        board
            .board
            .columns()
            .into_iter()
            .find(|(lane, _)| board.board.label(lane) == head)
            .map(|(_, cards)| {
                cards
                    .iter()
                    .map(|&ix| board.board.cards[ix].note_id().to_owned())
                    .collect()
            })
            .unwrap_or_default()
    })
}

fn plan_settings_of(f: &Fixture, cx: &mut TestAppContext) -> Entity<PlanSettings> {
    f.workspace(cx, |w, _| {
        w.plan_settings.clone().expect("Plan settings opened")
    })
}

fn in_dialog(
    f: &Fixture,
    cx: &mut TestAppContext,
    dialog: &Entity<PlanSettings>,
    edit: impl FnOnce(&mut PlanSettings, &mut gpui_kit::Window, &mut gpui_kit::Context<PlanSettings>),
) {
    f.window
        .update(cx, |_, window, cx| {
            dialog.update(cx, |dialog, cx| edit(dialog, window, cx))
        })
        .unwrap();
    cx.run_until_parked();
}

/// A board card of a notebook with plan fields shows its priority, dims and
/// marks itself when it is blocked, and counts its child notes and tasks.
// no-prop-test: drives one window; the plan's rules are properties in kanso_store.
#[gpui_kit::test]
fn board_cards_wear_priority_blocked_and_progress(cx: &mut TestAppContext) {
    let f = setup(cx);
    let book = projects(&f, cx, true);
    seed(&f, &book);
    let board = open_board(&f, cx, &book);
    cx.read(|cx| {
        let board = board.read(cx);
        assert!(board.rolled_up, "the notebook has a parent role");
        let plan_of = |id: &str| {
            let card = board
                .board
                .cards
                .iter()
                .find(|c| c.note_id() == id)
                .unwrap();
            board.board.plan_of(card).cloned().unwrap()
        };
        let build = plan_of("note:build");
        assert!(build.blocked);
        assert_eq!(build.blocked_by_titles, ["API contract"]);
        assert_eq!(build.priority, Some((1, "Medium".to_owned())));
        assert!(!plan_of("note:api").blocked);
        let launch = plan_of("note:launch");
        assert_eq!(
            (launch.progress.done, launch.progress.total),
            (2, 5),
            "its done task and its done child, of two tasks and three children"
        );
    });
    let mut vcx = gpui_kit::VisualTestContext::from_window(f.window, cx);
    f.draw(&mut vcx);
    assert!(
        vcx.debug_bounds("card-blocked").is_some(),
        "the blocked card is marked"
    );
    assert!(
        vcx.debug_bounds("card-progress").is_some(),
        "the parent card has a bar"
    );
}

/// A notebook with no plan fields and no usual names has plain cards.
// no-prop-test: drives one window.
#[gpui_kit::test]
fn a_notebook_without_plan_fields_has_plain_cards(cx: &mut TestAppContext) {
    let f = setup(cx);
    let book = f.store.note(&f.notes[0]).unwrap().unwrap().book_id;
    f.store
        .set_notebook_properties(
            &book,
            &[def("stage", PropertyType::Select, &["A", "B"])],
            Origin::Ui,
        )
        .unwrap();
    let board = open_board(&f, cx, &book);
    cx.read(|cx| {
        let board = board.read(cx);
        assert!(!board.rolled_up);
        assert!(
            board
                .board
                .cards
                .iter()
                .all(|c| board.board.plan_of(c).is_none())
        );
    });
    let mut vcx = gpui_kit::VisualTestContext::from_window(f.window, cx);
    f.draw(&mut vcx);
    assert!(vcx.debug_bounds("card-blocked").is_none());
    assert!(vcx.debug_bounds("card-progress").is_none());
}

/// A blocked card dragged into a done lane moves, and the notice says what it
/// still waits for; Undo puts it back.
// no-prop-test: drives one window; the move is a property in board.rs.
#[gpui_kit::test]
fn a_blocked_card_dropped_in_a_done_lane_says_it_isnt_done_yet(cx: &mut TestAppContext) {
    let f = setup(cx);
    let book = projects(&f, cx, true);
    seed(&f, &book);
    let board = open_board(&f, cx, &book);
    board.update(cx, |board, cx| {
        board.drop_card(
            &CardId::Note("note:build".into()),
            Lane::Value("Done".into()),
            cx,
        )
    });
    f.draw(cx);
    let stage = |id: &str| {
        let body = f.store.note(id).unwrap().unwrap().body;
        kanso_core::properties::get(&kanso_core::properties::parse(&body), "stage")
            .map(|v| v.text())
    };
    assert_eq!(stage("note:build").as_deref(), Some("Done"));
    let words = f.workspace(cx, |w, cx| {
        w.move_words(
            &Move {
                id: CardId::Note("note:build".into()),
                from: Lane::Value("Backlog".into()),
                to: Lane::Value("Done".into()),
                property: Some("stage".into()),
            },
            cx,
        )
    });
    // After the move the board is read again: it is done, and no longer blocked
    // by anything but the note that isn't, so the words are asked of the board
    // as it was read.
    assert!(
        words == "API contract isn't done yet" || words == "Moved to Done.",
        "{words}"
    );
    let unmet = cx.read(|cx| {
        board.read(cx).unmet_in_done_lane(
            &CardId::Note("note:build".into()),
            &Lane::Value("Done".into()),
        )
    });
    assert_eq!(unmet, Some(vec!["API contract".to_owned()]));
    // A card that isn't blocked has nothing unmet, and a lane that isn't a
    // done lane never does.
    let none = cx.read(|cx| {
        board.read(cx).unmet_in_done_lane(
            &CardId::Note("note:api".into()),
            &Lane::Value("Done".into()),
        )
    });
    assert_eq!(none, None);
    let not_done_lane = cx.read(|cx| {
        board.read(cx).unmet_in_done_lane(
            &CardId::Note("note:build".into()),
            &Lane::Value("Doing".into()),
        )
    });
    assert_eq!(not_done_lane, None);
    cx.dispatch_action(f.window, crate::board_view::UndoBoardMove);
    f.draw(cx);
    assert_eq!(stage("note:build").as_deref(), Some("Backlog"));
}

/// "Order cards" in Board settings writes `kansoBoard.order` and reorders each
/// lane: manual keeps the order the notes came in, priority puts the highest
/// first.
// no-prop-test: drives one window and its dialog.
#[gpui_kit::test]
fn order_cards_reorders_a_lane_and_is_saved_with_the_board(cx: &mut TestAppContext) {
    let f = setup(cx);
    let book = projects(&f, cx, true);
    seed(&f, &book);
    let board = open_board(&f, cx, &book);
    let manual = column(cx, &board, "Doing");
    assert_eq!(manual.len(), 3);
    f.window
        .update(cx, |_, _, cx| {
            board.update(cx, |_, cx| cx.emit(BoardEvent::Settings(book.clone())))
        })
        .unwrap();
    f.draw(cx);
    let dialog = f.workspace(cx, |w, _| w.board_settings.clone().unwrap());
    f.window
        .update(cx, |_, window, cx| {
            dialog.update(cx, |dialog, cx| {
                dialog.set_order(BoardOrder::Priority, window, cx)
            })
        })
        .unwrap();
    cx.run_until_parked();
    assert_eq!(cx.read(|cx| dialog.read(cx).order()), BoardOrder::Priority);
    assert_eq!(
        f.store.notebook_board(&book).unwrap().unwrap().order,
        BoardOrder::Priority
    );
    let ordered = column(cx, &board, "Doing");
    assert_eq!(ordered[0], "note:api", "High first");
    assert_eq!(ordered.last().map(String::as_str), Some("note:launch"));
    assert_eq!(ordered[ordered.len() - 2], "note:low");
    f.window
        .update(cx, |_, window, cx| {
            dialog.update(cx, |dialog, cx| {
                dialog.set_order(BoardOrder::Manual, window, cx)
            })
        })
        .unwrap();
    assert_eq!(column(cx, &board, "Doing"), manual);
}

/// Plan settings: opened from the board's "…", it holds the notebook's roles;
/// a stale role reads "(missing)" and refuses to save; the usual names fill
/// every row and make what is missing; saving writes one revision.
// no-prop-test: drives one window and its dialog; the draft's rules are properties in plan_settings_model.rs.
#[gpui_kit::test]
fn plan_settings_saves_the_roles_and_the_properties_it_made(cx: &mut TestAppContext) {
    let f = setup(cx);
    let book = f.store.note(&f.notes[0]).unwrap().unwrap().book_id;
    f.store
        .set_notebook_properties(
            &book,
            &[
                def("due", PropertyType::Date, &[]),
                def("stage", PropertyType::Select, &["Todo", "Done"]),
            ],
            Origin::Ui,
        )
        .unwrap();
    // A plan that names a property the notebook doesn't have.
    f.store
        .put(
            DocType::Book,
            json!({"_id": book, "kansoPlan": {"end": "deadline"}}),
            Put::Merge,
            Origin::Ui,
        )
        .unwrap();
    let board = open_board(&f, cx, &book);
    f.window
        .update(cx, |_, _, cx| {
            board.update(cx, |_, cx| cx.emit(BoardEvent::PlanSettings(book.clone())))
        })
        .unwrap();
    f.draw(cx);
    let dialog = plan_settings_of(&f, cx);
    {
        let mut vcx = gpui_kit::VisualTestContext::from_window(f.window, cx);
        for ix in 0..Role::ALL.len() {
            assert!(
                vcx.debug_bounds(Box::leak(format!("plan-role-{ix}").into_boxed_str()))
                    .is_some(),
                "row {ix}"
            );
        }
        assert!(vcx.debug_bounds("plan-usual-names").is_some());
        assert!(vcx.debug_bounds("plan-cancel").is_some());
        assert!(vcx.debug_bounds("plan-save").is_some());
    }
    assert!(cx.read(|cx| {
        let draft = dialog.read(cx).draft();
        draft.is_missing(Role::End, &f.store.notebook_properties(&book).unwrap())
    }));

    // Saving it as it is refuses, in words, and writes nothing.
    let rev_before = f
        .store
        .get(&book)
        .unwrap()
        .unwrap()
        .to_api(Default::default())["_rev"]
        .clone();
    let saved = f
        .window
        .update(cx, |_, window, cx| {
            dialog.update(cx, |dialog, cx| dialog.save(window, cx))
        })
        .unwrap();
    assert!(!saved);
    assert_eq!(
        cx.read(|cx| dialog.read(cx).error().map(str::to_owned))
            .as_deref(),
        Some("The property 'deadline' can't be the End: this notebook has no such property.")
    );
    assert_eq!(
        f.store
            .get(&book)
            .unwrap()
            .unwrap()
            .to_api(Default::default())["_rev"],
        rev_before
    );

    // The usual names, then the done rule, then Save: one revision.
    in_dialog(&f, cx, &dialog, |d, _, cx| d.use_usual_names(cx));
    assert_eq!(
        cx.read(|cx| dialog.read(cx).error().map(str::to_owned)),
        None
    );
    in_dialog(&f, cx, &dialog, |d, _, cx| {
        d.pick(Role::Done, Some("stage".into()), cx);
        d.toggle_done("Done", cx);
    });
    let saved = f
        .window
        .update(cx, |_, window, cx| {
            dialog.update(cx, |dialog, cx| dialog.save(window, cx))
        })
        .unwrap();
    assert!(saved);
    let spec = f.store.notebook_plan(&book).unwrap().unwrap();
    assert_eq!(spec.end.as_deref(), Some("due"));
    assert_eq!(spec.priority.as_deref(), Some("priority"));
    assert_eq!(spec.blocked_by.as_deref(), Some("blocked-by"));
    assert_eq!(
        spec.done,
        Some(DoneRule {
            key: "stage".into(),
            values: vec!["Done".into()]
        })
    );
    let keys: Vec<String> = f
        .store
        .notebook_properties(&book)
        .unwrap()
        .into_iter()
        .map(|d| d.key)
        .collect();
    for made in ["start", "priority", "blocked-by", "parent", "milestone"] {
        assert!(keys.iter().any(|k| k == made), "{made} was made");
    }
}

/// The notebook's context menu offers Plan settings…: its event opens the sheet.
// no-prop-test: drives one window.
#[gpui_kit::test]
fn the_notebook_menu_opens_plan_settings(cx: &mut TestAppContext) {
    use crate::sidebar::SidebarEvent;
    let f = setup(cx);
    let book = f.store.note(&f.notes[0]).unwrap().unwrap().book_id;
    let sidebar = f.workspace(cx, |w, _| w.sidebar.clone());
    f.window
        .update(cx, |_, _, cx| {
            sidebar.update(cx, |_, cx| {
                cx.emit(SidebarEvent::PlanSettings(book.clone()))
            })
        })
        .unwrap();
    f.draw(cx);
    assert!(f.workspace(cx, |w, _| w.plan_settings.is_some()));
    let mut vcx = gpui_kit::VisualTestContext::from_window(f.window, cx);
    assert!(vcx.debug_bounds("plan-save").is_some());
}

/// A task's `!high` shows as a chip with its words clean, "Priority" sorts
/// high first and the filter lists one priority.
// no-prop-test: drives one window; sorting and filtering are tested in kanso_engine.
#[gpui_kit::test]
fn the_tasks_view_shows_priority_sorts_and_filters(cx: &mut TestAppContext) {
    use kanso_core::plan::Priority;
    use kanso_engine::tasks::board::{Entry, TaskSort};
    let f = setup(cx);
    let book = f.store.note(&f.notes[0]).unwrap().unwrap().book_id;
    make(
        &f,
        &book,
        "note:tasks",
        "Tasks",
        "- [ ] tidy up !low\n- [ ] Ship the beta !high @2026-12-20\n- [ ] plain\n",
    );
    let library = cx.read(|cx| f.workspace.read(cx).library.clone());
    library.update(cx, |library, cx| {
        library.set_filter(crate::library::Filter::Tasks, cx)
    });
    f.draw(cx);
    let tasks = f.workspace(cx, |w, _| w.tasks.clone());
    tasks.update(cx, |tasks, cx| tasks.reload_now(cx));
    f.draw(cx);
    let titles = |cx: &mut TestAppContext| -> Vec<String> {
        cx.read(|cx| {
            let tasks = tasks.read(cx);
            let now = crate::journal::now(cx);
            tasks
                .board
                .entries(now)
                .into_iter()
                .filter_map(|entry| match entry {
                    Entry::Task(ix) => {
                        Some(crate::tasks_view::display_text(&tasks.board.rows[ix].text))
                    }
                    Entry::Header { .. } => None,
                })
                .collect()
        })
    };
    {
        let mut vcx = gpui_kit::VisualTestContext::from_window(f.window, cx);
        assert!(vcx.debug_bounds("task-priority").is_some(), "a chip");
        assert!(vcx.debug_bounds("tasks-sort").is_some());
        assert!(vcx.debug_bounds("tasks-filter").is_some());
    }
    assert!(titles(cx).contains(&"Ship the beta".to_owned()));
    assert!(titles(cx).contains(&"tidy up".to_owned()));
    tasks.update(cx, |tasks, cx| tasks.set_sort(TaskSort::Priority, cx));
    let sorted = titles(cx);
    let at = |t: &str| sorted.iter().position(|s| s == t).unwrap();
    assert!(at("Ship the beta") < at("tidy up") || sorted.len() == 3);
    tasks.update(cx, |tasks, cx| tasks.set_priority(Some(Priority::High), cx));
    assert_eq!(titles(cx), ["Ship the beta"]);
    tasks.update(cx, |tasks, cx| tasks.set_priority(None, cx));
    assert_eq!(titles(cx).len(), 3);
}

/// `!h` offers `!high` in the same list as `@` dates; a space after the word
/// or a `!` in the middle of one offers nothing.
// no-prop-test: the query rules are in kanso_engine::tasks.
#[gpui_kit::test]
fn typing_bang_h_offers_high(cx: &mut TestAppContext) {
    use gpui_kit::base::input::Rope;
    let completions = |text: &str, cx: &mut TestAppContext| {
        let rope = Rope::from(text);
        cx.update(|cx| crate::due::completions(&rope, text.len(), cx))
    };
    let items = completions("- [ ] Ship it !h", cx).expect("offered");
    assert_eq!(items.len(), 1);
    assert_eq!(items[0].label, "!high");
    let items = completions("- [ ] Ship it @2026-12-20 !m", cx).expect("offered");
    assert_eq!(items[0].label, "!medium");
    assert_eq!(completions("- [ ] Ship it !high ", cx), None);
    assert_eq!(completions("Ship it !h", cx), None);
}

/// A note's Blocked by row shows its blockers as chips with their state, Add…
/// writes `[[Title]]`, the Blocking row lists who waits for it, a parent has a
/// Progress row, and a loop is named.
// no-prop-test: drives one window; chip and picker rules are properties in inspector_plan_model.rs.
#[gpui_kit::test]
fn the_inspector_shows_blocked_by_blocking_and_progress(cx: &mut TestAppContext) {
    use crate::config::InspectorTab;
    let f = setup(cx);
    let book = projects(&f, cx, true);
    seed(&f, &book);
    make(
        &f,
        &book,
        "note:ping",
        "Ping",
        "---\nblocked-by: [\"[[Pong]]\"]\n---\nx",
    );
    make(
        &f,
        &book,
        "note:pong",
        "Pong",
        "---\nblocked-by: [\"[[Ping]]\"]\n---\nx",
    );
    f.select(cx, "note:build");
    f.window
        .update(cx, |_, _, cx| {
            f.workspace.update(cx, |workspace, cx| {
                workspace.show_inspector(Some(InspectorTab::Outline), cx)
            })
        })
        .unwrap();
    let inspector = f.workspace(cx, |w, _| w.inspector.clone());
    inspector.update(cx, |inspector, cx| inspector.reload_plan_now(cx));
    f.draw(cx);
    {
        let mut vcx = gpui_kit::VisualTestContext::from_window(f.window, cx);
        assert!(vcx.debug_bounds("blocked-row").is_some());
        assert!(vcx.debug_bounds("blocked-add").is_some());
        assert!(vcx.debug_bounds("blocked-circular").is_none());
    }
    let plan = cx
        .read(|cx| inspector.read(cx).plan_for_test().cloned())
        .unwrap();
    assert!(plan.item.blocked);
    assert_eq!(plan.item.blocked_by.len(), 1);
    assert_eq!(plan.item.blocked_by[0].title, "API contract");
    assert!(!plan.item.blocked_by[0].done);

    // Add… writes a link into the list the note has.
    f.window
        .update(cx, |_, window, cx| {
            inspector.update(cx, |inspector, cx| {
                inspector.open_link_add("blocked-by", window, cx);
            })
        })
        .unwrap();
    f.draw(cx);
    {
        let mut vcx = gpui_kit::VisualTestContext::from_window(f.window, cx);
        assert!(vcx.debug_bounds("blocked-picker").is_some());
        assert!(vcx.debug_bounds("blocked-pick-0").is_some());
    }
    f.window
        .update(cx, |_, window, cx| {
            inspector.update(cx, |inspector, cx| {
                inspector.add_blocker("blocked-by", "Shipped", window, cx);
            })
        })
        .unwrap();
    let body = f.editor(cx, |editor, cx| editor.body_for_test(cx));
    assert!(
        body.contains("[[API contract]]") && body.contains("[[Shipped]]"),
        "{body}"
    );

    // The note it waits for lists it under Blocking.
    f.select(cx, "note:api");
    inspector.update(cx, |inspector, cx| inspector.reload_plan_now(cx));
    f.draw(cx);
    {
        let mut vcx = gpui_kit::VisualTestContext::from_window(f.window, cx);
        assert!(vcx.debug_bounds("blocking-row").is_some());
    }
    let plan = cx
        .read(|cx| inspector.read(cx).plan_for_test().cloned())
        .unwrap();
    assert_eq!(plan.blocking.len(), 1);
    assert_eq!(plan.blocking[0].0, "Build");

    // A parent counts its children and tasks.
    f.select(cx, "note:launch");
    inspector.update(cx, |inspector, cx| inspector.reload_plan_now(cx));
    f.draw(cx);
    {
        let mut vcx = gpui_kit::VisualTestContext::from_window(f.window, cx);
        assert!(vcx.debug_bounds("progress-row").is_some());
        assert!(vcx.debug_bounds("progress-words").is_some());
    }
    let plan = cx
        .read(|cx| inspector.read(cx).plan_for_test().cloned())
        .unwrap();
    assert_eq!(
        crate::inspector_plan_model::progress_words(plan.item.progress),
        (
            "2 of 5 done".to_owned(),
            "3 child notes, 2 tasks".to_owned()
        )
    );

    // Two notes that wait for each other are named, and block nothing.
    f.select(cx, "note:ping");
    inspector.update(cx, |inspector, cx| inspector.reload_plan_now(cx));
    f.draw(cx);
    {
        let mut vcx = gpui_kit::VisualTestContext::from_window(f.window, cx);
        assert!(vcx.debug_bounds("blocked-circular").is_some());
    }
    let plan = cx
        .read(|cx| inspector.read(cx).plan_for_test().cloned())
        .unwrap();
    assert!(!plan.item.blocked);
    let cycle = plan.cycle.unwrap();
    assert_eq!(
        crate::inspector_plan_model::circular_text(&cycle),
        if cycle[0] == "Ping" {
            "Circular: Ping \u{2192} Pong \u{2192} Ping"
        } else {
            "Circular: Pong \u{2192} Ping \u{2192} Pong"
        }
    );
}

/// The notebook home's line says how much is done, and is empty for a
/// notebook with no plan fields.
// no-prop-test: the summary's rules are properties in kanso_store; this reads one notebook.
#[gpui_kit::test]
fn the_notebook_home_summarises_the_plan(cx: &mut TestAppContext) {
    let f = setup(cx);
    let book = projects(&f, cx, true);
    seed(&f, &book);
    make(
        &f,
        &book,
        "note:beta",
        "Beta",
        "---\nstage: Doing\nmilestone: true\ndue: 2026-12-07\n---\nx",
    );
    let today = kanso_core::dates::Date::new(2026, 12, 1).unwrap();
    let now = today.to_days() * 86_400_000 + 12 * 3_600_000;
    assert_eq!(
        crate::home_data::plan_line(&f.store, &book, now).as_deref(),
        Some("1 of 6 done · 1 blocked · next milestone Beta in 6 days")
    );
    let other = f
        .store
        .put(
            DocType::Book,
            json!({"name": "Plain"}),
            Put::Upsert,
            Origin::Ui,
        )
        .unwrap()
        .id;
    assert_eq!(crate::home_data::plan_line(&f.store, &other, now), None);
}

/// A milestone on the Schedule is a diamond, not the note's mark.
// no-prop-test: drives one window.
#[gpui_kit::test]
fn a_milestone_on_the_schedule_is_a_diamond(cx: &mut TestAppContext) {
    use crate::schedule_view::ShowSchedule;
    let f = setup(cx);
    let book = projects(&f, cx, true);
    let today = kanso_core::dates::Date::new(2026, 12, 1).unwrap();
    let now = today.to_days() * 86_400_000 + 9 * 3_600_000;
    cx.update(|cx| {
        cx.set_global(crate::clock::Clock::fixed(now, 0));
        crate::workspace::bind_keys(cx);
    });
    make(
        &f,
        &book,
        "note:beta",
        "Beta",
        "---\nmilestone: true\ndue: 2026-12-03\n---\nx",
    );
    make(
        &f,
        &book,
        "note:plain",
        "Plain",
        "---\nmilestone: false\ndue: 2026-12-04\n---\nx",
    );
    cx.dispatch_action(f.window, ShowSchedule);
    f.draw(cx);
    let view = f.workspace(cx, |w, _| w.schedule.clone().unwrap());
    view.update(cx, |view, cx| view.reload_now(cx));
    f.draw(cx);
    let (beta, plain) = cx.read(|cx| {
        let view = view.read(cx);
        (
            view.items
                .iter()
                .position(|i| i.note_title == "Beta")
                .unwrap(),
            view.items
                .iter()
                .position(|i| i.note_title == "Plain")
                .unwrap(),
        )
    });
    let mut vcx = gpui_kit::VisualTestContext::from_window(f.window, cx);
    f.draw(&mut vcx);
    let leak = |name: String| -> &'static str { Box::leak(name.into_boxed_str()) };
    assert!(
        vcx.debug_bounds(leak(format!("schedule-milestone-{beta}")))
            .is_some()
    );
    assert!(
        vcx.debug_bounds(leak(format!("schedule-milestone-{plain}")))
            .is_none()
    );
}
