use super::*;
use crate::Put;
use kanso_core::DocType;
use kanso_core::plan::{DoneRule, PlanSpec};
use proptest::prelude::*;
use proptest::test_runner::{Config, RngAlgorithm, RngSeed};
use serde_json::json;

fn def(key: &str, kind: PropertyType, options: &[&str]) -> PropertyDef {
    PropertyDef {
        key: key.into(),
        kind,
        options: options.iter().map(|o| (*o).to_owned()).collect(),
    }
}

fn temp_store() -> (tempfile::TempDir, Store) {
    let dir = tempfile::tempdir().unwrap();
    let store = Store::open(dir.path().join("kanso.db")).unwrap();
    (dir, store)
}

fn day(y: i32, m: u32, d: u32) -> Date {
    Date::new(y, m, d).unwrap()
}

/// A notebook with the Projects properties and plan fields.
fn projects(store: &Store, id: &str, parent: Option<&str>) -> String {
    store
        .put(
            DocType::Book,
            json!({"_id": id, "name": id, "parentBookId": parent}),
            Put::Upsert,
            Origin::Ui,
        )
        .unwrap();
    store
        .set_notebook_properties(
            id,
            &[
                def(
                    "stage",
                    PropertyType::Select,
                    &["Backlog", "In progress", "Done"],
                ),
                def("priority", PropertyType::Select, &["High", "Medium", "Low"]),
                def("start", PropertyType::Date, &[]),
                def("due", PropertyType::DateTimeZone, &[]),
                def("blocked-by", PropertyType::List, &[]),
                def("parent", PropertyType::Text, &[]),
                def("milestone", PropertyType::Bool, &[]),
            ],
            Origin::Ui,
        )
        .unwrap();
    store
        .set_plan(
            id,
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
    id.to_owned()
}

fn note(store: &Store, id: &str, title: &str, body: &str, book: &str) {
    note_with(store, id, title, body, book, "active");
}

fn note_with(store: &Store, id: &str, title: &str, body: &str, book: &str, status: &str) {
    let mut doc = json!({"_id": id, "title": title, "body": body, "bookId": book,
                         "status": status, "updatedAt": 1000});
    if let Some(current) = store.get(id).unwrap() {
        doc["_rev"] = json!(current.rev);
    }
    store
        .put(DocType::Note, doc, Put::Upsert, Origin::Ui)
        .unwrap();
}

fn query(book: &str) -> PlanQuery {
    PlanQuery {
        books: vec![book.into()],
        include_children: false,
        scope: None,
    }
}

fn item<'a>(plan: &'a Plan, id: &str) -> &'a PlanItem {
    plan.items.iter().find(|i| i.note_id == id).unwrap()
}

/// The sample plan: Launch (parent of Design and Build), Build waits for
/// Design, Beta is a milestone under Launch.
fn launch(store: &Store, book: &str) {
    note(
        store,
        "note:launch",
        "Launch plan",
        "---\nstage: In progress\nstart: 2026-12-01\ndue: 2026-12-29T09:00 Africa/Harare\n---\n- [x] Brief\n- [ ] Budget\n",
        book,
    );
    note(
        store,
        "note:design",
        "Design review",
        "---\nstage: Done\npriority: High\nstart: 2026-12-01\ndue: 2026-12-06T09:00 Africa/Harare\nparent: \"[[Launch plan]]\"\n---\n- [x] Mockups\n",
        book,
    );
    note(
        store,
        "note:build",
        "Build the beta",
        "---\nstage: In progress\npriority: Medium\nparent: \"[[Launch plan]]\"\nblocked-by: [\"[[Design review]]\", \"[[Nothing here]]\"]\n---\n- [ ] Compile\n- [ ] Test\n",
        book,
    );
    note(
        store,
        "note:beta",
        "Beta",
        "---\nmilestone: true\ndue: 2026-12-22T00:00 Africa/Harare\nparent: \"[[Launch plan]]\"\n---\n",
        book,
    );
}

