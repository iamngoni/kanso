//! Snapshot states for the plan (#523, step 4): Plan settings over a
//! notebook with a stale role, the board of a Projects-style notebook with
//! priority chips, a blocked card and rolled-up progress, and the
//! inspector's Blocked by, Blocking and Progress rows.

use gpui_kit::{AnyWindowHandle, Entity, HeadlessAppContext};
use kanso_core::DocType;
use kanso_core::plan::{DoneRule, PlanSpec};
use kanso_core::schema::{BoardOrder, BoardSpec, PropertyDef, PropertyType};
use kanso_store::{Origin, Put, Store};
use serde_json::json;

use crate::config::InspectorTab;
use crate::library::Filter;
use crate::workspace::Workspace;

/// The shots: name (`dark-…` or `light-…`), how to set the window up, and
/// the width of a dialog.
pub const SHOTS: &[(&str, super::Prepare, Option<f32>)] = &[
    ("dark-plan-settings", settings, Some(520.)),
    ("light-plan-settings", settings, Some(520.)),
    ("dark-plan-board", board, None),
    ("light-plan-board", board, None),
    ("dark-inspector-plan", inspector, None),
    ("light-inspector-plan", inspector, None),
];

fn def(key: &str, kind: PropertyType, options: &[&str]) -> PropertyDef {
    PropertyDef {
        key: key.into(),
        kind,
        options: options.iter().map(|o| (*o).to_owned()).collect(),
    }
}

/// A Projects-style notebook: its properties, plan fields, a board grouped
/// by stage, and a launch with children, one of them blocked.
fn seed(store: &Store, with_stale_role: bool) -> String {
    let book = store
        .put(
            DocType::Book,
            json!({"_id": "book:plan", "name": "Launch"}),
            Put::Upsert,
            Origin::Ui,
        )
        .unwrap()
        .id;
    store
        .set_notebook_properties(
            &book,
            &[
                def(
                    "stage",
                    PropertyType::Select,
                    &["Backlog", "Planned", "In progress", "Review", "Done"],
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
    store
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
    if with_stale_role {
        // The notebook's End names a property it has since lost.
        store
            .put(
                DocType::Book,
                json!({"_id": book, "kansoPlan": {
                    "start": "start", "end": "deadline", "priority": "priority",
                    "blockedBy": "blocked-by", "parent": "parent", "milestone": "milestone",
                    "done": {"key": "stage", "values": ["Done"]}
                }}),
                Put::Merge,
                Origin::Ui,
            )
            .unwrap();
    }
    store
        .set_notebook_board(
            &book,
            Some(&BoardSpec {
                by: "stage".into(),
                lanes: Vec::new(),
                show_unset: false,
                order: BoardOrder::Priority,
            }),
            Origin::Ui,
        )
        .unwrap();
    let note = |id: &str, title: &str, body: &str| {
        store
            .put(
                DocType::Note,
                json!({"_id": id, "title": title, "bookId": book, "body": body, "updatedAt": 1000}),
                Put::Upsert,
                Origin::Ui,
            )
            .unwrap();
    };
    note(
        "note:plan-launch",
        "Launch plan",
        "---\nstage: Planned\npriority: High\nstart: 2026-05-28\ndue: 2026-06-25\n---\n# Launch plan\n- [ ] Pick a date\n- [x] Book the venue\n",
    );
    note(
        "note:plan-design",
        "Design review",
        "---\nstage: Done\npriority: High\nparent: \"[[Launch plan]]\"\n---\n# Design review\n",
    );
    note(
        "note:plan-api",
        "API contract",
        "---\nstage: In progress\npriority: Medium\nparent: \"[[Launch plan]]\"\n---\n# API contract\n- [ ] Draft\n- [ ] Review\n",
    );
    note(
        "note:plan-build",
        "Build the beta",
        "---\nstage: Planned\npriority: High\nparent: \"[[Launch plan]]\"\nblocked-by: [\"[[API contract]]\", \"[[Design review]]\"]\n---\n# Build the beta\n",
    );
    note(
        "note:plan-notes",
        "Write release notes",
        "---\nstage: Backlog\npriority: Low\nparent: \"[[Launch plan]]\"\n---\n# Write release notes\n",
    );
    book
}

/// Plan settings over a notebook whose End names a property it no longer
/// has, so its row reads "(missing)" and the error shows.
fn settings(
    cx: &mut HeadlessAppContext,
    window: AnyWindowHandle,
    workspace: &Entity<Workspace>,
    store: &Store,
) {
    // Without it the dialog is drawn mid slide-in.
    cx.update(|cx| cx.set_reduce_motion(true));
    let book = seed(store, true);
    let store = cx.update(|cx| workspace.read(cx).store.clone());
    cx.update_window(window, |_, window, cx| {
        let dialog = crate::plan_settings_dialog::open_dialog(store, book, window, cx, |_, _| {});
        dialog.update(cx, |dialog, cx| {
            dialog.save(window, cx);
        });
    })
    .unwrap();
}

/// The board of the notebook, ordered by priority.
fn board(
    cx: &mut HeadlessAppContext,
    window: AnyWindowHandle,
    workspace: &Entity<Workspace>,
    store: &Store,
) {
    let book = seed(store, false);
    let library = cx.update(|cx| workspace.read(cx).library.clone());
    cx.update(|cx| {
        library.update(cx, |library, cx| {
            library.reload(cx);
            library.set_filter(Filter::Book(book), cx);
        })
    });
    cx.run_until_parked();
    super::show_board(cx, window, workspace, kanso_engine::board::BoardKind::Notes);
}

/// The inspector over the blocked note.
fn inspector(
    cx: &mut HeadlessAppContext,
    _: AnyWindowHandle,
    workspace: &Entity<Workspace>,
    store: &Store,
) {
    seed(store, false);
    // No notice banner over the panes.
    cx.update(|cx| {
        cx.set_global(crate::notices::NoticeBoard {
            list: &[],
            previous: None,
        })
    });
    let library = cx.update(|cx| workspace.read(cx).library.clone());
    cx.update(|cx| {
        library.update(cx, |library, cx| {
            library.reload(cx);
            library.select(Some("note:plan-build".to_owned()), cx);
        })
    });
    cx.run_until_parked();
    cx.update(|cx| {
        let inspector = workspace.read(cx).inspector.clone();
        inspector.update(cx, |inspector, cx| inspector.reload_plan_now(cx));
        workspace.update(cx, |workspace, cx| {
            workspace.show_inspector(Some(InspectorTab::Outline), cx)
        })
    });
}
