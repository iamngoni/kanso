//! The Projects starter: a notebook with the plan properties, a stage board,
//! plan fields, five keyed templates and five dated sample notes that make a
//! plan with a blocked item, a parent and a milestone. CI pins the seed with
//! `PROPTEST_RNG_SEED`.

use chrono::{Duration, NaiveDate};
use kanso_core::DocType;
use kanso_core::dates::Date;
use kanso_core::plan::{self, DoneRule, PlanSpec};
use kanso_core::properties;
use kanso_core::schema::PropertyType;
use kanso_engine::board::{Lane, grouped_board, property_board};
use kanso_engine::plan::{DepTarget, PlanQuery, plan as read_plan, summary};
use kanso_engine::presets::{NotebookKind, PROJECT_STAGES, create_notebook_at};
use kanso_store::{NoteSummary, Origin, Store};
use proptest::prelude::*;
use proptest::test_runner::FileFailurePersistence;

fn store() -> (tempfile::TempDir, Store) {
    let dir = tempfile::tempdir().unwrap();
    let store = Store::open(dir.path().join("kanso.db")).unwrap();
    (dir, store)
}

fn at(date: NaiveDate) -> chrono::NaiveDateTime {
    date.and_hms_opt(9, 30, 0).unwrap()
}

fn make(store: &Store, date: NaiveDate) -> kanso_engine::presets::CreatedNotebook {
    create_notebook_at(
        store,
        "Work",
        None,
        NotebookKind::Projects,
        Origin::Ui,
        at(date),
    )
    .unwrap()
}

fn query(book: &str) -> PlanQuery {
    PlanQuery {
        books: vec![book.to_owned()],
        include_children: false,
        scope: None,
    }
}

fn config() -> ProptestConfig {
    // The seed comes from PROPTEST_RNG_SEED.
    ProptestConfig {
        cases: 16,
        failure_persistence: Some(Box::new(FileFailurePersistence::Off)),
        ..ProptestConfig::default()
    }
}

#[test]
fn the_catalogue_describes_projects() {
    let kind = NotebookKind::Projects;
    assert_eq!(kind.key(), "projects");
    assert_eq!(kind.label(), "Projects");
    assert_eq!(kind.icon(), "folder-kanban");
    assert_eq!(
        kind.description(),
        "Work on a board and a timeline, with priorities, dates, owners and what blocks what."
    );
    assert_eq!(NotebookKind::ALL.last(), Some(&kind));
    assert!(kind.makes_notes());
    assert!(
        kind.starter(NaiveDate::from_ymd_opt(2026, 12, 1).unwrap())
            .is_none()
    );
}

#[test]
fn a_projects_notebook_has_its_properties_board_plan_and_templates() {
    let (_dir, store) = store();
    let made = make(&store, NaiveDate::from_ymd_opt(2026, 12, 1).unwrap());
    let book = store.get_api(&made.book_id, None, false).unwrap();
    assert_eq!(book["kansoIcon"], "folder-kanban");

    let defs = store.notebook_properties(&made.book_id).unwrap();
    let shape: Vec<(&str, PropertyType)> = defs.iter().map(|d| (d.key.as_str(), d.kind)).collect();
    assert_eq!(
        shape,
        [
            ("stage", PropertyType::Select),
            ("priority", PropertyType::Select),
            ("start", PropertyType::Date),
            ("due", PropertyType::Date),
            ("blocked-by", PropertyType::List),
            ("parent", PropertyType::Text),
            ("milestone", PropertyType::Bool),
            ("owner", PropertyType::Person),
        ]
    );
    assert_eq!(defs[0].options, PROJECT_STAGES);
    assert_eq!(defs[1].options, ["High", "Medium", "Low"]);

    let board = store.notebook_board(&made.book_id).unwrap().unwrap();
    assert_eq!(board.by, "stage");
    assert_eq!(board.lanes, PROJECT_STAGES);
    assert!(board.show_unset);

    assert_eq!(
        store.notebook_plan(&made.book_id).unwrap(),
        Some(PlanSpec {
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
        })
    );
    // The saved fields fit the saved properties.
    let spec = store.notebook_plan(&made.book_id).unwrap().unwrap();
    assert_eq!(plan::validate(&spec, &defs), Ok(()));

    let titles: Vec<String> = made
        .template_ids
        .iter()
        .map(|id| store.note(id).unwrap().unwrap().title)
        .collect();
    assert_eq!(
        titles,
        [
            "Project brief",
            "Work item",
            "Milestone",
            "Weekly review",
            "Retro"
        ]
    );
    let keys: Vec<String> = made
        .template_ids
        .iter()
        .map(|id| {
            store.get_api(id, None, false).unwrap()["kansoStarterTemplate"]
                .as_str()
                .unwrap()
                .to_owned()
        })
        .collect();
    assert_eq!(
        keys,
        [
            "projects/project-brief",
            "projects/work-item",
            "projects/milestone",
            "projects/weekly-review",
            "projects/retro"
        ]
    );
    let template = |ix: usize| store.note(&made.template_ids[ix]).unwrap().unwrap().body;
    assert!(template(2).contains("milestone: true"));
    for heading in ["Goal", "Scope", "Out of scope", "Risks", "Milestones"] {
        assert!(template(0).contains(&format!("## {heading}")), "{heading}");
    }
    for heading in ["Context", "Acceptance criteria", "Tasks"] {
        assert!(template(1).contains(&format!("## {heading}")), "{heading}");
    }
    assert!(template(3).contains("```query\nfrom: has:due"));
    assert!(template(3).contains("sort: due"));
    for heading in ["Went well", "Didn't", "Change next time"] {
        assert!(template(4).contains(&format!("## {heading}")), "{heading}");
    }
    // The notebook names them, so they are listed first inside it.
    assert_eq!(
        store.notebook_templates(&made.book_id).unwrap(),
        made.template_ids
    );
    // A second Projects notebook reuses the five.
    let again = make(&store, NaiveDate::from_ymd_opt(2026, 12, 2).unwrap());
    assert_eq!(again.template_ids, made.template_ids);
}

