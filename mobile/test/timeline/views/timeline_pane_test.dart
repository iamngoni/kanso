// Kanso — timeline_pane_test.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/bridge/api/timeline_types.dart';
import 'package:kanso/timeline/state/timeline/timeline_bloc.dart';
import 'package:kanso/timeline/utils/timeline_geometry.dart';
import 'package:kanso/timeline/views/widgets/timeline_bars_painter.dart';
import 'package:kanso/timeline/views/widgets/timeline_handle.dart';
import 'package:kanso/timeline/views/widgets/timeline_tray.dart';

import '../../helpers/fixture_timeline_repository.dart';
import '../../helpers/pump_routed.dart';
import 'timeline_harness.dart';

Future<TimelineHarness> _show(
  WidgetTester tester, {
  FixtureTimelineRepository? timeline,
}) async {
  final harness = await TimelineHarness.start(timeline: timeline);
  await pumpRouted(tester, harness.pane);
  await tester.pumpAndSettle();
  return harness;
}

Finder get _canvas => find.byWidgetPredicate(
  (widget) => widget is CustomPaint && widget.painter is TimelineBarsPainter,
);

/// The middle of the bar of [id] on the screen.
Offset _barCentre(WidgetTester tester, TimelineHarness harness, String id) {
  final chart = harness.bloc.state.chart!;
  final row = chart.rows.firstWhere((row) => row.key == id);
  final (x, width) = barBox(chart, row, null);
  return tester.getTopLeft(_canvas) +
      Offset(x + width / 2, row.y + row.height / 2);
}

/// How far a day is across, at the zoom shown.
double _day(TimelineHarness harness) => harness.bloc.state.chart!.pxPerDay;

Future<void> _longPressDrag(
  WidgetTester tester,
  Offset from,
  Offset by,
) async {
  final gesture = await tester.startGesture(from);
  await tester.pump(const Duration(milliseconds: 700));
  for (var i = 1; i <= 4; i++) {
    await gesture.moveBy(by / 4);
    await tester.pump(const Duration(milliseconds: 20));
  }
  await gesture.up();
  await tester.pumpAndSettle();
}