#[test]
fn a_plan_reads_dates_priority_progress_and_what_waits() {
    let (_dir, store) = temp_store();
    let book = projects(&store, "book:p", None);
    launch(&store, &book);
    let plan = plan(&store, &query(&book)).unwrap();
    assert_eq!(plan.items.len(), 4);
    assert!(!plan.truncated && plan.cycles.is_empty());
    assert!(plan.roles.any());

    let design = item(&plan, "note:design");
    assert_eq!(design.start.as_ref().unwrap().date, day(2026, 12, 1));
    let end = design.end.as_ref().unwrap();
    assert_eq!(
        (end.date, end.time, end.zone.as_deref()),
        (day(2026, 12, 6), Some((9, 0)), Some("Africa/Harare"))
    );
    assert_eq!(design.priority, Some((0, "High".into())));
    assert!(design.done && !design.blocked);
    assert_eq!(design.parent.as_deref(), Some("note:launch"));
    assert_eq!(design.blocking, ["note:build"]);

    // Build waits for Design, which is done; the other link names no note.
    let build = item(&plan, "note:build");
    assert!(!build.blocked);
    assert_eq!(build.blocked_by.len(), 2);
    assert_eq!(
        build.blocked_by[0].target,
        DepTarget::Note("note:design".into())
    );
    assert!(build.blocked_by[0].done);
    assert_eq!(
        build.blocked_by[1].target,
        DepTarget::Missing("Nothing here".into())
    );
    assert_eq!(build.priority, Some((1, "Medium".into())));

    assert!(item(&plan, "note:beta").milestone);

    // Launch: its 2 tasks, then 3 children (Design done) and their tasks.
    let launch = item(&plan, "note:launch");
    assert_eq!(
        launch.progress,
        Progress {
            done: 1 + 1 + 1,
            total: 2 + 3 + 1 + 2,
            child_notes: 3,
            tasks: 2 + 1 + 2,
        }
    );
    // A note with nothing under it counts its own tasks only.
    assert_eq!(
        item(&plan, "note:build").progress,
        Progress {
            done: 0,
            total: 2,
            child_notes: 0,
            tasks: 2
        }
    );
}

#[test]
fn a_note_waits_until_what_it_waits_for_is_done() {
    let (_dir, store) = temp_store();
    let book = projects(&store, "book:p", None);
    launch(&store, &book);
    note(
        &store,
        "note:design",
        "Design review",
        "---\nstage: In progress\n---\n",
        &book,
    );
    let p = plan(&store, &query(&book)).unwrap();
    assert!(item(&p, "note:build").blocked);
    // Completed status counts as done.
    note_with(
        &store,
        "note:design",
        "Design review",
        "---\nstage: In progress\n---\n",
        &book,
        "completed",
    );
    assert!(!item(&plan(&store, &query(&book)).unwrap(), "note:build").blocked);
    // A dropped note holds nothing back.
    note_with(
        &store,
        "note:design",
        "Design review",
        "---\nstage: In progress\n---\n",
        &book,
        "dropped",
    );
    let p = plan(&store, &query(&book)).unwrap();
    assert!(!item(&p, "note:build").blocked);
    assert!(item(&p, "note:design").dropped);
    // And counts toward no progress.
    assert_eq!(item(&p, "note:launch").progress.child_notes, 2);
}

#[test]
fn a_loop_of_links_blocks_nothing_and_is_named() {
    let (_dir, store) = temp_store();
    let book = projects(&store, "book:p", None);
    let waits = |on: &str| format!("---\nblocked-by: [\"[[{on}]]\"]\n---\n");
    note(&store, "note:a", "A", &waits("B"), &book);
    note(&store, "note:b", "B", &waits("C"), &book);
    note(&store, "note:c", "C", &waits("A"), &book);
    note(&store, "note:d", "D", &waits("A"), &book);
    note(&store, "note:self", "Self", &waits("Self"), &book);
    let p = plan(&store, &query(&book)).unwrap();
    for id in ["note:a", "note:b", "note:c", "note:self"] {
        let it = item(&p, id);
        assert!(!it.blocked, "{id}");
        assert!(it.blocked_by.iter().all(|d| d.circular), "{id}");
    }
    // Only D, outside the loop, is waiting on anything.
    assert_eq!(item(&p, "note:a").blocking, ["note:d"]);
    assert!(item(&p, "note:b").blocking.is_empty());
    assert!(item(&p, "note:self").blocking.is_empty());
    // D waits for A, which is in the loop but is not done.
    let d = item(&p, "note:d");
    assert!(d.blocked && !d.blocked_by[0].circular);
    assert_eq!(p.cycles.len(), 2);
    let abc: Vec<&str> = p.cycles[0].iter().map(String::as_str).collect();
    assert_eq!(abc, ["note:a", "note:b", "note:c"]);
    assert_eq!(p.cycles[1], ["note:self"]);
}

