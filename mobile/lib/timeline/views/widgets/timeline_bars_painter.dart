// Kanso — timeline_bars_painter.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/bridge/api/timeline_types.dart';
import '../../../core/configs/kanso_colors.dart';
import '../../models/data/timeline_drag.dart';
import '../../utils/timeline_geometry.dart';

/// Paints everything on the Timeline's canvas: the columns of the days, the
/// bands of the groups, the today line, the arrows and the bars.
///
/// It draws only the rows and days in the visible part of the canvas, and
/// repaints without rebuilding a widget when a bar is being dragged or a day
/// is hovered, so the chart stays smooth however many notes it holds.
class TimelineBarsPainter extends CustomPainter {
  TimelineBarsPainter({
    required this.chart,
    required this.colors,
    required this.style,
    required this.selectedId,
    required this.drag,
    required this.hoverDay,
  }) : super(repaint: Listenable.merge(<Listenable>[drag, hoverDay]));

  final TimelineChart chart;
  final KansoColors colors;

  /// The text of a bar's label.
  final TextStyle style;
  final String? selectedId;

  /// The bar being dragged, if any.
  final ValueListenable<TimelineDrag?> drag;

  /// The day a note from Unscheduled is held over, if any.
  final ValueListenable<int?> hoverDay;

  final Map<String, TextPainter> _labels = <String, TextPainter>{};

  /// How round a bar's corners are.
  static const double radius = 6;

  @override
  void paint(Canvas canvas, Size size) {
    final clip = canvas.getLocalClipBounds();
    _columns(canvas, clip, size.height);
    final (from, to) = visibleRowRange(chart, clip.top, clip.height);
    for (var i = from; i < to; i++) {
      final row = chart.rows[i];
      if (row.kind == TimelineRowKind.group) {
        canvas.drawRect(
          Rect.fromLTWH(clip.left, row.y, clip.width, row.height),
          Paint()..color = colors.fill.withValues(alpha: 0.5),
        );
      }
    }
    _hover(canvas, clip, size.height);
    _todayLine(canvas, size.height);
    _arrows(canvas, clip);
    final dragging = drag.value;
    for (var i = from; i < to; i++) {
      final row = chart.rows[i];
      if (hasBar(row)) {
        _bar(canvas, row, dragging);
      }
    }
  }

  /// The weekends and week lines of the days on the screen.
  void _columns(Canvas canvas, Rect clip, double height) {
    final px = chart.pxPerDay;
    final first = math.max(chart.firstDay, dayAt(chart, clip.left));
    final last = math.min(
      chart.firstDay + chart.days,
      dayAt(chart, clip.right) + 1,
    );
    final line = Paint()
      ..color = colors.divider.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    final wash = Paint()..color = colors.fill.withValues(alpha: 0.35);
    for (var day = first; day < last; day++) {
      // 1970-01-01 was a Thursday: 0 is Monday.
      final weekday = (day + 3) % 7;
      final x = xOfDay(chart, day);
      if (px >= 40) {
        if (weekday >= 5) {
          canvas.drawRect(Rect.fromLTWH(x, 0, px, height), wash);
        }
        canvas.drawLine(Offset(x, 0), Offset(x, height), line);
      } else if (weekday == 0) {
        canvas.drawLine(Offset(x, 0), Offset(x, height), line);
      }
    }
  }

  void _hover(Canvas canvas, Rect clip, double height) {
    final day = hoverDay.value;
    if (day == null) {
      return;
    }
    canvas.drawRect(
      Rect.fromLTWH(xOfDay(chart, day), 0, chart.pxPerDay, height),
      Paint()..color = colors.accent.withValues(alpha: 0.18),
    );
  }

  void _todayLine(Canvas canvas, double height) {
    final x = (chart.today - chart.firstDay + 0.5) * chart.pxPerDay;
    canvas.drawLine(
      Offset(x, 0),
      Offset(x, height),
      Paint()
        ..color = colors.accent
        ..strokeWidth = 1.5,
    );
  }

