use proptest::prelude::*;
use proptest::test_runner::{Config, RngAlgorithm, RngSeed};

use kanso_engine::plan::{Dependency, PlanDate};

use super::*;

fn d(year: i32, month: u32, day: u32) -> Date {
    Date::new(year, month, day).unwrap()
}

fn plan_date(day: i64) -> PlanDate {
    PlanDate {
        date: Date::from_days(day),
        time: None,
        zone: None,
    }
}

fn item(id: &str, title: &str, start: Option<i64>, end: Option<i64>) -> PlanItem {
    PlanItem {
        note_id: id.into(),
        title: title.into(),
        book_id: "book:a".into(),
        locked: false,
        start: start.map(plan_date),
        end: end.map(plan_date),
        priority: None,
        milestone: false,
        done: false,
        dropped: false,
        parent: None,
        blocked_by: Vec::new(),
        blocking: Vec::new(),
        blocked: false,
        progress: Progress::default(),
    }
}

fn waits_for(item: &mut PlanItem, id: &str) {
    item.blocked_by.push(Dependency {
        target: DepTarget::Note(id.into()),
        title: id.into(),
        done: false,
        circular: false,
    });
}

fn options<'a>(
    group: &'a GroupBy,
    collapsed: &'a HashSet<String>,
    values: &'a HashMap<String, String>,
    order: &'a [String],
) -> Options<'a> {
    Options {
        group,
        collapsed,
        values,
        order,
        none_label: "No stage",
    }
}

fn rows_of(items: &[PlanItem], group: GroupBy, collapsed: &[&str]) -> Layout {
    let collapsed: HashSet<String> = collapsed.iter().map(|c| (*c).to_owned()).collect();
    layout(items, &options(&group, &collapsed, &HashMap::new(), &[]))
}

fn values(pairs: &[(&str, &str)]) -> HashMap<String, String> {
    pairs
        .iter()
        .map(|(k, v)| ((*k).to_owned(), (*v).to_owned()))
        .collect()
}

#[test]
fn the_zooms_are_forty_fourteen_and_five_pixels_a_day() {
    assert_eq!(Zoom::Week.px_per_day(), 40.);
    assert_eq!(Zoom::Month.px_per_day(), 14.);
    assert_eq!(Zoom::Quarter.px_per_day(), 5.);
}

#[test]
fn a_bar_runs_from_start_to_end_inclusive() {
    let today = d(2026, 5, 28).to_days();
    let both = item("a", "A", Some(today), Some(today + 4));
    assert_eq!(item_span(&both), Some((today, today + 4)));
    let axis = Axis::new(today - 7, 60, Zoom::Week);
    assert_eq!(bar_x(&axis, (today, today + 4)), (280., 200.));
}

#[test]
fn a_note_with_one_date_is_a_one_day_bar() {
    let day = d(2026, 5, 28).to_days();
    assert_eq!(
        item_span(&item("a", "A", None, Some(day))),
        Some((day, day))
    );
    assert_eq!(
        item_span(&item("a", "A", Some(day), None)),
        Some((day, day))
    );
    assert_eq!(item_span(&item("a", "A", None, None)), None);
}

#[test]
fn a_one_day_bar_is_never_thinner_than_a_sliver() {
    let axis = Axis::new(0, 100, Zoom::Quarter);
    assert_eq!(bar_x(&axis, (3, 3)), (15., MIN_BAR));
}

#[test]
fn locked_and_dropped_notes_have_no_bar() {
    let mut locked = item("a", "Locked note", Some(1), Some(2));
    locked.locked = true;
    assert_eq!(item_span(&locked), None);
    let mut dropped = item("b", "B", Some(1), Some(2));
    dropped.dropped = true;
    assert_eq!(item_span(&dropped), None);
    assert!(unscheduled(&[locked, dropped]).is_empty());
}

#[test]
fn rows_go_by_start_then_priority_then_title() {
    let mut items = vec![
        item("c", "Cherry", Some(10), Some(11)),
        item("b", "banana", Some(5), Some(6)),
        item("a", "Apple", Some(5), Some(6)),
        item("h", "Zed", Some(5), Some(9)),
    ];
    items[3].priority = Some((0, "High".into()));
    let layout = rows_of(&items, GroupBy::None, &[]);
    let titles: Vec<&str> = layout
        .rows
        .iter()
        .map(|r| items[r.item().unwrap()].title.as_str())
        .collect();
    assert_eq!(titles, ["Zed", "Apple", "banana", "Cherry"]);
}

