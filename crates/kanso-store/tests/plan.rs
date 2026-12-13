//! Plan fields and task priority in the store: the derived priority column
//! and its rebuild, `set_plan` in one revision, and a preset that carries
//! plan fields. CI pins the seed with `PROPTEST_RNG_SEED`.

use kanso_core::DocType;
use kanso_core::plan::{DoneRule, PlanSpec, Priority};
use kanso_core::schema::{PropertyDef, PropertyType};
use kanso_store::{DERIVED_VERSION_KEY, NotebookPreset, Origin, Put, Store, StoreError, TaskQuery};
use serde_json::json;

fn temp_store() -> (tempfile::TempDir, Store) {
    let dir = tempfile::tempdir().unwrap();
    let store = Store::open(dir.path().join("kanso.db")).unwrap();
    (dir, store)
}

fn book(store: &Store) -> String {
    store
        .put(
            DocType::Book,
            json!({"_id": "book:p", "name": "Projects"}),
            Put::Upsert,
            Origin::Ui,
        )
        .unwrap()
        .id
}

fn note(store: &Store, id: &str, body: &str, book: &str) {
    let mut doc = json!({"_id": id, "title": id, "body": body, "bookId": book, "updatedAt": 1000});
    if let Some(current) = store.get(id).unwrap() {
        doc["_rev"] = json!(current.rev);
    }
    store
        .put(DocType::Note, doc, Put::Upsert, Origin::Ui)
        .unwrap();
}

/// How many writes the notebook has had: its revision's generation.
fn writes(store: &Store, id: &str) -> u64 {
    let rev = store.get(id).unwrap().unwrap().rev.to_string();
    rev.split('-').next().unwrap().parse().unwrap()
}

fn def(key: &str, kind: PropertyType, options: &[&str]) -> PropertyDef {
    PropertyDef {
        key: key.into(),
        kind,
        options: options.iter().map(|o| (*o).to_owned()).collect(),
    }
}

fn spec() -> PlanSpec {
    PlanSpec {
        start: Some("start".into()),
        end: Some("due".into()),
        done: Some(DoneRule {
            key: "stage".into(),
            values: vec!["Done".into()],
        }),
        ..PlanSpec::default()
    }
}

fn props() -> Vec<PropertyDef> {
    vec![
        def("stage", PropertyType::Select, &["Todo", "Done"]),
        def("start", PropertyType::Date, &[]),
        def("due", PropertyType::Date, &[]),
    ]
}

const BODY: &str =
    "- [ ] Ship !high @2026-12-20\n- [ ] Tidy !LOW\n- [ ] Plain\n- [x] Old !medium\n";

#[test]
fn tasks_carry_and_filter_by_priority() {
    let (_dir, store) = temp_store();
    let b = book(&store);
    note(&store, "note:a", BODY, &b);
    let rows = store
        .tasks(&TaskQuery {
            include_done: true,
            ..Default::default()
        })
        .unwrap();
    let by_text = |needle: &str| rows.iter().find(|r| r.text.contains(needle)).unwrap();
    assert_eq!(by_text("Ship").priority, Some(Priority::High));
    assert_eq!(by_text("Tidy").priority, Some(Priority::Low));
    assert_eq!(by_text("Plain").priority, None);
    assert_eq!(by_text("Old").priority, Some(Priority::Medium));
    for (priority, expected) in [
        (Priority::High, vec!["Ship !high @2026-12-20"]),
        (Priority::Low, vec!["Tidy !LOW"]),
    ] {
        let rows = store
            .tasks(&TaskQuery {
                priority: Some(priority),
                ..Default::default()
            })
            .unwrap();
        let texts: Vec<&str> = rows.iter().map(|r| r.text.as_str()).collect();
        assert_eq!(texts, expected);
    }
    // Done tasks only show when asked for, as before.
    let medium = |include_done| {
        store
            .tasks(&TaskQuery {
                priority: Some(Priority::Medium),
                include_done,
                ..Default::default()
            })
            .unwrap()
            .len()
    };
    assert_eq!((medium(false), medium(true)), (0, 1));
    // Editing the words changes the priority.
    note(&store, "note:a", "- [ ] Ship !low\n", &b);
    let rows = store.tasks(&TaskQuery::default()).unwrap();
    assert_eq!(rows[0].priority, Some(Priority::Low));
}

