//! Snapshot states for the Timeline (#523, step 5): a Projects-style
//! notebook around the demo's Thursday 28 May 2026 at the week's zoom
//! grouped by parent (a red arrow, a milestone, the today line and the
//! Unscheduled tray open), at the month's zoom grouped by stage, and the two
//! empty states.

use gpui_kit::{AnyWindowHandle, Entity, HeadlessAppContext};
use kanso_core::DocType;
use kanso_core::plan::{DoneRule, PlanSpec};
use kanso_core::schema::{BoardOrder, BoardSpec, PropertyDef, PropertyType};
use kanso_store::{Origin, Put, Store};
use serde_json::json;

use crate::library::Filter;
use crate::timeline_model::{GroupBy, Zoom};
use crate::workspace::Workspace;

/// The shots: name (`dark-…` or `light-…`), how to set the window up, and
/// the width of a dialog.
pub const SHOTS: &[(&str, super::Prepare, Option<f32>)] = &[
    ("dark-timeline-week", week, None),
    ("light-timeline-week", week, None),
    ("dark-timeline-month", month, None),
    ("light-timeline-month", month, None),
    ("dark-timeline-empty", empty, None),
    ("light-timeline-empty", empty, None),
    ("dark-timeline-no-dates", no_role, None),
    ("light-timeline-no-dates", no_role, None),
];

fn def(key: &str, kind: PropertyType, options: &[&str]) -> PropertyDef {
    PropertyDef {
        key: key.into(),
        kind,
        options: options.iter().map(|o| (*o).to_owned()).collect(),
    }
}

fn properties() -> Vec<PropertyDef> {
    vec![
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
    ]
}

/// A Projects-style notebook; `dated` puts days on the notes.
fn seed(store: &Store, dated: bool) -> String {
    let book = store
        .put(
            DocType::Book,
            json!({"_id": "book:launch", "name": "Launch", "kansoColor": "#4f8cff"}),
            Put::Upsert,
            Origin::Ui,
        )
        .unwrap()
        .id;
    store
        .set_notebook_properties(&book, &properties(), Origin::Ui)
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
    store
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
    let note = |id: &str, title: &str, front: &str, tasks: &str| {
        let front = if dated { front } else { "" };
        store
            .put(
                DocType::Note,
                json!({
                    "_id": id, "title": title, "bookId": book, "updatedAt": 1000,
                    "body": format!("---\n{front}---\n# {title}\n{tasks}"),
                }),
                Put::Upsert,
                Origin::Ui,
            )
            .unwrap();
    };
    // Today is Thursday 28 May.
    note(
        "note:tl-launch",
        "Launch plan",
        "stage: In progress\npriority: High\nstart: 2026-05-20\ndue: 2026-06-30\n",
        "- [x] Pick a date\n- [ ] Book the venue\n",
    );
    note(
        "note:tl-design",
        "Design review",
        "stage: Done\npriority: High\nparent: \"[[Launch plan]]\"\nstart: 2026-05-20\ndue: 2026-05-27\n",
        "",
    );
    note(
        "note:tl-api",
        "API contract",
        "stage: In progress\npriority: High\nparent: \"[[Launch plan]]\"\nstart: 2026-05-25\ndue: 2026-06-05\n",
        "- [x] Draft\n- [ ] Review\n- [ ] Sign off\n",
    );
    note(
        "note:tl-build",
        "Build the beta",
        "stage: Planned\npriority: Medium\nparent: \"[[Launch plan]]\"\nstart: 2026-06-03\ndue: 2026-06-18\nblocked-by: [\"[[API contract]]\", \"[[Design review]]\"]\n",
        "",
    );
    note(
        "note:tl-test",
        "Test with customers",
        "stage: Backlog\npriority: Medium\nparent: \"[[Launch plan]]\"\nstart: 2026-06-19\ndue: 2026-06-26\nblocked-by: [\"[[Build the beta]]\"]\n",
        "",
    );
    note(
        "note:tl-beta",
        "Beta",
        "stage: Planned\nparent: \"[[Launch plan]]\"\nmilestone: true\ndue: 2026-06-19\n",
        "- [ ] Announce\n- [ ] Invite testers\n",
    );
    note(
        "note:tl-notes",
        "Write release notes",
        "stage: Backlog\npriority: Low\nparent: \"[[Launch plan]]\"\n",
        "",
    );
    note(
        "note:tl-pricing",
        "Pricing page",
        "stage: Backlog\npriority: Medium\n",
        "",
    );
    note(
        "note:tl-press",
        "Press kit",
        "stage: Backlog\npriority: Low\n",
        "",
    );
    // A note outside the launch, to give the stage groups more than one.
    note(
        "note:tl-hiring",
        "Hire a designer",
        "stage: Review\npriority: Medium\nstart: 2026-05-27\ndue: 2026-06-12\n",
        "",
    );
    book
}