#[test]
fn the_tray_holds_notes_without_dates_highest_priority_first() {
    let mut items = vec![
        item("a", "Beta", None, None),
        item("b", "Alpha", None, None),
        item("c", "Dated", Some(1), None),
        item("d", "Urgent", None, None),
    ];
    items[3].priority = Some((0, "High".into()));
    assert_eq!(unscheduled(&items), [3, 1, 0]);
}

#[test]
fn grouped_by_a_property_the_select_options_come_first_then_none() {
    let items = vec![
        item("a", "A", Some(1), Some(2)),
        item("b", "B", Some(2), Some(3)),
        item("c", "C", Some(3), Some(4)),
        item("d", "D", Some(4), Some(5)),
    ];
    let values = values(&[("a", "Doing"), ("b", "Backlog"), ("d", "Odd")]);
    let order = vec!["Backlog".to_owned(), "Doing".to_owned()];
    let group = GroupBy::Property("stage".into());
    let collapsed = HashSet::new();
    let layout = layout(&items, &options(&group, &collapsed, &values, &order));
    let heads: Vec<&str> = layout
        .rows
        .iter()
        .filter_map(|r| match &r.kind {
            RowKind::Group { label, .. } => Some(label.as_str()),
            _ => None,
        })
        .collect();
    assert_eq!(heads, ["Backlog", "Doing", "Odd", "No stage"]);
}

#[test]
fn a_collapsed_group_keeps_its_header_and_counts_its_done_notes() {
    let mut items = vec![
        item("a", "A", Some(1), Some(2)),
        item("b", "B", Some(2), Some(3)),
    ];
    items[0].done = true;
    let values = values(&[("a", "Doing"), ("b", "Doing")]);
    let group = GroupBy::Property("stage".into());
    let collapsed: HashSet<String> = [format!("{GROUP_PREFIX}Doing")].into();
    let layout = layout(&items, &options(&group, &collapsed, &values, &[]));
    assert_eq!(layout.rows.len(), 1);
    let RowKind::Group {
        count,
        progress,
        collapsed,
        ..
    } = &layout.rows[0].kind
    else {
        panic!("a header");
    };
    assert_eq!(
        (*count, progress.done, progress.total, *collapsed),
        (2, 1, 2, true)
    );
}

fn launch() -> Vec<PlanItem> {
    let mut items = vec![
        item("launch", "Launch", Some(0), Some(30)),
        item("design", "Design", Some(0), Some(5)),
        item("build", "Build", Some(6), Some(20)),
        item("loose", "Loose", Some(2), Some(3)),
    ];
    items[1].parent = Some("launch".into());
    items[2].parent = Some("launch".into());
    items
}

#[test]
fn grouped_by_parent_children_sit_under_a_bracket_over_them() {
    let items = launch();
    let layout = rows_of(&items, GroupBy::Parent, &[]);
    let seen: Vec<(usize, usize, bool)> = layout
        .rows
        .iter()
        .map(|r| match r.kind {
            RowKind::Item {
                item,
                depth,
                bracket,
                ..
            } => (item, depth, bracket),
            _ => panic!("no headers here"),
        })
        .collect();
    // Launch (a bracket over its two children), Design, Build, then Loose.
    assert_eq!(
        seen,
        [(0, 0, true), (1, 1, false), (2, 1, false), (3, 0, false)]
    );
    // The bracket spans the children, not Launch's own dates.
    assert_eq!(layout.rows[0].span, Some((0, 20)));
}

#[test]
fn a_parent_without_days_is_a_row_when_a_child_has_them() {
    let mut items = launch();
    items[0].start = None;
    items[0].end = None;
    let layout = rows_of(&items, GroupBy::Parent, &[]);
    assert!(layout.row_of.contains_key(&0));
    assert_eq!(layout.rows[layout.row_of[&0]].span, Some((0, 20)));
}

#[test]
fn folding_a_parent_hides_its_children_and_counts_them() {
    let items = launch();
    let layout = rows_of(&items, GroupBy::Parent, &["launch"]);
    assert_eq!(layout.rows.len(), 2);
    let RowKind::Item {
        fold: Some(fold), ..
    } = &layout.rows[0].kind
    else {
        panic!("a fold");
    };
    assert_eq!((fold.collapsed, fold.count), (true, 2));
}