  void _arrows(Canvas canvas, Rect clip) {
    for (final arrow in chart.arrows) {
      final points = arrow.points;
      if (points.length < 2) {
        continue;
      }
      var low = points.first.x;
      var high = points.first.x;
      for (final point in points) {
        low = math.min(low, point.x);
        high = math.max(high, point.x);
      }
      if (high < clip.left - 12 || low > clip.right + 12) {
        continue;
      }
      final linked =
          selectedId != null &&
          (arrow.blockedId == selectedId || arrow.blockerId == selectedId);
      final color = arrow.conflict ? colors.danger : colors.textMuted;
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = linked ? 2 : 1.4
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round;
      final path = Path()..moveTo(points.first.x, points.first.y);
      for (var i = 1; i < points.length; i++) {
        path.lineTo(points[i].x, points[i].y);
      }
      canvas.drawPath(path, paint);
      final tip = points.last;
      final before = points[points.length - 2];
      final angle = math.atan2(tip.y - before.y, tip.x - before.x);
      final head = Path()
        ..moveTo(tip.x, tip.y)
        ..lineTo(
          tip.x - 7 * math.cos(angle - 0.45),
          tip.y - 7 * math.sin(angle - 0.45),
        )
        ..lineTo(
          tip.x - 7 * math.cos(angle + 0.45),
          tip.y - 7 * math.sin(angle + 0.45),
        )
        ..close();
      canvas.drawPath(head, Paint()..color = color);
    }
  }

  Color _fillOf(TimelineRow row) =>
      row.color == null ? colors.accent : Color(0xFF000000 | row.color!);

  Color _stripeOf(TimelineRow row) => switch (row.priorityRank) {
    null => Colors.transparent,
    0 => colors.danger,
    1 => colors.warning,
    _ => colors.textMuted,
  };

  void _bar(Canvas canvas, TimelineRow row, TimelineDrag? dragging) {
    final dragged = dragging != null && dragging.noteId == row.key;
    final (x, width) = barBox(chart, row, dragging);
    final top = row.y + (row.height - timelineBarHeight) / 2;
    final fade = row.done ? 0.45 : 1.0;
    final base = _fillOf(row);
    if (dragged) {
      // Where it was, as an outline.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(row.x, top, row.width, timelineBarHeight),
          const Radius.circular(radius),
        ),
        Paint()
          ..color = base.withValues(alpha: 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }
    final selected = row.key == selectedId;
    if (row.bracket) {
      _bracket(canvas, row, x, width, top, base, selected);
    } else if (row.milestone) {
      _milestone(canvas, row, x, width, base, fade, selected);
    } else {
      _plain(canvas, row, x, width, top, base, fade, selected, dragged);
    }
  }