#[test]
fn the_sample_notes_are_dated_from_the_day_it_is_made() {
    let (_dir, store) = store();
    let today = NaiveDate::from_ymd_opt(2026, 12, 1).unwrap();
    let made = make(&store, today);
    assert_eq!(made.note_ids.len(), 5);
    let read = |id: &str| {
        let note = store.note(id).unwrap().unwrap();
        (note.title.clone(), properties::parse(&note.body))
    };
    let value = |props: &[(String, properties::Value)], key: &str| {
        properties::get(props, key).map(properties::Value::text)
    };
    let day = |n: i64| (today + Duration::days(n)).format("%Y-%m-%d").to_string();
    type Row<'a> = (&'a str, &'a str, [(&'a str, Option<String>); 4]);
    let expect: [Row; 5] = [
        (
            "Launch plan",
            "Planned",
            [
                ("start", Some(day(0))),
                ("due", Some(day(28))),
                ("priority", None),
                ("parent", None),
            ],
        ),
        (
            "Design review",
            "In progress",
            [
                ("start", Some(day(0))),
                ("due", Some(day(5))),
                ("priority", Some("High".into())),
                ("parent", Some("[[Launch plan]]".into())),
            ],
        ),
        (
            "Build the beta",
            "Planned",
            [
                ("start", Some(day(6))),
                ("due", Some(day(20))),
                ("priority", Some("High".into())),
                ("parent", Some("[[Launch plan]]".into())),
            ],
        ),
        (
            "Write release notes",
            "Backlog",
            [
                ("start", None),
                ("due", None),
                ("priority", Some("Low".into())),
                ("parent", Some("[[Launch plan]]".into())),
            ],
        ),
        (
            "Beta",
            "Backlog",
            [
                ("start", None),
                ("due", Some(day(21))),
                ("priority", None),
                ("parent", Some("[[Launch plan]]".into())),
            ],
        ),
    ];
    for (id, (title, stage, props)) in made.note_ids.iter().zip(expect) {
        let (got_title, parsed) = read(id);
        assert_eq!(got_title, title);
        assert_eq!(value(&parsed, "stage").as_deref(), Some(stage), "{title}");
        for (key, want) in props {
            let got = value(&parsed, key).filter(|v| !v.is_empty());
            assert_eq!(got, want, "{title}: {key}");
        }
    }
    let beta = read(&made.note_ids[4]).1;
    assert_eq!(
        properties::get(&beta, "milestone"),
        Some(&properties::Value::Bool(true))
    );
    let build = read(&made.note_ids[2]).1;
    assert_eq!(
        plan::link_targets(properties::get(&build, "blocked-by").unwrap()),
        ["Design review"]
    );
    // No template variable is left behind.
    for id in &made.note_ids {
        assert!(!store.note(id).unwrap().unwrap().body.contains("{{"));
    }
}