#[test]
fn a_loop_of_parents_still_counts_each_note_once() {
    let (_dir, store) = temp_store();
    let book = projects(&store, "book:p", None);
    let under = |p: &str| format!("---\nparent: \"[[{p}]]\"\n---\n- [x] t\n");
    note(&store, "note:a", "A", &under("B"), &book);
    note(&store, "note:b", "B", &under("A"), &book);
    note(&store, "note:me", "Me", &under("Me"), &book);
    let p = plan(&store, &query(&book)).unwrap();
    let a = item(&p, "note:a").progress;
    assert_eq!((a.child_notes, a.tasks, a.total), (1, 2, 3));
    assert_eq!(item(&p, "note:me").progress.child_notes, 0);
    assert_eq!(item(&p, "note:me").parent, None);
}

#[test]
fn a_locked_note_is_a_title_and_one_undone_item() {
    let (_dir, store) = temp_store();
    let book = projects(&store, "book:p", None);
    note(
        &store,
        "note:open",
        "Open",
        "---\nparent: \"[[Hidden plan]]\"\nblocked-by: [\"[[Hidden plan]]\"]\n---\n",
        &book,
    );
    note(
        &store,
        "note:hidden",
        "Hidden plan",
        "---\nstage: Done\ndue: 2026-12-01T09:00 UTC\npriority: High\n---\n- [x] secret task\n",
        &book,
    );
    let mut sealed = store.get_api("note:hidden", None, false).unwrap();
    sealed["body"] = "".into();
    sealed["kansoLock"] =
        json!({"v": 1, "salt": "c2FsdA", "m": 64, "t": 1, "p": 1, "data": "sealed"});
    store.lock_note(sealed).unwrap();

    let p = plan(&store, &query(&book)).unwrap();
    let hidden = item(&p, "note:hidden");
    assert!(hidden.locked);
    assert_eq!(hidden.title, "Locked note");
    assert!(hidden.start.is_none() && hidden.end.is_none() && hidden.priority.is_none());
    assert!(!hidden.done);
    assert_eq!(hidden.progress.tasks, 0);
    // The open note waits for it, and is its one (undone) child.
    let open = item(&p, "note:open");
    assert!(open.blocked);
    assert_eq!(open.blocked_by[0].title, "Locked note");
    assert_eq!((hidden.progress.child_notes, hidden.progress.total), (1, 1));
    // A sealed note says no parent, so it is a child of nothing.
    note(&store, "note:top", "Top", "---\n---\n", &book);
    note(
        &store,
        "note:open",
        "Open",
        "---\nparent: \"[[Top]]\"\n---\n",
        &book,
    );
    let mut sealed = store.get_api("note:open", None, false).unwrap();
    sealed["body"] = "".into();
    sealed["kansoLock"] =
        json!({"v": 1, "salt": "c2FsdA", "m": 64, "t": 1, "p": 1, "data": "sealed"});
    store.lock_note(sealed).unwrap();
    let p = plan(&store, &query(&book)).unwrap();
    // Its parent is not read from the sealed text, so it is no child.
    assert_eq!(item(&p, "note:top").progress.total, 0);
}

