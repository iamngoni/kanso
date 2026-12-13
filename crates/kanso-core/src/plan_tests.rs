use super::*;
use proptest::prelude::*;
use proptest::test_runner::{Config, RngAlgorithm, RngSeed};

fn def(key: &str, kind: PropertyType, options: &[&str]) -> PropertyDef {
    PropertyDef {
        key: key.into(),
        kind,
        options: options.iter().map(|o| (*o).to_owned()).collect(),
    }
}

fn projects() -> Vec<PropertyDef> {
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
        def("owner", PropertyType::Person, &[]),
    ]
}

fn full_spec() -> PlanSpec {
    PlanSpec {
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
    }
}

fn props(body: &str) -> Vec<(String, Value)> {
    properties::parse(body)
}

#[test]
fn the_contract_json_reads_back_and_writes_the_same() {
    let stored = json!({
        "start": "start", "end": "due", "priority": "priority",
        "blockedBy": "blocked-by", "parent": "parent", "milestone": "milestone",
        "done": {"key": "stage", "values": ["Done"]}
    });
    assert_eq!(parse(&stored), Ok(full_spec()));
    assert_eq!(to_json(&full_spec()), stored);
    assert_eq!(to_json(&PlanSpec::default()), json!({}));
}

#[test]
fn parse_skips_what_it_cannot_read() {
    assert_eq!(parse(&json!([1])), Err(PlanError::NotAnObject));
    let spec = parse(&json!({
        "start": 4, "end": "  ", "priority": " p ", "future": true,
        "done": {"key": "stage", "values": [" Done ", "Done", "", 3]}
    }))
    .unwrap();
    assert_eq!(spec.start, None);
    assert_eq!(spec.end, None);
    assert_eq!(spec.priority.as_deref(), Some("p"));
    assert_eq!(spec.done.unwrap().values, ["Done"]);
    assert_eq!(
        parse(&json!({"done": {"values": ["x"]}})).unwrap().done,
        None
    );
    assert_eq!(from_field(None), None);
    assert_eq!(from_field(Some(&json!("x"))), None);
}

#[test]
fn a_key_must_name_a_property_of_a_fitting_type() {
    let defs = projects();
    assert_eq!(validate(&full_spec(), &defs), Ok(()));
    let wrong = PlanSpec {
        end: Some("owner".into()),
        ..PlanSpec::default()
    };
    assert_eq!(
        validate(&wrong, &defs).unwrap_err().to_string(),
        "The property 'owner' can't be the End: it isn't a date."
    );
    let unknown = PlanSpec {
        start: Some("begin".into()),
        ..PlanSpec::default()
    };
    assert_eq!(
        validate(&unknown, &defs).unwrap_err().to_string(),
        "The property 'begin' can't be the Start: this notebook has no such property."
    );
    let not_select = PlanSpec {
        priority: Some("start".into()),
        ..PlanSpec::default()
    };
    assert!(matches!(
        validate(&not_select, &defs),
        Err(PlanError::WrongType {
            role: Role::Priority,
            ..
        })
    ));
    let bad_done = PlanSpec {
        done: Some(DoneRule {
            key: "stage".into(),
            values: vec!["Shipped".into()],
        }),
        ..PlanSpec::default()
    };
    assert_eq!(
        validate(&bad_done, &defs).unwrap_err().to_string(),
        "'Shipped' isn't one of the options of 'stage'."
    );
    // Keys match whatever their case.
    let upper = PlanSpec {
        end: Some("DUE".into()),
        ..PlanSpec::default()
    };
    assert_eq!(validate(&upper, &defs), Ok(()));
}

#[test]
fn with_no_plan_fields_the_usual_names_are_used() {
    let roles = resolve(None, &projects());
    assert_eq!(roles.start.unwrap().key, "start");
    assert_eq!(roles.end.unwrap().key, "due");
    assert_eq!(roles.priority.unwrap().key, "priority");
    assert_eq!(roles.blocked_by.unwrap().key, "blocked-by");
    assert_eq!(roles.parent.unwrap().key, "parent");
    assert_eq!(roles.milestone.unwrap().key, "milestone");
    assert_eq!(roles.done, None);
    // A usual name of the wrong type is not used.
    let defs = vec![def("due", PropertyType::Text, &[])];
    assert!(!resolve(None, &defs).any());
    assert!(!resolve(None, &[]).any());
}