#[test]
fn the_sample_notes_make_a_plan() {
    let (_dir, store) = store();
    let today = NaiveDate::from_ymd_opt(2026, 12, 1).unwrap();
    let made = make(&store, today);
    let plan = read_plan(&store, &query(&made.book_id)).unwrap();
    assert_eq!(plan.items.len(), 5);
    assert!(plan.cycles.is_empty() && !plan.truncated);
    let by_title = |t: &str| plan.items.iter().find(|i| i.title == t).unwrap();

    let build = by_title("Build the beta");
    assert!(build.blocked);
    assert_eq!(build.blocked_by[0].title, "Design review");
    assert!(matches!(&build.blocked_by[0].target, DepTarget::Note(_)));
    assert_eq!(
        by_title("Design review").blocking,
        std::slice::from_ref(&build.note_id)
    );

    let launch = by_title("Launch plan");
    assert_eq!(launch.progress.child_notes, 4);
    // Its own task and four children, and the first step of three of them.
    assert_eq!(
        (launch.progress.done, launch.progress.total),
        (0, 1 + 4 + 3)
    );
    for child in [
        "Design review",
        "Build the beta",
        "Write release notes",
        "Beta",
    ] {
        assert_eq!(
            by_title(child).parent.as_ref(),
            Some(&launch.note_id),
            "{child}"
        );
    }
    assert!(by_title("Beta").milestone);
    assert_eq!(by_title("Design review").priority, Some((0, "High".into())));

    let line = summary(&plan, Date::new(2026, 12, 1).unwrap());
    assert_eq!(
        line.text.as_deref(),
        Some("0 of 5 done · 1 blocked · next milestone Beta in 21 days")
    );
}

#[test]
fn the_board_has_five_lanes_with_the_done_lane_marked() {
    let (_dir, store) = store();
    let made = make(&store, NaiveDate::from_ymd_opt(2026, 12, 1).unwrap());
    let group = property_board(&store, &made.book_id).unwrap().unwrap();
    assert_eq!(group.done_lanes, ["Done"]);
    let notes: Vec<NoteSummary> = store
        .notes_in_books(std::slice::from_ref(&made.book_id))
        .unwrap()
        .into_iter()
        .map(|n| NoteSummary {
            id: n.id,
            rev: String::new(),
            title: n.title,
            snippet: String::new(),
            book_id: n.book_id,
            status: n.status,
            tags: Vec::new(),
            pinned: false,
            updated_at: 0,
            created_at: 0,
            tasks_done: 0,
            tasks_total: 0,
            locked: false,
            canvas: false,
        })
        .collect();
    let board = grouped_board(&store, group, notes).unwrap();
    let lanes: Vec<Lane> = board.columns().into_iter().map(|(l, _)| l).collect();
    let mut want: Vec<Lane> = PROJECT_STAGES
        .iter()
        .map(|s| Lane::Value((*s).into()))
        .collect();
    want.push(Lane::Unset);
    assert_eq!(lanes, want);
    let cards_in = |stage: &str| {
        board
            .columns()
            .into_iter()
            .find(|(l, _)| *l == Lane::Value(stage.into()))
            .unwrap()
            .1
            .len()
    };
    assert_eq!(
        (
            cards_in("Backlog"),
            cards_in("Planned"),
            cards_in("In progress")
        ),
        (2, 2, 1)
    );
}

#[test]
fn a_blank_name_is_refused_and_nothing_is_made() {
    let (_dir, store) = store();
    let today = NaiveDate::from_ymd_opt(2026, 12, 1).unwrap();
    assert!(
        create_notebook_at(
            &store,
            "  ",
            None,
            NotebookKind::Projects,
            Origin::Ui,
            at(today)
        )
        .is_err()
    );
    assert!(store.list_api(DocType::Book, None, 0).unwrap().is_empty());
}

proptest! {
    #![proptest_config(config())]

    /// Whatever day it is made, the sample dates are that day plus the same
    /// offsets, and every start comes on or before its due date.
    #[test]
    fn prop_the_sample_dates_follow_the_day(days in 0i64..60_000) {
        let today = NaiveDate::from_ymd_opt(1970, 1, 1).unwrap() + Duration::days(days);
        let (_dir, store) = store();
        let made = make(&store, today);
        let plan = read_plan(&store, &query(&made.book_id)).unwrap();
        let base = Date::new(
            chrono::Datelike::year(&today),
            chrono::Datelike::month(&today),
            chrono::Datelike::day(&today),
        ).unwrap();
        let by_title = |t: &str| plan.items.iter().find(|i| i.title == t).unwrap();
        prop_assert_eq!(by_title("Launch plan").start.as_ref().unwrap().date, base);
        prop_assert_eq!(by_title("Launch plan").end.as_ref().unwrap().date, base.add_days(28));
        prop_assert_eq!(by_title("Beta").end.as_ref().unwrap().date, base.add_days(21));
        for item in &plan.items {
            if let (Some(start), Some(end)) = (&item.start, &item.end) {
                prop_assert!(start.date <= end.date, "{}", item.title);
            }
        }
        prop_assert!(by_title("Build the beta").blocked);
    }
}