#[test]
fn a_note_outside_the_scope_blocks_without_a_name() {
    let (_dir, store) = temp_store();
    let book = projects(&store, "book:p", None);
    let other = projects(&store, "book:other", None);
    note(
        &store,
        "note:mine",
        "Mine",
        "---\nblocked-by: [\"[[Theirs]]\"]\nparent: \"[[Theirs]]\"\n---\n",
        &book,
    );
    note(
        &store,
        "note:theirs",
        "Theirs",
        "---\nstage: Done\n---\n",
        &other,
    );
    let scoped = PlanQuery {
        scope: Some(vec![book.clone()]),
        ..query(&book)
    };
    let p = plan(&store, &scoped).unwrap();
    let mine = item(&p, "note:mine");
    assert_eq!(mine.blocked_by[0].target, DepTarget::NotShared);
    assert_eq!(mine.blocked_by[0].title, "A note you can't see");
    assert!(mine.blocked);
    assert_eq!(mine.parent, None);
    // Asked for the other notebook, a scoped reader gets nothing of it.
    let none = plan(
        &store,
        &PlanQuery {
            scope: Some(vec![book.clone()]),
            ..query(&other)
        },
    )
    .unwrap();
    assert!(none.items.is_empty());
    // Unscoped, the link finds the done note across notebooks.
    let all = plan(&store, &query(&book)).unwrap();
    assert!(!item(&all, "note:mine").blocked);
}

#[test]
fn titles_resolve_in_the_same_tree_first() {
    let (_dir, store) = temp_store();
    let a = projects(&store, "book:a", None);
    let inner = projects(&store, "book:inner", Some("book:a"));
    let b = projects(&store, "book:b", None);
    // "Spec" in B is older than the one inside A's tree.
    note(&store, "note:spec-b", "Spec", "---\nstage: Done\n---\n", &b);
    note(
        &store,
        "note:spec-a",
        "Spec",
        "---\nstage: Backlog\n---\n",
        &inner,
    );
    note(
        &store,
        "note:wait",
        "Wait",
        "---\nblocked-by: [\"[[Spec]]\"]\n---\n",
        &a,
    );
    let p = plan(
        &store,
        &PlanQuery {
            books: vec![a.clone()],
            include_children: true,
            scope: None,
        },
    )
    .unwrap();
    let wait = item(&p, "note:wait");
    assert_eq!(
        wait.blocked_by[0].target,
        DepTarget::Note("note:spec-a".into())
    );
    assert!(wait.blocked);
    // The notebook inside is in the plan only when asked for.
    assert!(p.items.iter().any(|i| i.note_id == "note:spec-a"));
    let without = plan(&store, &query(&a)).unwrap();
    assert!(without.items.iter().all(|i| i.note_id != "note:spec-a"));
}

#[test]
fn a_note_the_reader_may_not_see_is_not_in_the_plan_or_named() {
    let (_dir, store) = temp_store();
    let book = projects(&store, "book:p", None);
    note(
        &store,
        "note:a",
        "Public",
        "---\nblocked-by: [\"[[Private]]\"]\nparent: \"[[Private]]\"\n---\n",
        &book,
    );
    note(
        &store,
        "note:b",
        "Private",
        "---\nstage: Done\n---\n- [ ] x\n",
        &book,
    );
    let p = plan_visible(&store, &query(&book), &|id| id != "note:b").unwrap();
    assert_eq!(p.items.len(), 1);
    let a = item(&p, "note:a");
    assert_eq!(a.blocked_by[0].target, DepTarget::NotShared);
    assert_eq!(a.blocked_by[0].title, "A note you can't see");
    assert!(a.blocked);
    assert_eq!(a.parent, None);
}

#[test]
fn a_plan_stops_at_its_cap() {
    let (_dir, store) = temp_store();
    let book = projects(&store, "book:p", None);
    for n in 0..5 {
        note(&store, &format!("note:n{n}"), &format!("N{n}"), "", &book);
    }
    let p = read_plan(&store, &query(&book), 3, &|_| true).unwrap();
    assert_eq!(p.items.len(), 3);
    assert!(p.truncated);
    let p = read_plan(&store, &query(&book), 5, &|_| true).unwrap();
    assert_eq!(p.items.len(), 5);
    assert!(!p.truncated);
}

