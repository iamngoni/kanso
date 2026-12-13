use proptest::prelude::*;
use proptest::test_runner::{Config, RngAlgorithm, RngSeed};

use super::*;

fn config() -> Config {
    Config {
        cases: 256,
        rng_seed: RngSeed::Fixed(0x0000_696e_7370),
        rng_algorithm: RngAlgorithm::ChaCha,
        failure_persistence: None,
        ..Config::default()
    }
}

fn text(s: &str) -> Value {
    Value::Text(s.to_owned())
}

fn dep(target: DepTarget, title: &str, done: bool) -> Dependency {
    Dependency {
        target,
        title: title.to_owned(),
        done,
        circular: false,
    }
}

#[test]
fn chips_show_done_not_done_and_missing_notes() {
    let value = Value::List(vec![
        text("[[API contract]]"),
        text("[[Design review]]"),
        text("[[Gone]]"),
    ]);
    let deps = [
        dep(DepTarget::Note("note:a".into()), "API contract", true),
        dep(DepTarget::Note("note:b".into()), "Design review", false),
        dep(DepTarget::Missing("Gone".into()), "Gone", false),
    ];
    let chips = blocked_chips(Some(&value), &deps);
    assert_eq!(
        chips.iter().map(|c| c.mark).collect::<Vec<_>>(),
        [Some(Mark::Done), Some(Mark::NotDone), Some(Mark::Missing)]
    );
    assert_eq!(chips[0].note.as_deref(), Some("note:a"));
    assert_eq!(chips[2].note, None);
    assert_eq!(
        chips[2].tooltip.as_deref(),
        Some("No note called \u{201c}Gone\u{201d}")
    );
}

#[test]
fn a_link_the_plan_has_not_read_yet_has_no_mark() {
    let value = Value::List(vec![text("[[Just added]]")]);
    let chips = blocked_chips(Some(&value), &[]);
    assert_eq!(chips.len(), 1);
    assert_eq!(chips[0].title, "Just added");
    assert_eq!(chips[0].mark, None);
    assert!(blocked_chips(None, &[]).is_empty());
}

#[test]
fn titles_match_whatever_their_case_or_spacing() {
    let value = text("[[api   CONTRACT]]");
    let deps = [dep(DepTarget::Note("note:a".into()), "API contract", true)];
    let chips = blocked_chips(Some(&value), &deps);
    assert_eq!(chips[0].mark, Some(Mark::Done));
    assert_eq!(chips[0].title, "API contract");
}

#[test]
fn a_loop_reads_as_a_path_that_comes_back() {
    let titles = ["A".to_owned(), "B".to_owned()];
    assert_eq!(circular_text(&titles), "Circular: A \u{2192} B \u{2192} A");
    assert_eq!(circular_text(&[]), "Circular: ");
}

#[test]
fn progress_reads_as_done_of_total_and_what_is_counted() {
    let progress = Progress {
        done: 7,
        total: 12,
        child_notes: 3,
        tasks: 9,
    };
    assert_eq!(
        progress_words(progress),
        (
            "7 of 12 done".to_owned(),
            "3 child notes, 9 tasks".to_owned()
        )
    );
    let one = Progress {
        done: 0,
        total: 2,
        child_notes: 1,
        tasks: 1,
    };
    assert_eq!(progress_words(one).1, "1 child note, 1 task");
}

#[test]
fn the_picker_lists_titles_that_start_with_the_typing_first() {
    let titles: Vec<String> = ["Review notes", "Design review", "Reviewers", "Other"]
        .iter()
        .map(|t| (*t).to_owned())
        .collect();
    assert_eq!(
        matching_titles(&titles, "rev", &[]),
        ["Review notes", "Reviewers", "Design review"]
    );
    assert_eq!(matching_titles(&titles, "", &["other".to_owned()]).len(), 3);
    assert!(matching_titles(&titles, "zzz", &[]).is_empty());
    // A title a link can't hold is never offered.
    let odd = vec!["A [b]".to_owned(), "A|B".to_owned(), "Fine".to_owned()];
    assert_eq!(matching_titles(&odd, "", &[]), ["Fine"]);
}

#[test]
fn adding_a_blocker_writes_a_wikilink_in_the_property_it_has() {
    let list = Value::List(vec![text("[[A]]")]);
    assert_eq!(
        with_link(Some(&list), "B", PropertyType::List),
        Value::List(vec![text("[[A]]"), text("[[B]]")])
    );
    assert_eq!(
        with_link(None, "B", PropertyType::List),
        Value::List(vec![text("[[B]]")])
    );
    assert_eq!(with_link(None, "B", PropertyType::Text), text("[[B]]"));
    assert_eq!(
        with_link(Some(&text("[[A]]")), "B", PropertyType::Text),
        text("[[A]], [[B]]")
    );
    assert_eq!(
        with_link(Some(&text("")), "B", PropertyType::List),
        Value::List(vec![text("[[B]]")])
    );
    // Linked already: as it was.
    assert_eq!(with_link(Some(&list), "a", PropertyType::List), list);
}

proptest! {
    #![proptest_config(config())]

    /// Whatever it holds, a value with a title added links that title,
    /// and links everything it linked before.
    #[test]
    fn prop_an_added_blocker_is_linked_and_the_others_stay(
        before in prop::collection::vec("[A-Za-z][A-Za-z ]{0,10}", 0..5),
        title in "[A-Za-z][A-Za-z ]{0,10}",
        as_list in any::<bool>(),
    ) {
        let items: Vec<Value> = before.iter().map(|t| text(&format!("[[{t}]]"))).collect();
        let value = if as_list { Value::List(items) } else { text(&before.iter().map(|t| format!("[[{t}]]")).collect::<Vec<_>>().join(", ")) };
        let kind = if as_list { PropertyType::List } else { PropertyType::Text };
        let after = with_link(Some(&value), &title, kind);
        let linked: Vec<String> = link_targets(&after).iter().map(|t| normalize_title(t)).collect();
        prop_assert!(linked.contains(&normalize_title(&title)));
        for t in link_targets(&value) {
            prop_assert!(linked.contains(&normalize_title(&t)));
        }
        // Adding it again changes nothing.
        prop_assert_eq!(with_link(Some(&after), &title, kind), after);
    }

    /// The picker never lists more rows than it has room for, never the
    /// excluded titles, and every row holds what was typed.
    #[test]
    fn prop_the_picker_lists_matches_only(
        titles in prop::collection::vec("[A-Za-z ]{1,12}", 0..20),
        query in "[a-z]{0,3}",
        excluded in prop::collection::vec("[A-Za-z ]{1,12}", 0..3),
    ) {
        let rows = matching_titles(&titles, &query, &excluded);
        prop_assert!(rows.len() <= PICKER_ROWS);
        for row in &rows {
            prop_assert!(normalize_title(row).contains(&normalize_title(&query)));
            prop_assert!(excluded.iter().all(|e| normalize_title(e) != normalize_title(row)));
        }
    }
}