#[test]
fn an_older_library_gets_its_priorities_back_when_it_opens() {
    let dir = tempfile::tempdir().unwrap();
    let path = dir.path().join("kanso.db");
    {
        let store = Store::open(&path).unwrap();
        let b = book(&store);
        note(&store, "note:a", BODY, &b);
        store.set_meta(DERIVED_VERSION_KEY, "10").unwrap();
    }
    {
        // What a build before priorities left: the column empty.
        let conn = rusqlite::Connection::open(&path).unwrap();
        conn.execute("UPDATE note_tasks SET priority = NULL", [])
            .unwrap();
    }
    let store = Store::open(&path).unwrap();
    let rows = store
        .tasks(&TaskQuery {
            priority: Some(Priority::High),
            ..Default::default()
        })
        .unwrap();
    assert_eq!(rows.len(), 1);
    assert_eq!(rows[0].priority, Some(Priority::High));
}

#[test]
fn plan_fields_and_their_new_properties_are_saved_in_one_revision() {
    let (_dir, store) = temp_store();
    let b = book(&store);
    store
        .set_notebook_properties(
            &b,
            &[def("stage", PropertyType::Select, &["Todo", "Done"])],
            Origin::Ui,
        )
        .unwrap();
    assert_eq!(store.notebook_plan(&b).unwrap(), None);
    let before = writes(&store, &b);
    store
        .set_plan(
            &b,
            Some(&spec()),
            vec![
                def("start", PropertyType::Date, &[]),
                def("due", PropertyType::Date, &[]),
                // Already there: left as it is.
                def("Stage", PropertyType::Text, &[]),
            ],
            Origin::Ui,
        )
        .unwrap();
    assert_eq!(writes(&store, &b), before + 1);
    assert_eq!(store.notebook_plan(&b).unwrap(), Some(spec()));
    assert_eq!(store.notebook_properties(&b).unwrap(), props());
    // Clearing the fields keeps the properties.
    store.set_plan(&b, None, Vec::new(), Origin::Ui).unwrap();
    assert_eq!(store.notebook_plan(&b).unwrap(), None);
    assert_eq!(store.notebook_properties(&b).unwrap(), props());
}

#[test]
fn plan_fields_that_do_not_fit_write_nothing() {
    let (_dir, store) = temp_store();
    let b = book(&store);
    store
        .set_notebook_properties(&b, &props(), Origin::Ui)
        .unwrap();
    let revisions = writes(&store, &b);
    let wrong = PlanSpec {
        end: Some("stage".into()),
        ..PlanSpec::default()
    };
    let err = store
        .set_plan(
            &b,
            Some(&wrong),
            vec![def("extra", PropertyType::Text, &[])],
            Origin::Ui,
        )
        .unwrap_err();
    assert!(
        matches!(&err, StoreError::Invalid(m) if m == "The property 'stage' can't be the End: it isn't a date."),
        "{err:?}"
    );
    let missing = PlanSpec {
        parent: Some("up".into()),
        ..PlanSpec::default()
    };
    assert!(
        store
            .set_plan(&b, Some(&missing), Vec::new(), Origin::Ui)
            .is_err()
    );
    // The new property is not left behind, and nothing was written.
    assert_eq!(store.notebook_properties(&b).unwrap(), props());
    assert_eq!(store.notebook_plan(&b).unwrap(), None);
    assert_eq!(writes(&store, &b), revisions);
    assert!(matches!(
        store.set_plan("book:none", None, Vec::new(), Origin::Ui),
        Err(StoreError::NotFound)
    ));
}

#[test]
fn a_preset_writes_its_plan_fields_with_the_notebook() {
    let (_dir, store) = temp_store();
    let mut preset = NotebookPreset::named("Work", None);
    preset.properties = props();
    preset.plan = Some(spec());
    let made = store.create_notebook_preset(&preset, Origin::Ui).unwrap();
    assert_eq!(store.notebook_plan(&made.book_id).unwrap(), Some(spec()));
    // Plan fields that name a property the preset lacks are refused whole.
    let mut bad = NotebookPreset::named("Bad", None);
    bad.plan = Some(spec());
    assert!(store.create_notebook_preset(&bad, Origin::Ui).is_err());
    // Only the first made a notebook, and the Templates notebook it needed.
    let names: Vec<String> = store
        .list_api(DocType::Book, None, 0)
        .unwrap()
        .iter()
        .map(|b| b["name"].as_str().unwrap().to_owned())
        .collect();
    assert!(names.contains(&"Work".to_owned()) && !names.contains(&"Bad".to_owned()));
}