#[test]
fn a_loop_of_parents_still_gives_every_note_one_row() {
    let mut items = vec![
        item("a", "A", Some(1), Some(2)),
        item("b", "B", Some(3), Some(4)),
    ];
    items[0].parent = Some("b".into());
    items[1].parent = Some("a".into());
    let layout = rows_of(&items, GroupBy::Parent, &[]);
    assert_eq!(layout.rows.len(), 2);
}

#[test]
fn an_arrow_runs_from_the_blockers_end_to_the_starts_row() {
    let mut items = vec![
        item("api", "API contract", Some(0), Some(4)),
        item("build", "Build", Some(6), Some(10)),
    ];
    waits_for(&mut items[1], "api");
    let layout = rows_of(&items, GroupBy::None, &[]);
    let axis = Axis::new(-2, 40, Zoom::Week);
    let found = arrows(&items, &layout, &axis);
    assert_eq!(found.len(), 1);
    let arrow = &found[0];
    assert!(!arrow.conflict);
    assert_eq!(arrow.warning, None);
    assert_eq!(arrow.points.first(), Some(&(axis.x_of(5), ROW_HEIGHT / 2.)));
    assert_eq!(arrow.points.last(), Some(&(axis.x_of(6), ROW_HEIGHT * 1.5)));
}

#[test]
fn an_arrow_is_red_when_the_blocked_note_starts_before_its_blocker_ends() {
    let day = |m, n| d(2026, m, n).to_days();
    let mut items = vec![
        item("api", "API contract", Some(day(12, 8)), Some(day(12, 12))),
        item("build", "Build", Some(day(12, 10)), Some(day(12, 20))),
    ];
    waits_for(&mut items[1], "api");
    let layout = rows_of(&items, GroupBy::None, &[]);
    let axis = Axis::new(day(12, 1), 60, Zoom::Week);
    let found = arrows(&items, &layout, &axis);
    assert!(found[0].conflict);
    assert_eq!(
        found[0].warning.as_deref(),
        Some("Starts before API contract ends (Dec 12)")
    );
}

#[test]
fn the_day_after_the_blocker_ends_is_not_a_conflict() {
    assert!(!starts_before((0, 4), (5, 9)));
    assert!(starts_before((0, 4), (4, 9)));
}

#[test]
fn links_to_missing_notes_loops_and_hidden_rows_have_no_arrow() {
    let mut items = vec![
        item("a", "A", Some(0), Some(1)),
        item("b", "B", Some(2), Some(3)),
        item("c", "C", None, None),
    ];
    items[1].blocked_by.push(Dependency {
        target: DepTarget::Missing("Ghost".into()),
        title: "Ghost".into(),
        done: false,
        circular: false,
    });
    items[1].blocked_by.push(Dependency {
        target: DepTarget::Note("a".into()),
        title: "A".into(),
        done: false,
        circular: true,
    });
    waits_for(&mut items[1], "c");
    let layout = rows_of(&items, GroupBy::None, &[]);
    assert!(arrows(&items, &layout, &Axis::new(0, 30, Zoom::Week)).is_empty());
}

#[test]
fn a_backwards_arrow_goes_round_the_rows() {
    let line = route((100., 16.), (60., 48.));
    assert_eq!(line.len(), 6);
    assert_eq!(line.first(), Some(&(100., 16.)));
    assert_eq!(line.last(), Some(&(60., 48.)));
}

#[test]
fn the_edges_of_a_bar_are_grips_unless_it_is_too_narrow() {
    assert_eq!(grab_at(2., 100.), Grab::Start);
    assert_eq!(grab_at(98., 100.), Grab::End);
    assert_eq!(grab_at(50., 100.), Grab::Body);
    assert_eq!(grab_at(1., 10.), Grab::Body);
}

#[test]
fn dragging_the_body_moves_both_and_an_edge_stops_at_the_other() {
    assert_eq!(dragged_span((10, 14), Grab::Body, 3), (13, 17));
    assert_eq!(dragged_span((10, 14), Grab::Start, 9), (14, 14));
    assert_eq!(dragged_span((10, 14), Grab::End, -9), (10, 10));
    assert_eq!(drag_edit((10, 14), Grab::Body, 0), None);
    assert_eq!(drag_edit((10, 14), Grab::Body, 3), Some(DateEdit::Move(3)));
    assert_eq!(
        drag_edit((10, 14), Grab::End, 2),
        Some(DateEdit::End(Date::from_days(16)))
    );
    // Already at the stop: nothing to write.
    assert_eq!(drag_edit((10, 10), Grab::End, -5), None);
}

