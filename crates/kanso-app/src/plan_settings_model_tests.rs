use proptest::prelude::*;
use proptest::test_runner::{Config, RngAlgorithm, RngSeed};

use super::*;

fn def(key: &str, kind: PropertyType, options: &[&str]) -> PropertyDef {
    PropertyDef {
        key: key.into(),
        kind,
        options: options.iter().map(|o| (*o).to_owned()).collect(),
    }
}

fn config() -> Config {
    Config {
        cases: 256,
        rng_seed: RngSeed::Fixed(0x0000_7073_6574),
        rng_algorithm: RngAlgorithm::ChaCha,
        failure_persistence: None,
        ..Config::default()
    }
}

#[test]
fn a_notebook_without_plan_fields_opens_on_the_usual_names_that_fit() {
    let defs = [
        def("due", PropertyType::Date, &[]),
        def("priority", PropertyType::Select, &["High", "Low"]),
        // The usual name, but not a date: not used.
        def("start", PropertyType::Text, &[]),
    ];
    let draft = PlanDraft::open(None, &defs);
    assert_eq!(draft.key(Role::End), Some("due"));
    assert_eq!(draft.key(Role::Priority), Some("priority"));
    assert_eq!(draft.key(Role::Start), None);
    assert_eq!(draft.key(Role::Done), None);
}

#[test]
fn a_role_whose_property_is_gone_is_missing_and_cannot_be_saved() {
    let spec = PlanSpec {
        end: Some("deadline".into()),
        ..PlanSpec::default()
    };
    let defs = [def("due", PropertyType::Date, &[])];
    let draft = PlanDraft::open(Some(&spec), &defs);
    assert!(draft.is_missing(Role::End, &defs));
    let choices = draft.choices(Role::End, &defs);
    assert_eq!(
        choices,
        [
            Choice {
                key: "due".into(),
                missing: false
            },
            Choice {
                key: "deadline".into(),
                missing: true
            }
        ]
    );
    assert_eq!(
        draft.check(&defs).unwrap_err(),
        "The property 'deadline' can't be the End: this notebook has no such property."
    );
}

#[test]
fn a_picker_lists_only_properties_of_a_fitting_type() {
    let defs = [
        def("due", PropertyType::Date, &[]),
        def("when", PropertyType::DateTime, &[]),
        def("note", PropertyType::Text, &[]),
        def("stage", PropertyType::Select, &["Todo", "Done"]),
    ];
    let draft = PlanDraft::open(None, &defs);
    let keys = |role| -> Vec<String> {
        draft
            .choices(role, &defs)
            .into_iter()
            .map(|c| c.key)
            .collect()
    };
    assert_eq!(keys(Role::End), ["due", "when"]);
    assert_eq!(keys(Role::Priority), ["stage"]);
    assert_eq!(keys(Role::Done), ["stage"]);
    assert_eq!(keys(Role::Parent), ["note"]);
    assert!(keys(Role::Milestone).is_empty());
}

#[test]
fn a_new_property_has_the_usual_key_and_type_and_is_made_once() {
    let defs: [PropertyDef; 0] = [];
    let mut draft = PlanDraft::open(None, &defs);
    draft.make_new(Role::Priority, &defs).unwrap();
    assert_eq!(draft.key(Role::Priority), Some("priority"));
    assert_eq!(
        draft.new_props,
        [def(
            "priority",
            PropertyType::Select,
            &["High", "Medium", "Low"]
        )]
    );
    draft.make_new(Role::Priority, &defs).unwrap();
    assert_eq!(draft.new_props.len(), 1);
    assert!(draft.check(&defs).is_ok());
    // Choosing another leaves the made property out of the save.
    draft.set(Role::Priority, None);
    assert!(draft.new_props.is_empty());
}

#[test]
fn a_new_property_is_refused_where_the_usual_name_is_taken_by_the_wrong_type() {
    let defs = [def("due", PropertyType::Text, &[])];
    let mut draft = PlanDraft::open(None, &defs);
    let err = draft.make_new(Role::End, &defs).unwrap_err();
    assert_eq!(
        err,
        "This notebook has a property called 'due' already, and it can't be the End."
    );
    assert_eq!(draft.key(Role::End), None);
    assert!(draft.new_props.is_empty());
}

#[test]
fn the_usual_names_fill_every_row_and_make_what_is_missing() {
    let defs = [def("due", PropertyType::Date, &[])];
    let mut draft = PlanDraft::open(None, &defs);
    draft.set(Role::Done, Some("stage".into()));
    draft.use_usual_names(&defs).unwrap();
    for (role, key) in [
        (Role::Start, "start"),
        (Role::End, "due"),
        (Role::Priority, "priority"),
        (Role::BlockedBy, "blocked-by"),
        (Role::Parent, "parent"),
        (Role::Milestone, "milestone"),
    ] {
        assert_eq!(draft.key(role), Some(key));
    }
    assert_eq!(draft.key(Role::Done), None);
    let made: Vec<&str> = draft.new_props.iter().map(|p| p.key.as_str()).collect();
    assert_eq!(
        made,
        ["start", "priority", "blocked-by", "parent", "milestone"]
    );
    assert!(draft.check(&defs).is_ok());
}

#[test]
fn done_values_are_ticked_from_the_options_of_the_done_property() {
    let defs = [def(
        "stage",
        PropertyType::Select,
        &["Todo", "Doing", "Done"],
    )];
    let mut draft = PlanDraft::open(None, &defs);
    draft.set(Role::Done, Some("stage".into()));
    assert_eq!(draft.done_options(&defs), ["Todo", "Doing", "Done"]);
    draft.toggle_done_value("Done");
    assert!(draft.is_done_value("Done"));
    assert!(draft.check(&defs).is_ok());
    draft.toggle_done_value("Done");
    assert!(!draft.is_done_value("Done"));
    // Choosing the same property again keeps what was ticked; another
    // forgets it.
    draft.toggle_done_value("Doing");
    draft.set(Role::Done, Some("stage".into()));
    assert!(draft.is_done_value("Doing"));
    draft.set(Role::Done, None);
    assert!(draft.spec.done.is_none());
}

fn arb_kind() -> impl Strategy<Value = PropertyType> {
    prop::sample::select(PropertyType::ALL.to_vec())
}

proptest! {
    #![proptest_config(config())]

    /// "Use the usual names" says it worked exactly when the draft can be
    /// saved, and only the properties it names are made.
    #[test]
    fn prop_the_usual_names_save_when_they_are_said_to_work(
        kinds in prop::collection::vec(prop::option::of(arb_kind()), 6),
    ) {
        let usual = [
            Role::Start,
            Role::End,
            Role::Priority,
            Role::BlockedBy,
            Role::Parent,
            Role::Milestone,
        ];
        let defs: Vec<PropertyDef> = usual
            .iter()
            .zip(&kinds)
            .filter_map(|(role, kind)| {
                let key = role.default_key()?;
                let kind = (*kind)?;
                Some(def(key, kind, if kind == PropertyType::Select { &["A"] } else { &[] }))
            })
            .collect();
        let mut draft = PlanDraft::open(None, &defs);
        let said = draft.use_usual_names(&defs);
        prop_assert_eq!(said.is_ok(), draft.check(&defs).is_ok());
        for prop in &draft.new_props {
            prop_assert!(defs.iter().all(|d| !d.key.eq_ignore_ascii_case(&prop.key)));
            prop_assert!(Role::ALL.iter().any(|r| draft.key(*r) == Some(prop.key.as_str())));
        }
    }
}
