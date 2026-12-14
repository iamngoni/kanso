// Kanso — timeline_geometry.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'dart:math' as math;

import '../../core/bridge/api/timeline_types.dart';
import '../models/data/timeline_drag.dart';
import '../models/data/timeline_grab.dart';

/// The least a bar is drawn wide, so one day at the quarter's zoom is seen.
const double timelineMinBar = 6;

/// How tall a bar is inside its row.
const double timelineBarHeight = 22;

/// The width of a round resize handle's touch target.
const double timelineHandleTarget = 44;

/// The width of the handle's drawn circle.
const double timelineHandleSize = 22;

/// How far outside a bar a touch still takes hold of it, so a one-day bar
/// at the quarter's zoom can be tapped.
const double timelineHitSlop = 10;

/// The days a bar over [span] covers once [grab] has gone [delta] days: an
/// edge stops at the other one, so the end is never before the start. The
/// same rule as the core's `dragged_span`.
(int, int) draggedSpan((int, int) span, TimelineGrab grab, int delta) {
  final (start, end) = span;
  return switch (grab) {
    TimelineGrab.body => (start + delta, end + delta),
    TimelineGrab.start => (math.min(start + delta, end), end),
    TimelineGrab.end => (start, math.max(end + delta, start)),
  };
}

/// What dragging [grab] by [delta] days writes; null when nothing moves.
/// The same rule as the core's `drag_edit`.
TimelineEdit? dragEdit((int, int) span, TimelineGrab grab, int delta) {
  final (start, end) = draggedSpan(span, grab, delta);
  if (start == span.$1 && end == span.$2) {
    return null;
  }
  return switch (grab) {
    TimelineGrab.body => TimelineEdit.move(days: delta),
    TimelineGrab.start => TimelineEdit.start(day: start),
    TimelineGrab.end => TimelineEdit.end(day: end),
  };
}

/// The day whose column holds [x] (from the left edge of the axis).
int dayAt(TimelineChart chart, double x) =>
    chart.firstDay + (x / chart.pxPerDay).floor();

/// The left edge of [day] on the axis.
double xOfDay(TimelineChart chart, int day) =>
    (day - chart.firstDay) * chart.pxPerDay;

/// The index of the row [y] falls in, or null below the last row.
int? rowIndexAt(TimelineChart chart, double y) {
  final rows = chart.rows;
  var low = 0;
  var high = rows.length;
  while (low < high) {
    final mid = (low + high) ~/ 2;
    if (rows[mid].y + rows[mid].height <= y) {
      low = mid + 1;
    } else {
      high = mid;
    }
  }
  if (low >= rows.length || rows[low].y > y) {
    return null;
  }
  return low;
}

/// The rows between [top] and [top] + [height], with one row of slack
/// either side: from (inclusive) and to (exclusive).
(int, int) visibleRowRange(TimelineChart chart, double top, double height) {
  final rows = chart.rows;
  var first = 0;
  var high = rows.length;
  while (first < high) {
    final mid = (first + high) ~/ 2;
    if (rows[mid].y + rows[mid].height <= top) {
      first = mid + 1;
    } else {
      high = mid;
    }
  }
  var last = first;
  while (last < rows.length && rows[last].y < top + height) {
    last++;
  }
  return (math.max(0, first - 1), math.min(rows.length, last + 1));
}

/// Whether row [row] has a bar that can be touched: a note with days.
bool hasBar(TimelineRow row) =>
    row.kind == TimelineRowKind.note &&
    row.firstDay != null &&
    row.lastDay != null;

/// Whether row [row]'s bar can be moved or resized: a bracket over children
/// can't (its span isn't its own dates).
bool canEditBar(TimelineRow row) => hasBar(row) && !row.bracket;

/// Whether row [row] can be resized by its ends: a milestone is one day.
bool canResizeBar(TimelineRow row) => canEditBar(row) && !row.milestone;

/// The bar of [row] as drawn, with [drag] applied when it is the dragged
/// one: (left edge, width).
(double, double) barBox(
  TimelineChart chart,
  TimelineRow row,
  TimelineDrag? drag,
) {
  final first = row.firstDay;
  final last = row.lastDay;
  if (first == null || last == null) {
    return (0, 0);
  }
  if (drag == null || drag.noteId != row.key) {
    return (row.x, row.width);
  }
  final (from, to) = draggedSpan((first, last), drag.grab, drag.delta);
  return (
    xOfDay(chart, from),
    math.max((to - from + 1) * chart.pxPerDay, timelineMinBar),
  );
}

/// The row [row] as it will be once [edit] is written, before the library
/// has been read again. Clearing the dates leaves it as it is: the read
/// moves it to the tray.
TimelineRow patchedRow(
  TimelineChart chart,
  TimelineRow row,
  TimelineEdit edit,
) {
  final first = row.firstDay;
  final last = row.lastDay;
  if (first == null || last == null) {
    return row;
  }
  final (from, to) = switch (edit) {
    TimelineEdit_Move(:final days) => (first + days, last + days),
    TimelineEdit_Start(:final day) => (math.min(day, last), last),
    TimelineEdit_End(:final day) => (first, math.max(day, first)),
    TimelineEdit_Set(:final day) => (day, day),
    TimelineEdit_Clear() => (first, last),
  };
  return TimelineRow(
    kind: row.kind,
    y: row.y,
    height: row.height,
    key: row.key,
    title: row.title,
    groupCount: row.groupCount,
    groupDone: row.groupDone,
    collapsed: row.collapsed,
    depth: row.depth,
    bracket: row.bracket,
    foldable: row.foldable,
    foldCount: row.foldCount,
    firstDay: from,
    lastDay: to,
    x: xOfDay(chart, from),
    width: math.max((to - from + 1) * chart.pxPerDay, timelineMinBar),
    priorityRank: row.priorityRank,
    priorityLabel: row.priorityLabel,
    milestone: row.milestone,
    done: row.done,
    blocked: row.blocked,
    blockedBy: row.blockedBy,
    progressDone: row.progressDone,
    progressTotal: row.progressTotal,
    color: row.color,
    bookId: row.bookId,
  );
}

/// The days a pinch of [ratio] (the fingers' distance now over their
/// distance when the zoom last changed) asks for: one step in when they
/// spread, one out when they close, none in between.
TimelineZoom? zoomForPinch(TimelineZoom current, double ratio) {
  const spread = 1.35;
  const close = 0.74;
  if (ratio >= spread) {
    return switch (current) {
      TimelineZoom.quarter => TimelineZoom.month,
      TimelineZoom.month => TimelineZoom.week,
      TimelineZoom.week => null,
    };
  }
  if (ratio <= close) {
    return switch (current) {
      TimelineZoom.week => TimelineZoom.month,
      TimelineZoom.month => TimelineZoom.quarter,
      TimelineZoom.quarter => null,
    };
  }
  return null;
}