#[test]
fn keys_move_the_bar_or_one_of_its_ends() {
    let span = (10, 14);
    assert_eq!(key_edit(span, Nudge::Move(1)), Some(DateEdit::Move(1)));
    assert_eq!(
        key_edit(span, Nudge::End(-1)),
        Some(DateEdit::End(Date::from_days(13)))
    );
    assert_eq!(
        key_edit(span, Nudge::Start(1)),
        Some(DateEdit::Start(Date::from_days(11)))
    );
    // The start can't pass the end.
    assert_eq!(key_edit((10, 10), Nudge::End(-1)), None);
    assert_eq!(key_edit((10, 10), Nudge::Start(1)), None);
}

#[test]
fn dropping_from_the_tray_puts_both_dates_on_the_day() {
    assert_eq!(drop_edit(5), DateEdit::Set(Date::from_days(5)));
}

#[test]
fn the_axis_holds_today_and_every_bar_and_starts_on_a_monday() {
    let today = d(2026, 5, 28).to_days();
    let axis = Axis::covering([(today - 3, today + 40)], today, Zoom::Week, 10);
    assert!(axis.range().contains(&(today - 3)));
    assert!(axis.range().contains(&(today + 40)));
    assert_eq!(Date::from_days(axis.first).weekday(), 0);
}

#[test]
fn the_axis_never_runs_past_its_limit() {
    let today = d(2026, 5, 28).to_days();
    let axis = Axis::covering([(0, 400_000)], today, Zoom::Quarter, 10);
    assert!(axis.days <= MAX_AXIS_DAYS);
    assert!(axis.range().contains(&today));
}

#[test]
fn the_header_has_a_tick_a_day_at_week_zoom_and_one_a_week_otherwise() {
    let first = d(2026, 5, 25).to_days();
    let week = Axis::new(first, 14, Zoom::Week);
    let days = day_ticks(&week, week.range(), 0);
    assert_eq!(days.len(), 14);
    assert_eq!(days[0].label, "Mo 25");
    assert!(days[5].weekend && days[6].weekend && !days[4].weekend);
    let month = Axis::new(first, 14, Zoom::Month);
    let weeks = day_ticks(&month, month.range(), 0);
    assert_eq!(
        weeks.iter().map(|t| t.label.as_str()).collect::<Vec<_>>(),
        ["25", "1"]
    );
}

#[test]
fn month_bands_name_the_month_and_cover_its_days() {
    let first = d(2026, 5, 25).to_days();
    let axis = Axis::new(first, 14, Zoom::Week);
    let bands = month_ticks(&axis, axis.range());
    assert_eq!(bands.len(), 2);
    assert_eq!(bands[0].label, "May 2026");
    assert_eq!(bands[0].width, 7. * 40.);
    assert_eq!(bands[1].label, "June 2026");
}

#[test]
fn the_rows_in_view_are_found_with_a_row_of_slack() {
    let items: Vec<PlanItem> = (0..100)
        .map(|i| item(&format!("n{i}"), &format!("N{i:03}"), Some(i), Some(i)))
        .collect();
    let layout = rows_of(&items, GroupBy::None, &[]);
    let range = visible_rows(&layout, 10. * ROW_HEIGHT, 5. * ROW_HEIGHT);
    assert_eq!(range, 9..16);
    assert!(visible_rows(&layout, 1e9, 100.).len() <= 1);
}

#[test]
fn j_and_k_step_over_group_headers() {
    let items = vec![
        item("a", "A", Some(1), Some(2)),
        item("b", "B", Some(3), Some(4)),
    ];
    let values = values(&[("a", "X"), ("b", "Y")]);
    let group = GroupBy::Property("s".into());
    let collapsed = HashSet::new();
    let layout = layout(&items, &options(&group, &collapsed, &values, &[]));
    assert_eq!(step_item(&layout, None, 1), Some(0));
    assert_eq!(step_item(&layout, Some(0), 1), Some(1));
    assert_eq!(step_item(&layout, Some(1), 1), Some(1));
    assert_eq!(step_item(&layout, Some(0), -1), Some(0));
}