#[test]
fn a_notebook_with_no_plan_fields_uses_the_usual_names() {
    let (_dir, store) = temp_store();
    store
        .put(
            DocType::Book,
            json!({"_id": "book:x", "name": "X"}),
            Put::Upsert,
            Origin::Ui,
        )
        .unwrap();
    assert!(note_plan(&store, "note:nope").unwrap().is_none());
    note(
        &store,
        "note:one",
        "One",
        "---\ndue: 2026-12-01\n---\n",
        "book:x",
    );
    // No properties, no plan roles: nothing for the inspector.
    assert!(note_plan(&store, "note:one").unwrap().is_none());
    store
        .set_notebook_properties("book:x", &[def("due", PropertyType::Date, &[])], Origin::Ui)
        .unwrap();
    let it = note_plan(&store, "note:one").unwrap().unwrap();
    assert_eq!(it.end.unwrap().date, day(2026, 12, 1));
}

#[test]
fn the_summary_reads_in_one_line() {
    let (_dir, store) = temp_store();
    let book = projects(&store, "book:p", None);
    launch(&store, &book);
    note(
        &store,
        "note:wait",
        "Wait",
        "---\nblocked-by: [\"[[Beta]]\"]\n---\n",
        &book,
    );
    note_with(&store, "note:gone", "Gone", "", &book, "dropped");
    let p = plan(&store, &query(&book)).unwrap();
    let s = summary(&p, day(2026, 12, 16));
    assert_eq!((s.done, s.total, s.blocked), (1, 5, 1));
    let next = s.next_milestone.clone().unwrap();
    assert_eq!((next.title.as_str(), next.days), ("Beta", 6));
    assert_eq!(
        s.text.as_deref(),
        Some("1 of 5 done · 1 blocked · next milestone Beta in 6 days")
    );
    assert!(
        summary(&p, day(2026, 12, 22))
            .text
            .unwrap()
            .ends_with("Beta today")
    );
    assert!(
        summary(&p, day(2026, 12, 21))
            .text
            .unwrap()
            .ends_with("Beta tomorrow")
    );
    // Past the milestone, the line stops naming it.
    assert!(
        !summary(&p, day(2026, 12, 23))
            .text
            .unwrap()
            .contains("milestone")
    );
    // A notebook with no plan fields has no line.
    let empty = Plan {
        roles: PlanRoles::default(),
        items: Vec::new(),
        cycles: Vec::new(),
        truncated: false,
    };
    assert_eq!(summary(&empty, day(2026, 12, 1)).text, None);
}

// MARK: Moving dates

fn body(store: &Store, id: &str) -> String {
    store.note(id).unwrap().unwrap().body
}

#[test]
fn a_moved_note_keeps_its_time_and_zone_and_comes_back_on_undo() {
    let (_dir, store) = temp_store();
    let book = projects(&store, "book:p", None);
    launch(&store, &book);
    let before = body(&store, "note:design");
    let undo = move_dates(&store, "note:design", &DateEdit::Move(3), 5000, Origin::Ui)
        .unwrap()
        .unwrap();
    let after = body(&store, "note:design");
    assert!(after.contains("start: 2026-12-04\n"), "{after}");
    assert!(
        after.contains("due: 2026-12-09T09:00 Africa/Harare\n"),
        "{after}"
    );
    assert_eq!(
        after.replace("12-04", "12-01").replace("12-09", "12-06"),
        before
    );
    assert!(store.undo_note_property(&undo, Origin::Ui).unwrap());
    assert_eq!(body(&store, "note:design"), before);
    // Moving by nothing writes nothing.
    assert!(
        move_dates(&store, "note:design", &DateEdit::Move(0), 6000, Origin::Ui)
            .unwrap()
            .is_none()
    );
}