void main() {
  group('TimelinePane', () {
    testWidgets('shows the rows, the zoom, Today and the Unscheduled tray', (
      tester,
    ) async {
      await _show(tester);
      expect(find.text('Timeline'), findsWidgets);
      expect(find.text('Launch plan'), findsOneWidget);
      expect(find.text('Design review'), findsOneWidget);
      expect(find.text('Week'), findsOneWidget);
      expect(find.text('Month'), findsOneWidget);
      expect(find.text('Quarter'), findsOneWidget);
      expect(find.text('Today'), findsWidgets);
      expect(find.text('Unscheduled · 1'), findsOneWidget);
    });

    testWidgets('a tap on a bar opens the note', (tester) async {
      final harness = await _show(tester);
      await tester.tapAt(_barCentre(tester, harness, 'note:build'));
      await tester.pumpAndSettle();
      expect(harness.opened, <String>['note:build']);
    });

    testWidgets('a tap on a title opens the note', (tester) async {
      final harness = await _show(tester);
      await tester.tap(find.text('Design review'));
      await tester.pumpAndSettle();
      expect(harness.opened, <String>['note:design']);
    });

    testWidgets('touch and hold, then drag, moves a bar', (tester) async {
      final harness = await _show(tester);
      final day = _day(harness);
      await _longPressDrag(
        tester,
        _barCentre(tester, harness, 'note:build'),
        Offset(day * 2, 0),
      );
      expect(harness.timeline.moves, hasLength(1));
      final (id, edit) = harness.timeline.moves.single;
      expect(id, 'note:build');
      expect(edit, isA<TimelineEdit_Move>());
      expect((edit as TimelineEdit_Move).days, 2);
      expect(harness.opened, isEmpty);
    });

    testWidgets('a move shows the Undo notice', (tester) async {
      final harness = await _show(tester);
      await _longPressDrag(
        tester,
        _barCentre(tester, harness, 'note:build'),
        Offset(_day(harness), 0),
      );
      expect(
        harness.blocs.undoNotice.state.notice?.message,
        'Moved',
      );
    });

    testWidgets('a bar that is dropped where it was changes nothing', (
      tester,
    ) async {
      final harness = await _show(tester);
      await _longPressDrag(
        tester,
        _barCentre(tester, harness, 'note:build'),
        Offset.zero,
      );
      expect(harness.timeline.moves, isEmpty);
    });

    testWidgets('the selected bar has a handle on each end to resize it', (
      tester,
    ) async {
      final harness = await _show(tester);
      expect(find.byType(TimelineHandle), findsNothing);
      await _longPressDrag(
        tester,
        _barCentre(tester, harness, 'note:build'),
        Offset.zero,
      );
      expect(find.byType(TimelineHandle), findsNWidgets(2));
      final day = _day(harness);
      await tester.drag(find.byType(TimelineHandle).last, Offset(day * 2, 0));
      await tester.pumpAndSettle();
      expect(harness.timeline.moves, hasLength(1));
      final (id, edit) = harness.timeline.moves.single;
      expect(id, 'note:build');
      expect(edit, isA<TimelineEdit_End>());
      expect((edit as TimelineEdit_End).day, dec(14) + 2);
    });

    testWidgets('the start handle moves the start', (tester) async {
      final harness = await _show(tester);
      await _longPressDrag(
        tester,
        _barCentre(tester, harness, 'note:build'),
        Offset.zero,
      );
      await tester.drag(
        find.byType(TimelineHandle).first,
        Offset(-_day(harness), 0),
      );
      await tester.pumpAndSettle();
      final (_, edit) = harness.timeline.moves.single;
      expect(edit, isA<TimelineEdit_Start>());
      expect((edit as TimelineEdit_Start).day, dec(10) - 1);
    });

    testWidgets('a parent bracket cannot be dragged', (tester) async {
      final harness = await _show(tester);
      harness.bloc.add(
        const TimelineEvent.groupChanged(TimelineGroup.parent()),
      );
      await tester.pumpAndSettle();
      await _longPressDrag(
        tester,
        _barCentre(tester, harness, 'note:launch'),
        Offset(_day(harness) * 2, 0),
      );
      expect(harness.timeline.moves, isEmpty);
    });

    testWidgets('pinching in zooms out, pinching out zooms in', (tester) async {
      final harness = await _show(tester);
      expect(harness.bloc.state.zoom, TimelineZoom.week);
      const centre = Offset(250, 500);
      final first = await tester.startGesture(
        centre - const Offset(120, 0),
        pointer: 10,
      );
      final second = await tester.startGesture(
        centre + const Offset(120, 0),
        pointer: 11,
      );
      await first.moveTo(centre - const Offset(40, 0));
      await second.moveTo(centre + const Offset(40, 0));
      await tester.pump();
      await first.up();
      await second.up();
      await tester.pumpAndSettle();
      expect(harness.bloc.state.zoom, TimelineZoom.quarter);
      final again = await tester.startGesture(
        centre - const Offset(40, 0),
        pointer: 12,
      );
      final other = await tester.startGesture(
        centre + const Offset(40, 0),
        pointer: 13,
      );
      await again.moveTo(centre - const Offset(160, 0));
      await other.moveTo(centre + const Offset(160, 0));
      await tester.pump();
      await again.up();
      await other.up();
      await tester.pumpAndSettle();
      expect(harness.bloc.state.zoom, TimelineZoom.week);
    });

    testWidgets('the zoom control changes the zoom', (tester) async {
      final harness = await _show(tester);
      await tester.tap(find.text('Quarter'));
      await tester.pumpAndSettle();
      expect(harness.bloc.state.zoom, TimelineZoom.quarter);
      expect(harness.timeline.requests.last.zoom, TimelineZoom.quarter);
    });

    testWidgets('a note dragged from Unscheduled onto a day gets that day', (
      tester,
    ) async {
      final harness = await _show(tester);
      await tester.tap(find.text('Unscheduled · 1'));
      await tester.pumpAndSettle();
      final chip = find.descendant(
        of: find.byType(TimelineTray),
        matching: find.text('Write release notes'),
      );
      final from = tester.getCenter(chip);
      final canvas = tester.getTopLeft(_canvas);
      final chart = harness.bloc.state.chart!;
      final target = Offset(
        canvas.dx + xOfDay(chart, dec(12)) + chart.pxPerDay / 2,
        canvas.dy + 90,
      );
      final gesture = await tester.startGesture(from);
      await tester.pump(const Duration(milliseconds: 700));
      await gesture.moveTo(from + const Offset(0, -40));
      await tester.pump();
      await gesture.moveTo(target);
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(harness.timeline.moves, hasLength(1));
      final (id, edit) = harness.timeline.moves.single;
      expect(id, 'note:notes');
      expect(edit, isA<TimelineEdit_Set>());
      expect((edit as TimelineEdit_Set).day, dec(12));
    });

    testWidgets('the Unscheduled header closes and opens the tray', (
      tester,
    ) async {
      await _show(tester);
      const hint = 'Touch and hold a note, then drag it onto a day.';
      expect(find.text(hint), findsNothing);
      await tester.tap(find.text('Unscheduled · 1'));
      await tester.pumpAndSettle();
      expect(find.text(hint), findsOneWidget);
      expect(find.text('Write release notes'), findsOneWidget);
      await tester.tap(find.text('Unscheduled · 1'));
      await tester.pumpAndSettle();
      expect(find.text(hint), findsNothing);
    });

    testWidgets('Today scrolls back to today', (tester) async {
      final harness = await _show(tester);
      final before = tester.getTopLeft(_canvas);
      await tester.dragFrom(const Offset(250, 500), const Offset(-400, 0));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(_canvas).dx, lessThan(before.dx));
      await tester.tap(find.text('Today').last);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(_canvas).dx, closeTo(before.dx, 2));
      expect(harness.timeline.moves, isEmpty);
    });

    testWidgets('a note with no start or end property shows its empty state', (
      tester,
    ) async {
      final timeline = FixtureTimelineRepository(
        notes: <FixtureNote>[],
        hasDates: false,
      );
      await _show(tester, timeline: timeline);
      expect(
        find.text('This notebook has no start or end property.'),
        findsOneWidget,
      );
      expect(find.text('Plan settings…'), findsOneWidget);
    });

    testWidgets('a notebook with no dates shows its empty state', (
      tester,
    ) async {
      final timeline = FixtureTimelineRepository(notes: <FixtureNote>[]);
      await _show(tester, timeline: timeline);
      expect(
        find.text(
          'Nothing on the timeline yet. Give notes a start or end date, or '
          'drag them in from Unscheduled.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('says when only the first notes are shown', (tester) async {
      final timeline = FixtureTimelineRepository(truncated: true);
      await _show(tester, timeline: timeline);
      expect(find.text('Showing the first 5,000 notes'), findsOneWidget);
    });

    testWidgets('a long press on a title offers the actions of the note', (
      tester,
    ) async {
      final harness = await _show(tester);
      await tester.longPress(find.text('Build the beta'));
      await tester.pumpAndSettle();
      expect(find.text('Open'), findsOneWidget);
      expect(find.text('Mark done'), findsOneWidget);
      expect(find.text('Clear dates'), findsOneWidget);
      await tester.tap(find.text('Mark done'));
      await tester.pumpAndSettle();
      expect(harness.timeline.doneMarked, <String>['note:build']);
      await tester.longPress(find.text('Build the beta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear dates'));
      await tester.pumpAndSettle();
      final (id, edit) = harness.timeline.moves.single;
      expect(id, 'note:build');
      expect(edit, isA<TimelineEdit_Clear>());
    });
  });
}