#[test]
fn g_cycles_through_the_choices_and_round() {
    let choices = [
        GroupBy::None,
        GroupBy::Parent,
        GroupBy::Property("stage".into()),
    ];
    assert_eq!(GroupBy::None.cycled(&choices), GroupBy::Parent);
    assert_eq!(
        GroupBy::Property("stage".into()).cycled(&choices),
        GroupBy::None
    );
    assert_eq!(
        GroupBy::Property("gone".into()).cycled(&choices),
        GroupBy::None
    );
}

// MARK: Properties

fn config() -> Config {
    Config {
        cases: 512,
        rng_seed: RngSeed::Fixed(0x0074_696d_656c),
        rng_algorithm: RngAlgorithm::ChaCha,
        failure_persistence: None,
        ..Config::default()
    }
}

fn gen_zoom() -> impl Strategy<Value = Zoom> {
    prop_oneof![Just(Zoom::Week), Just(Zoom::Month), Just(Zoom::Quarter)]
}

fn gen_grab() -> impl Strategy<Value = Grab> {
    prop_oneof![Just(Grab::Body), Just(Grab::Start), Just(Grab::End)]
}

proptest! {
    #![proptest_config(config())]

    /// A day's column gives back that day at every zoom, from its left
    /// edge to its last pixel.
    #[test]
    fn prop_day_to_x_and_back_round_trips_at_every_zoom(
        zoom in gen_zoom(),
        first in -20_000i64..60_000,
        offset in 0i64..MAX_AXIS_DAYS,
        across in 0.0f32..0.99,
    ) {
        let axis = Axis::new(first, MAX_AXIS_DAYS, zoom);
        let day = first + offset;
        let x = axis.x_of(day) + across * axis.px();
        prop_assert_eq!(axis.day_at(x), day);
        prop_assert_eq!(axis.day_at(axis.x_of(day)), day);
    }

    /// Any run of drags leaves the end on or after the start.
    #[test]
    fn prop_the_end_is_never_before_the_start_after_any_drags(
        start in -50_000i64..50_000,
        length in 0i64..400,
        drags in prop::collection::vec((gen_grab(), -500i64..500), 0..12),
    ) {
        let mut span = (start, start + length);
        for (grab, delta) in drags {
            let next = dragged_span(span, grab, delta);
            prop_assert!(next.0 <= next.1);
            if let Some(edit) = drag_edit(span, grab, delta) {
                // What is written is what is drawn.
                match edit {
                    DateEdit::Move(days) => prop_assert_eq!(days, delta),
                    DateEdit::Start(day) => prop_assert_eq!(day.to_days(), next.0),
                    DateEdit::End(day) => prop_assert_eq!(day.to_days(), next.1),
                    other => prop_assert!(false, "{other:?}"),
                }
            } else {
                prop_assert_eq!(next, span);
            }
            span = next;
        }
    }

    /// A body drag keeps the length; an edge drag changes only its edge.
    #[test]
    fn prop_a_body_drag_keeps_the_length_and_an_edge_keeps_the_other_edge(
        start in -50_000i64..50_000,
        length in 0i64..400,
        delta in -500i64..500,
    ) {
        let span = (start, start + length);
        let body = dragged_span(span, Grab::Body, delta);
        prop_assert_eq!(body.1 - body.0, length);
        prop_assert_eq!(dragged_span(span, Grab::Start, delta).1, span.1);
        prop_assert_eq!(dragged_span(span, Grab::End, delta).0, span.0);
    }

    /// A key does what the same drag does.
    #[test]
    fn prop_a_key_nudge_is_the_drag_of_one_day(
        start in -50_000i64..50_000,
        length in 0i64..400,
        step in prop_oneof![Just(-1i64), Just(1i64)],
    ) {
        let span = (start, start + length);
        prop_assert_eq!(key_edit(span, Nudge::Move(step)), drag_edit(span, Grab::Body, step));
        prop_assert_eq!(key_edit(span, Nudge::Start(step)), drag_edit(span, Grab::Start, step));
        prop_assert_eq!(key_edit(span, Nudge::End(step)), drag_edit(span, Grab::End, step));
    }

    /// Every arrow starts on its blocker's row and ends on the blocked
    /// note's, at the blocker's end and the blocked note's start, and is red
    /// exactly when it runs backwards.
    #[test]
    fn prop_arrows_connect_the_right_rows(
        spans in prop::collection::vec((-30i64..60, 0i64..20), 2..14),
        links in prop::collection::vec((0usize..14, 0usize..14), 0..20),
        group in prop_oneof![Just(GroupBy::None), Just(GroupBy::Parent)],
        zoom in gen_zoom(),
    ) {
        let mut items: Vec<PlanItem> = spans
            .iter()
            .enumerate()
            .map(|(ix, &(start, length))| {
                item(&format!("n{ix}"), &format!("Note {ix}"), Some(start), Some(start + length))
            })
            .collect();
        let count = items.len();
        for (blocked, blocker) in links {
            let (blocked, blocker) = (blocked % count, blocker % count);
            if blocked != blocker {
                waits_for(&mut items[blocked], &format!("n{blocker}"));
            }
        }
        // Some notes sit under others, so the parent rows are exercised.
        for ix in (3..count).step_by(3) {
            items[ix].parent = Some(format!("n{}", ix - 1));
        }
        let layout = rows_of(&items, group, &[]);
        let axis = Axis::new(-60, 200, zoom);
        for arrow in arrows(&items, &layout, &axis) {
            let from_row = &layout.rows[layout.row_of[&arrow.blocker]];
            let to_row = &layout.rows[layout.row_of[&arrow.blocked]];
            let from_span = from_row.span.unwrap();
            let to_span = to_row.span.unwrap();
            let first = arrow.points.first().unwrap();
            let last = arrow.points.last().unwrap();
            prop_assert_eq!(*first, (axis.x_of(from_span.1 + 1), from_row.y + from_row.height / 2.));
            prop_assert_eq!(*last, (axis.x_of(to_span.0), to_row.y + to_row.height / 2.));
            prop_assert_eq!(arrow.conflict, last.0 < first.0);
            prop_assert_eq!(arrow.warning.is_some(), arrow.conflict);
            prop_assert!(items[arrow.blocked]
                .blocked_by
                .iter()
                .any(|dep| dep.target == DepTarget::Note(items[arrow.blocker].note_id.clone())));
        }
    }

    /// However the notes are grouped or folded, no note has two rows, every
    /// row of a note has days, and the rows stack without gaps.
    #[test]
    fn prop_every_note_has_at_most_one_row_and_rows_stack(
        spans in prop::collection::vec(prop::option::of((-30i64..60, 0i64..20)), 1..16),
        parents in prop::collection::vec(prop::option::of(0usize..16), 16),
        folded in prop::collection::vec(0usize..16, 0..4),
        grouped in 0usize..3,
    ) {
        let mut items: Vec<PlanItem> = spans
            .iter()
            .enumerate()
            .map(|(ix, span)| {
                item(
                    &format!("n{ix}"),
                    &format!("Note {ix}"),
                    span.map(|(s, _)| s),
                    span.map(|(s, l)| s + l),
                )
            })
            .collect();
        let count = items.len();
        for (ix, item) in items.iter_mut().enumerate() {
            item.parent = parents[ix].map(|p| format!("n{}", p % count));
        }
        let group = match grouped {
            0 => GroupBy::None,
            1 => GroupBy::Parent,
            _ => GroupBy::Property("stage".into()),
        };
        let values: HashMap<String, String> = (0..count)
            .map(|ix| (format!("n{ix}"), format!("V{}", ix % 3)))
            .collect();
        let collapsed: HashSet<String> = folded.iter().map(|ix| format!("n{}", ix % count)).collect();
        let layout = layout(&items, &options(&group, &collapsed, &values, &[]));
        let mut seen = HashSet::new();
        let mut y = 0.;
        for row in &layout.rows {
            prop_assert_eq!(row.y, y);
            y += row.height;
            if let Some(ix) = row.item() {
                prop_assert!(seen.insert(ix));
                prop_assert!(row.span.is_some());
            }
        }
        prop_assert_eq!(layout.height, y);
        if grouped != 1 || collapsed.is_empty() {
            // Nothing folded away: every note with days has its row.
            for (ix, item) in items.iter().enumerate() {
                if item_span(item).is_some() {
                    prop_assert!(seen.contains(&ix));
                }
            }
        }
    }
}
