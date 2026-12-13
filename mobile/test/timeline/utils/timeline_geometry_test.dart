// Kanso — timeline_geometry_test.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' show Glados, Glados3, IntAnys, any;
import 'package:kanso/core/bridge/api/timeline_types.dart';
import 'package:kanso/timeline/models/data/timeline_drag.dart';
import 'package:kanso/timeline/models/data/timeline_grab.dart';
import 'package:kanso/timeline/utils/timeline_days.dart';
import 'package:kanso/timeline/utils/timeline_geometry.dart';

import '../../helpers/fixture_timeline_repository.dart';
import '../../helpers/property.dart';

TimelineChart chartOf([TimelineZoom zoom = TimelineZoom.week]) => layOut(
  projectNotes,
  TimelineRequest(
    bookId: 'book:projects',
    includeChildren: true,
    zoom: zoom,
    group: const TimelineGroup.parent(),
    collapsed: const <String>[],
    today: timelineToday,
    minDays: 30,
  ),
);

void main() {
  group('day numbers', () {
    test('count days since 1970-01-01 and come back', () {
      expect(dayNumberOf(DateTime(1970)), 0);
      expect(dayNumberOf(DateTime(2026, 12, 10)), 20797);
      expect(dateOfDayNumber(20797), DateTime(2026, 12, 10));
    });

    test('a time of day does not change the day', () {
      expect(
        dayNumberOf(DateTime(2026, 12, 10, 23, 59)),
        dayNumberOf(DateTime(2026, 12, 10)),
      );
    });

    Glados<int>(any.intInRange(0, 40000), kansoExploreConfig()).test(
      'a day number survives the trip through a date',
      (day) => expect(dayNumberOf(dateOfDayNumber(day)), day),
    );
  });

  group('dragging', () {
    test('the body moves both ends and keeps the length', () {
      expect(draggedSpan((10, 14), TimelineGrab.body, 3), (13, 17));
      expect(draggedSpan((10, 14), TimelineGrab.body, -20), (-10, -6));
    });

    test('an edge stops at the other one', () {
      expect(draggedSpan((10, 14), TimelineGrab.start, 3), (13, 14));
      expect(draggedSpan((10, 14), TimelineGrab.start, 9), (14, 14));
      expect(draggedSpan((10, 14), TimelineGrab.end, -2), (10, 12));
      expect(draggedSpan((10, 14), TimelineGrab.end, -9), (10, 10));
    });

    test('writes what the core writes, or nothing when nothing moves', () {
      expect(
        dragEdit((10, 14), TimelineGrab.body, 3),
        const TimelineEdit.move(days: 3),
      );
      expect(
        dragEdit((10, 14), TimelineGrab.start, -2),
        const TimelineEdit.start(day: 8),
      );
      expect(
        dragEdit((10, 14), TimelineGrab.end, 5),
        const TimelineEdit.end(day: 19),
      );
      expect(dragEdit((10, 14), TimelineGrab.body, 0), isNull);
      // Pulling the start past the end only meets it: from a one-day bar,
      // nothing moves.
      expect(dragEdit((10, 10), TimelineGrab.start, 4), isNull);
      expect(dragEdit((10, 10), TimelineGrab.end, -4), isNull);
    });

    Glados3<int, int, int>(
      any.intInRange(-1000, 1000),
      any.intInRange(0, 100),
      any.intInRange(-200, 200),
      kansoExploreConfig(),
    ).test('an edge never takes the end before the start', (
      start,
      length,
      delta,
    ) {
      for (final grab in TimelineGrab.values) {
        final (from, to) = draggedSpan((start, start + length), grab, delta);
        expect(from <= to, isTrue, reason: '$grab $delta');
      }
    });

    Glados3<int, int, int>(
      any.intInRange(-1000, 1000),
      any.intInRange(0, 100),
      any.intInRange(-200, 200),
      kansoExploreConfig(),
    ).test('the body keeps the length', (start, length, delta) {
      final (from, to) = draggedSpan(
        (start, start + length),
        TimelineGrab.body,
        delta,
      );
      expect(to - from, length);
    });
  });

  group('the chart', () {
    test('finds the row under a y, and none below the last', () {
      final chart = chartOf();
      expect(rowIndexAt(chart, 0), 0);
      expect(rowIndexAt(chart, 31.9), 0);
      expect(rowIndexAt(chart, 32), 1);
      expect(rowIndexAt(chart, chart.height - 1), chart.rows.length - 1);
      expect(rowIndexAt(chart, chart.height), isNull);
      expect(rowIndexAt(chart, -1), isNull);
    });

    test('lists the rows in view with a row of slack either side', () {
      final chart = chartOf();
      expect(visibleRowRange(chart, 0, 64), (0, 3));
      expect(visibleRowRange(chart, 96, 32), (2, 5));
      expect(visibleRowRange(chart, 10000, 100), (
        chart.rows.length - 1,
        chart.rows.length,
      ));
    });

    test('knows which bars can be dragged and resized', () {
      final chart = chartOf();
      final launch = chart.rows.firstWhere((r) => r.key == 'note:launch');
      final beta = chart.rows.firstWhere((r) => r.key == 'note:beta');
      final design = chart.rows.firstWhere((r) => r.key == 'note:design');
      // A bracket is not the note's own dates; a milestone is one day.
      expect(canEditBar(launch), isFalse);
      expect(canEditBar(beta), isTrue);
      expect(canResizeBar(beta), isFalse);
      expect(canResizeBar(design), isTrue);
    });

    test('draws a dragged bar where the finger has taken it', () {
      final chart = chartOf();
      final design = chart.rows.firstWhere((r) => r.key == 'note:design');
      final (x, width) = barBox(
        chart,
        design,
        const TimelineDrag(
          noteId: 'note:design',
          grab: TimelineGrab.body,
          delta: 2,
        ),
      );
      expect(x, design.x + 2 * chart.pxPerDay);
      expect(width, design.width);
      final (x2, width2) = barBox(
        chart,
        design,
        const TimelineDrag(
          noteId: 'note:design',
          grab: TimelineGrab.end,
          delta: 3,
        ),
      );
      expect(x2, design.x);
      expect(width2, design.width + 3 * chart.pxPerDay);
    });

    test('patches a row as the write will leave it', () {
      final chart = chartOf();
      final design = chart.rows.firstWhere((r) => r.key == 'note:design');
      final moved = patchedRow(chart, design, const TimelineEdit.move(days: 2));
      expect(moved.firstDay, design.firstDay! + 2);
      expect(moved.lastDay, design.lastDay! + 2);
      expect(moved.x, design.x + 2 * chart.pxPerDay);
      expect(moved.width, design.width);
      final shorter = patchedRow(
        chart,
        design,
        TimelineEdit.end(day: design.firstDay! - 5),
      );
      expect(shorter.lastDay, design.firstDay);
      expect(shorter.width, chart.pxPerDay);
      expect(
        patchedRow(chart, design, const TimelineEdit.clear()),
        equals(design),
      );
    });
  });

  group('pinching', () {
    test('steps the zoom once when the fingers spread or close', () {
      expect(zoomForPinch(TimelineZoom.quarter, 1.5), TimelineZoom.month);
      expect(zoomForPinch(TimelineZoom.month, 1.5), TimelineZoom.week);
      expect(zoomForPinch(TimelineZoom.week, 1.5), isNull);
      expect(zoomForPinch(TimelineZoom.week, 0.5), TimelineZoom.month);
      expect(zoomForPinch(TimelineZoom.month, 0.5), TimelineZoom.quarter);
      expect(zoomForPinch(TimelineZoom.quarter, 0.5), isNull);
      expect(zoomForPinch(TimelineZoom.month, 1), isNull);
      expect(zoomForPinch(TimelineZoom.month, 1.2), isNull);
      expect(zoomForPinch(TimelineZoom.month, 0.8), isNull);
    });
  });
}