#[test]
fn resizing_stops_at_the_other_end_and_a_drop_sets_both() {
    let (_dir, store) = temp_store();
    let book = projects(&store, "book:p", None);
    launch(&store, &book);
    // The end can't go before the start.
    move_dates(
        &store,
        "note:design",
        &DateEdit::End(day(2026, 11, 20)),
        1,
        Origin::Ui,
    )
    .unwrap();
    assert!(body(&store, "note:design").contains("due: 2026-12-01T09:00 Africa/Harare\n"));
    // Nor the start after the end.
    move_dates(
        &store,
        "note:design",
        &DateEdit::Start(day(2026, 12, 30)),
        1,
        Origin::Ui,
    )
    .unwrap();
    assert!(body(&store, "note:design").contains("start: 2026-12-01\n"));
    move_dates(
        &store,
        "note:design",
        &DateEdit::Start(day(2026, 11, 25)),
        1,
        Origin::Ui,
    )
    .unwrap();
    assert!(body(&store, "note:design").contains("start: 2026-11-25\n"));
    // A note with no dates gets them on the day, as each property's type
    // writes one.
    move_dates(
        &store,
        "note:build",
        &DateEdit::Set(day(2026, 12, 10)),
        1,
        Origin::Ui,
    )
    .unwrap();
    let build = body(&store, "note:build");
    assert!(build.contains("start: 2026-12-10\n"), "{build}");
    assert!(build.contains("due: 2026-12-10T00:00 UTC\n"), "{build}");
    // Moving a note that has no dates changes nothing.
    assert!(
        move_dates(&store, "note:beta", &DateEdit::Move(2), 1, Origin::Ui)
            .unwrap()
            .is_some(),
        "its due moves"
    );
    move_dates(&store, "note:build", &DateEdit::Clear, 1, Origin::Ui).unwrap();
    let cleared = plan(&store, &query(&book)).unwrap();
    let build = item(&cleared, "note:build");
    assert!(build.start.is_none() && build.end.is_none());
}

#[test]
fn dates_are_not_moved_in_a_notebook_without_them_or_a_locked_note() {
    let (_dir, store) = temp_store();
    store
        .put(
            DocType::Book,
            json!({"_id": "book:x", "name": "X"}),
            Put::Upsert,
            Origin::Ui,
        )
        .unwrap();
    note(&store, "note:one", "One", "x", "book:x");
    let err = move_dates(&store, "note:one", &DateEdit::Clear, 1, Origin::Ui).unwrap_err();
    assert!(
        matches!(&err, StoreError::Invalid(m) if m == "This notebook has no start or end property.")
    );
    assert!(matches!(
        move_dates(&store, "note:none", &DateEdit::Clear, 1, Origin::Ui),
        Err(StoreError::NotFound)
    ));
}

// MARK: Properties

fn config() -> Config {
    Config {
        cases: 512,
        rng_seed: RngSeed::Fixed(0x0070_6c61_6e32),
        rng_algorithm: RngAlgorithm::ChaCha,
        failure_persistence: None,
        ..Config::default()
    }
}

fn gen_node() -> impl Strategy<Value = Node> {
    (0u32..4, 0u32..4, any::<bool>(), 0u8..6).prop_map(|(total, done, finished, drop)| Node {
        tasks_total: total,
        tasks_done: done.min(total),
        done: finished,
        dropped: drop == 0,
    })
}

/// Nodes and a parent for each: any graph, loops and self-parents included.
fn gen_tree() -> impl Strategy<Value = (Vec<Node>, Vec<Option<usize>>)> {
    (1usize..14).prop_flat_map(|n| {
        (
            prop::collection::vec(gen_node(), n),
            prop::collection::vec(prop::option::of(0..n), n),
        )
    })
}

/// What a roll-up counts, found the slow way: everything reachable down from
/// `root`, not through a dropped note.
fn counted(root: usize, parents: &[Option<usize>], nodes: &[Node]) -> Progress {
    let mut seen = vec![false; nodes.len()];
    seen[root] = true;
    let mut progress = Progress {
        done: nodes[root].tasks_done,
        total: nodes[root].tasks_total,
        child_notes: 0,
        tasks: nodes[root].tasks_total,
    };
    loop {
        let mut grew = false;
        for (child, parent) in parents.iter().enumerate() {
            let Some(parent) = *parent else { continue };
            if seen[child] || !seen[parent] || (parent != root && nodes[parent].dropped) {
                continue;
            }
            seen[child] = true;
            grew = true;
            if nodes[child].dropped {
                continue;
            }
            let n = nodes[child];
            progress.child_notes += 1;
            progress.total += 1 + n.tasks_total;
            progress.done += u32::from(n.done) + n.tasks_done;
            progress.tasks += n.tasks_total;
        }
        if !grew {
            return progress;
        }
    }
}