fn show(
    cx: &mut HeadlessAppContext,
    window: AnyWindowHandle,
    workspace: &Entity<Workspace>,
    book: &str,
    zoom: Zoom,
    group: GroupBy,
    tray: bool,
) {
    let library = cx.update(|cx| workspace.read(cx).library.clone());
    cx.update(|cx| {
        library.update(cx, |library, cx| {
            library.reload(cx);
            library.set_filter(Filter::Book(book.to_owned()), cx)
        })
    });
    cx.run_until_parked();
    cx.update_window(window, |_, window, cx| {
        workspace.update(cx, |workspace, cx| {
            workspace.show_timeline(Some(book.to_owned()), window, cx)
        });
    })
    .unwrap();
    cx.update(|cx| {
        let view = workspace.read(cx).timeline.clone().unwrap();
        view.update(cx, |view, cx| {
            view.set_zoom(zoom, cx);
            view.group = group;
            view.reload_now(cx);
            if tray {
                view.toggle_tray(cx);
            }
            view.select(Some("note:tl-build".to_owned()), cx);
        });
    });
    cx.run_until_parked();
}

/// The week's zoom, grouped by parent: arrows (the build starts before the
/// API contract ends, so its arrow is red), a milestone, the today line and
/// the tray open.
fn week(
    cx: &mut HeadlessAppContext,
    window: AnyWindowHandle,
    workspace: &Entity<Workspace>,
    store: &Store,
) {
    let book = seed(store, true);
    show(
        cx,
        window,
        workspace,
        &book,
        Zoom::Week,
        GroupBy::Parent,
        true,
    );
}

/// The month's zoom, grouped by the board's stage.
fn month(
    cx: &mut HeadlessAppContext,
    window: AnyWindowHandle,
    workspace: &Entity<Workspace>,
    store: &Store,
) {
    let book = seed(store, true);
    show(
        cx,
        window,
        workspace,
        &book,
        Zoom::Month,
        GroupBy::Property("stage".into()),
        false,
    );
}

/// A notebook whose notes have no dates yet: the empty state, the tray
/// beneath it.
fn empty(
    cx: &mut HeadlessAppContext,
    window: AnyWindowHandle,
    workspace: &Entity<Workspace>,
    store: &Store,
) {
    let book = seed(store, false);
    show(
        cx,
        window,
        workspace,
        &book,
        Zoom::Week,
        GroupBy::None,
        true,
    );
}

/// A notebook with no start or end property at all.
fn no_role(
    cx: &mut HeadlessAppContext,
    window: AnyWindowHandle,
    workspace: &Entity<Workspace>,
    store: &Store,
) {
    let book = store
        .put(
            DocType::Book,
            json!({"_id": "book:recipes", "name": "Recipes"}),
            Put::Upsert,
            Origin::Ui,
        )
        .unwrap()
        .id;
    store
        .set_notebook_properties(
            &book,
            &[def("cuisine", PropertyType::Text, &[])],
            Origin::Ui,
        )
        .unwrap();
    store
        .put(
            DocType::Note,
            json!({"_id": "note:tl-soup", "title": "Soup", "bookId": book, "body": "# Soup\n"}),
            Put::Upsert,
            Origin::Ui,
        )
        .unwrap();
    show(
        cx,
        window,
        workspace,
        &book,
        Zoom::Week,
        GroupBy::None,
        false,
    );
}