  void _plain(
    Canvas canvas,
    TimelineRow row,
    double x,
    double width,
    double top,
    Color base,
    double fade,
    bool selected,
    bool dragged,
  ) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(x, top, width, timelineBarHeight),
      const Radius.circular(radius),
    );
    if (dragged) {
      canvas.drawShadow(Path()..addRRect(rect), Colors.black, 4, true);
    }
    canvas
      ..save()
      ..clipRRect(rect)
      ..drawRRect(
        rect,
        Paint()..color = base.withValues(alpha: 0.3 * fade),
      );
    if (row.progressTotal > 0) {
      final share = (row.progressDone / row.progressTotal).clamp(0.0, 1.0);
      canvas.drawRect(
        Rect.fromLTWH(x, top, width * share, timelineBarHeight),
        Paint()..color = base.withValues(alpha: 0.7 * fade),
      );
    }
    if (row.blocked) {
      final hatch = Paint()
        ..color = colors.textSecondary.withValues(alpha: 0.45 * fade)
        ..strokeWidth = 1.2;
      for (var h = x - timelineBarHeight; h < x + width; h += 6) {
        canvas.drawLine(
          Offset(h, top + timelineBarHeight),
          Offset(h + timelineBarHeight, top),
          hatch,
        );
      }
    }
    final stripe = _stripeOf(row);
    if (stripe != Colors.transparent) {
      canvas.drawRect(
        Rect.fromLTWH(x, top, 3, timelineBarHeight),
        Paint()..color = stripe,
      );
    }
    canvas
      ..restore()
      ..drawRRect(
        rect,
        Paint()
          ..color = base.withValues(alpha: 0.65 * fade)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    if (selected) {
      canvas.drawRRect(
        rect.inflate(1.5),
        Paint()
          ..color = colors.accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
    var labelLeft = x + width + 6;
    var labelColor = colors.textSecondary;
    var room = 160.0;
    if (row.blocked && width >= 36) {
      _hourglass(
        canvas,
        Offset(x + width - 11, top + timelineBarHeight / 2),
        colors.text.withValues(alpha: 0.75 * fade),
      );
    }
    if (width >= 72) {
      labelLeft = x + 10;
      labelColor = colors.text;
      room = width - 30;
    }
    _label(
      canvas,
      row,
      labelLeft,
      top,
      room,
      labelColor.withValues(alpha: fade < 1 ? 0.7 : 1),
    );
  }

  void _bracket(
    Canvas canvas,
    TimelineRow row,
    double x,
    double width,
    double top,
    Color base,
    bool selected,
  ) {
    final mid = top + timelineBarHeight / 2;
    final paint = Paint()..color = base.withValues(alpha: 0.85);
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, mid - 2, width, 4),
          const Radius.circular(2),
        ),
        paint,
      )
      ..drawRect(Rect.fromLTWH(x, mid - 2, 3, 9), paint)
      ..drawRect(Rect.fromLTWH(x + width - 3, mid - 2, 3, 9), paint);
    if (selected) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x - 2, mid - 4, width + 4, 13),
          const Radius.circular(4),
        ),
        Paint()
          ..color = colors.accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
    _label(
      canvas,
      row,
      x + width + 6,
      top,
      160,
      colors.textSecondary,
    );
  }

  void _milestone(
    Canvas canvas,
    TimelineRow row,
    double x,
    double width,
    Color base,
    double fade,
    bool selected,
  ) {
    final centre = Offset(x + width / 2, row.y + row.height / 2);
    final path = Path()
      ..moveTo(centre.dx, centre.dy - 10)
      ..lineTo(centre.dx + 10, centre.dy)
      ..lineTo(centre.dx, centre.dy + 10)
      ..lineTo(centre.dx - 10, centre.dy)
      ..close();
    canvas.drawPath(path, Paint()..color = base.withValues(alpha: fade));
    if (selected) {
      canvas.drawPath(
        path,
        Paint()
          ..color = colors.accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }
    _label(
      canvas,
      row,
      centre.dx + 15,
      row.y + (row.height - timelineBarHeight) / 2,
      180,
      colors.text.withValues(alpha: fade < 1 ? 0.7 : 1),
      suffix: row.progressTotal > 0
          ? '  ${row.progressDone}/${row.progressTotal}'
          : null,
    );
  }

  /// An hourglass: the mark of a note that waits for another.
  void _hourglass(Canvas canvas, Offset centre, Color color) {
    const half = 4.5;
    final path = Path()
      ..moveTo(centre.dx - half, centre.dy - half)
      ..lineTo(centre.dx + half, centre.dy - half)
      ..lineTo(centre.dx, centre.dy)
      ..lineTo(centre.dx + half, centre.dy + half)
      ..lineTo(centre.dx - half, centre.dy + half)
      ..lineTo(centre.dx, centre.dy)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _label(
    Canvas canvas,
    TimelineRow row,
    double left,
    double top,
    double room,
    Color color, {
    String? suffix,
  }) {
    if (room < 24) {
      return;
    }
    final key = '${row.key}|${room.round()}|${color.toARGB32()}|$suffix';
    var painter = _labels[key];
    if (painter == null) {
      painter = TextPainter(
        text: TextSpan(
          text: '${row.title}${suffix ?? ''}',
          style: style.copyWith(
            color: color,
            decoration: row.done ? TextDecoration.lineThrough : null,
            decorationColor: color,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: room);
      _labels[key] = painter;
    }
    painter.paint(
      canvas,
      Offset(left, top + (timelineBarHeight - painter.height) / 2),
    );
  }

  @override
  bool shouldRepaint(TimelineBarsPainter oldDelegate) =>
      !identical(oldDelegate.chart, chart) ||
      oldDelegate.colors != colors ||
      oldDelegate.style != style ||
      oldDelegate.selectedId != selectedId;
}