proptest! {
    #![proptest_config(config())]

    /// The roll-up ends on any graph of parents, and counts the notes below
    /// each one exactly once, as a plain search from it does.
    #[test]
    fn prop_rollup_ends_and_counts_each_note_once((nodes, parents) in gen_tree()) {
        let progress = rollup(&nodes, &parents);
        prop_assert_eq!(progress.len(), nodes.len());
        for (root, got) in progress.iter().enumerate() {
            prop_assert_eq!(*got, counted(root, &parents, &nodes), "root {}", root);
            prop_assert!(got.done <= got.total);
            prop_assert!((got.child_notes as usize) < nodes.len());
        }
    }

    /// A long chain is followed only so deep.
    #[test]
    fn prop_a_chain_is_followed_to_the_depth_cap(len in 2usize..90) {
        let nodes = vec![Node { tasks_done: 0, tasks_total: 0, done: false, dropped: false }; len];
        let parents: Vec<Option<usize>> = (0..len).map(|i| i.checked_sub(1)).collect();
        // Node `i` has its parent `i - 1`: node 0 is the top of the chain.
        let top = rollup(&nodes, &parents)[0];
        prop_assert_eq!(top.child_notes as usize, (len - 1).min(MAX_DEPTH));
    }

    /// Two notes are in one component exactly when each waits for the other,
    /// directly or through others.
    #[test]
    fn prop_components_are_mutual_reachability(
        edges in (1usize..8).prop_flat_map(|n| {
            prop::collection::vec(prop::collection::vec(0..n, 0..4), n)
        })
    ) {
        let n = edges.len();
        let mut reach = vec![vec![false; n]; n];
        for (v, list) in edges.iter().enumerate() {
            reach[v][v] = true;
            for &w in list {
                reach[v][w] = true;
            }
        }
        for k in 0..n {
            for i in 0..n {
                for j in 0..n {
                    if reach[i][k] && reach[k][j] {
                        reach[i][j] = true;
                    }
                }
            }
        }
        let comp = components(&edges);
        for i in 0..n {
            for j in 0..n {
                prop_assert_eq!(comp[i] == comp[j], reach[i][j] && reach[j][i]);
            }
        }
        // Every loop is a real one: each note waits for the next, the last
        // for the first, and all are in one component.
        let found = cycles(&edges, &comp);
        for path in &found {
            for (at, &v) in path.iter().enumerate() {
                let next = path[(at + 1) % path.len()];
                prop_assert!(edges[v].contains(&next));
                prop_assert_eq!(comp[v], comp[path[0]]);
            }
        }
        // One loop for each component that has one.
        let looped: HashSet<usize> = (0..n)
            .filter(|&v| edges[v].iter().any(|&w| comp[w] == comp[v]))
            .map(|v| comp[v])
            .collect();
        prop_assert_eq!(found.len(), looped.len());
    }

    /// A note's dates moved by any number of days and back are as they were,
    /// time and zone included; no other line of the note changes.
    #[test]
    fn prop_moving_dates_there_and_back_is_the_identity(
        days in -400i64..400,
        time in prop::option::of((0u32..24, 0u32..60)),
        start in 0i64..20_000,
    ) {
        let roles = resolve_roles(
            Some(&PlanSpec {
                start: Some("start".into()),
                end: Some("due".into()),
                ..PlanSpec::default()
            }),
            &[def("start", PropertyType::Date, &[]), def("due", PropertyType::DateTimeZone, &[])],
        );
        let from = Date::from_days(start);
        let due = match time {
            Some((h, m)) => format!("{}T{h:02}:{m:02} Europe/Paris", from.add_days(5).iso()),
            None => format!("{}T00:00 UTC", from.add_days(5).iso()),
        };
        let body = format!("---\nstart: {}\ndue: {due}\n---\nkeep me\n", from.iso());
        let moved = edited_body(&body, &roles, &DateEdit::Move(days));
        let back = match &moved {
            Some(moved) => edited_body(moved, &roles, &DateEdit::Move(-days)).unwrap(),
            None => {
                prop_assert_eq!(days, 0);
                body.clone()
            }
        };
        prop_assert_eq!(back, body);
    }
}