#[test]
fn plan_fields_name_only_the_roles_they_set_and_drop_what_went_missing() {
    let spec = PlanSpec {
        end: Some("publish".into()),
        start: Some("start".into()),
        done: Some(DoneRule {
            key: "stage".into(),
            values: vec!["Done".into(), "Gone".into()],
        }),
        ..PlanSpec::default()
    };
    let mut defs = projects();
    defs.push(def("publish", PropertyType::DateTime, &[]));
    let roles = resolve(Some(&spec), &defs);
    assert_eq!(roles.end.unwrap().key, "publish");
    assert_eq!(roles.start.unwrap().key, "start");
    // The unset roles stay unset though a property has the usual name.
    assert_eq!(roles.priority, None);
    assert_eq!(roles.done.unwrap().values, ["Done"]);
    // A role whose property was retyped is unset.
    let retyped = vec![def("publish", PropertyType::Number, &[])];
    assert_eq!(resolve(Some(&spec), &retyped).end, None);
}

#[test]
fn links_come_from_text_or_list_values() {
    let note = "---\nblocked-by: [\"[[API contract]]\", \"[[ Design review |the review]]\", \"[[api  CONTRACT]]\", plain]\nparent: \"[[Launch plan#Goals]]\"\ncount: 3\n---\n";
    let p = props(note);
    let get = |k| properties::get(&p, k).unwrap();
    assert_eq!(
        link_targets(get("blocked-by")),
        ["API contract", "Design review"]
    );
    assert_eq!(link_targets(get("parent")), ["Launch plan"]);
    assert!(link_targets(get("count")).is_empty());
    assert!(link_targets(&Value::Raw("[[x]]".into())).is_empty());
    let many = Value::List(
        (0..300)
            .map(|n| Value::Text(format!("[[Note {n}]]")))
            .collect(),
    );
    assert_eq!(link_targets(&many).len(), MAX_LINK_TARGETS);
}

#[test]
fn done_is_completed_or_a_done_value() {
    let roles = resolve(Some(&full_spec()), &projects());
    let stage = |v: &str| props(&format!("---\nstage: {v}\n---\n"));
    assert!(is_done(NoteStatus::Completed, &stage("Planned"), &roles));
    assert!(is_done(NoteStatus::Active, &stage("Done"), &roles));
    assert!(is_done(NoteStatus::None, &stage("done"), &roles));
    assert!(!is_done(NoteStatus::Active, &stage("Review"), &roles));
    assert!(!is_done(NoteStatus::Active, &[], &roles));
    let none = resolve(None, &projects());
    assert!(!is_done(NoteStatus::Active, &stage("Done"), &none));
    assert!(is_done(NoteStatus::Completed, &[], &none));
    assert!(is_milestone(&props("---\nmilestone: true\n---\n"), &none));
    assert!(!is_milestone(&props("---\nmilestone: no\n---\n"), &none));
}

#[test]
fn the_priority_token_stands_alone_between_spaces() {
    let at = |t: &str| priority_token(t).map(|(r, p)| (t[r].to_owned(), p));
    assert_eq!(
        at("Ship the beta !high @2026-12-20"),
        Some(("!high".into(), Priority::High))
    );
    assert_eq!(at("!LOW first"), Some(("!LOW".into(), Priority::Low)));
    assert_eq!(
        at("end !Medium"),
        Some(("!Medium".into(), Priority::Medium))
    );
    assert_eq!(at("a\t!low\tb"), Some(("!low".into(), Priority::Low)));
    assert_eq!(at("not!high"), None);
    assert_eq!(at("!higher"), None);
    assert_eq!(at("!high,"), None);
    assert_eq!(at("(!high)"), None);
    assert_eq!(at("high"), None);
    // The first one counts.
    assert_eq!(at("!low then !high").unwrap().1, Priority::Low);
}

#[test]
fn a_task_carries_its_priority() {
    let items = crate::tasks::task_items("- [ ] Ship !high @2026-12-20\n- [x] Plain\n");
    assert_eq!(items[0].priority, Some(Priority::High));
    assert_eq!(items[0].due.as_deref(), Some("2026-12-20"));
    assert_eq!(items[1].priority, None);
}

#[test]
fn stripping_and_adding_the_token() {
    assert_eq!(strip_priority("Ship !high @2026-12-20"), "Ship @2026-12-20");
    assert_eq!(strip_priority("!low first"), "first");
    assert_eq!(strip_priority("last !low"), "last");
    assert_eq!(strip_priority("no token"), "no token");
    assert_eq!(with_priority("Ship it", Priority::High), "Ship it !high");
    assert_eq!(
        with_priority("Ship !low it", Priority::Medium),
        "Ship !medium it"
    );
    assert_eq!(with_priority("", Priority::Low), "!low");
    assert_eq!(Priority::parse("!High"), Some(Priority::High));
    assert_eq!(Priority::parse("urgent"), None);
    assert_eq!(
        Priority::from_rank(Priority::Medium.rank().into()),
        Some(Priority::Medium)
    );
}

