use proptest::prelude::*;
use proptest::test_runner::{Config, RngAlgorithm, RngSeed};

use super::*;

fn config() -> Config {
    Config {
        cases: 256,
        rng_seed: RngSeed::Fixed(0x0000_706c_616e),
        rng_algorithm: RngAlgorithm::ChaCha,
        failure_persistence: None,
        ..Config::default()
    }
}

fn progress(done: u32, total: u32) -> Progress {
    Progress {
        done,
        total,
        child_notes: 0,
        tasks: total,
    }
}

#[test]
fn the_first_option_is_red_the_second_amber_and_the_rest_quiet() {
    assert_eq!(priority_tone(0), ChipTone::Urgent);
    assert_eq!(priority_tone(1), ChipTone::Soon);
    assert_eq!(priority_tone(2), ChipTone::Quiet);
    assert_eq!(priority_tone(9), ChipTone::Quiet);
    assert_eq!(task_priority_tone(Priority::High), ChipTone::Urgent);
    assert_eq!(task_priority_tone(Priority::Medium), ChipTone::Soon);
    assert_eq!(task_priority_tone(Priority::Low), ChipTone::Quiet);
}

#[test]
fn progress_reads_as_done_over_total() {
    assert_eq!(progress_text(progress(7, 12)), "7/12");
    assert_eq!(progress_text(progress(0, 0)), "0/0");
    assert_eq!(progress_fraction(progress(0, 0)), 0.);
    assert_eq!(progress_fraction(progress(3, 4)), 0.75);
}

#[test]
fn a_blocked_card_names_what_it_waits_for() {
    let titles = vec!["API contract".to_owned(), "Design review".to_owned()];
    assert_eq!(
        blocked_tooltip(&titles),
        "Blocked by API contract, Design review"
    );
    assert_eq!(blocked_tooltip(&[]), "Blocked");
    assert_eq!(not_done_yet(&titles), "API contract isn't done yet");
}

proptest! {
    #![proptest_config(config())]

    /// A rank never gets a louder tone than a higher rank: the tones only
    /// quieten down the list.
    #[test]
    fn prop_tones_only_quieten_down_the_ranks(rank in 0usize..50) {
        let loudness = |tone| match tone {
            ChipTone::Urgent => 2,
            ChipTone::Soon => 1,
            ChipTone::Quiet => 0,
        };
        prop_assert!(loudness(priority_tone(rank)) >= loudness(priority_tone(rank + 1)));
    }

    /// The bar is never over or under full, whatever the counts.
    #[test]
    fn prop_the_bar_stays_within_the_track(done in 0u32..1000, total in 0u32..1000) {
        let fraction = progress_fraction(progress(done, total));
        prop_assert!((0.0..=1.0).contains(&fraction));
    }
}