// MARK: Properties

fn config() -> Config {
    Config {
        cases: 512,
        rng_seed: RngSeed::Fixed(0x0070_6c61_6e31),
        rng_algorithm: RngAlgorithm::ChaCha,
        failure_persistence: None,
        ..Config::default()
    }
}

fn gen_key() -> impl Strategy<Value = Option<String>> {
    prop::option::of("[a-z][a-z0-9-]{0,8}[a-z0-9]")
}

fn gen_spec() -> impl Strategy<Value = PlanSpec> {
    (
        (gen_key(), gen_key(), gen_key()),
        (gen_key(), gen_key(), gen_key()),
        prop::option::of((
            "[a-z][a-z0-9-]{0,8}[a-z0-9]",
            prop::collection::btree_set("[A-Za-z][A-Za-z ]{0,6}[A-Za-z]", 0..5),
        )),
    )
        .prop_map(
            |((start, end, priority), (blocked_by, parent, milestone), done)| PlanSpec {
                start,
                end,
                priority,
                blocked_by,
                parent,
                milestone,
                done: done.map(|(key, values)| DoneRule {
                    key,
                    values: values.into_iter().collect(),
                }),
            },
        )
}

/// Words that cannot be read as a priority token.
fn gen_words() -> impl Strategy<Value = Vec<String>> {
    prop::collection::vec("[a-zA-Z0-9@!.,-]{1,8}", 0..6).prop_map(|words| {
        words
            .into_iter()
            .filter(|w| {
                Priority::ALL
                    .iter()
                    .all(|p| !p.token().eq_ignore_ascii_case(w))
            })
            .collect()
    })
}

fn gen_priority() -> impl Strategy<Value = Priority> {
    prop::sample::select(Priority::ALL.to_vec())
}

proptest! {
    #![proptest_config(config())]

    /// Round trip: whatever plan fields are written read back the same.
    #[test]
    fn prop_plan_spec_round_trips(spec in gen_spec()) {
        prop_assert_eq!(parse(&to_json(&spec)), Ok(spec.clone()));
        prop_assert_eq!(from_field(to_field(Some(&spec)).as_ref()), Some(spec));
    }

    /// The token is found wherever it stands among the words, with the
    /// priority written in any case, and stripping gives the words back.
    #[test]
    fn prop_token_is_found_anywhere_and_stripped(
        words in gen_words(),
        at in 0usize..8,
        priority in gen_priority(),
        upper: bool,
    ) {
        let at = at.min(words.len());
        let token = if upper { priority.token().to_uppercase() } else { priority.token().to_owned() };
        let mut all = words.clone();
        all.insert(at, token.clone());
        let text = all.join(" ");
        let (range, found) = priority_token(&text).unwrap();
        prop_assert_eq!(found, priority);
        prop_assert_eq!(&text[range], token.as_str());
        prop_assert_eq!(strip_priority(&text), words.join(" "));
        prop_assert_eq!(priority_token(&strip_priority(&text)), None);
    }

    /// Text with no token has no priority and is not changed by stripping;
    /// adding a token and reading it back gives the priority.
    #[test]
    fn prop_without_a_token_nothing_changes(words in gen_words(), priority in gen_priority()) {
        let text = words.join(" ");
        prop_assert_eq!(priority_token(&text), None);
        prop_assert_eq!(strip_priority(&text), text.clone());
        let tagged = with_priority(&text, priority);
        prop_assert_eq!(priority_token(&tagged).map(|(_, p)| p), Some(priority));
        prop_assert_eq!(strip_priority(&tagged), text);
    }

    /// Reading any text for a priority never panics, and a found range is a
    /// word on its own.
    #[test]
    fn prop_any_text_reads_without_panic(text in "\\PC{0,40}") {
        if let Some((range, _)) = priority_token(&text) {
            let before = text[..range.start].chars().next_back();
            let after = text[range.end..].chars().next();
            prop_assert!(before.is_none_or(char::is_whitespace));
            prop_assert!(after.is_none_or(char::is_whitespace));
        }
        let _ = strip_priority(&text);
    }
}
