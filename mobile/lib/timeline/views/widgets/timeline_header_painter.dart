// Kanso — timeline_header_painter.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/bridge/api/timeline_types.dart';
import '../../../core/configs/kanso_colors.dart';

/// Paints the header of the Timeline: the months, then the days or weeks
/// under them, with Today marked. It paints only what is on the screen,
/// from the horizontal scroll [offset] it listens to, so a long axis costs
/// nothing to scroll.
class TimelineHeaderPainter extends CustomPainter {
  TimelineHeaderPainter({
    required this.chart,
    required this.offset,
    required this.colors,
    required this.style,
    required this.todayLabel,
  }) : super(repaint: offset);

  final TimelineChart chart;

  /// The chart's horizontal scroll controller.
  final ScrollController offset;
  final KansoColors colors;
  final TextStyle style;

  /// The word on today's mark.
  final String todayLabel;

  /// The height of one band: the months, and the days.
  static const double band = 22;

  /// The height of the whole header.
  static const double height = band * 2;

  @override
  void paint(Canvas canvas, Size size) {
    final scrolled = offset.hasClients ? offset.offset : 0.0;
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(-scrolled, 0);
    final left = scrolled - 80;
    final right = scrolled + size.width + 80;
    final line = Paint()
      ..color = colors.divider
      ..strokeWidth = 1;
    final wash = Paint()..color = colors.fill.withValues(alpha: 0.5);
    for (final tick in chart.monthTicks) {
      if (tick.x + tick.width < left || tick.x > right) {
        continue;
      }
      canvas.drawLine(
        Offset(tick.x, 0),
        Offset(tick.x, band),
        line,
      );
      // The name of a month stays at the left of the screen while the month
      // is under it, so it can be read wherever the chart is scrolled to.
      final start = math.max(tick.x, scrolled) + 6;
      _text(
        canvas,
        tick.label,
        start,
        0,
        tick.x + tick.width - start - 2,
        style.copyWith(fontWeight: FontWeight.w600, color: colors.text),
      );
    }
    final todayDay = chart.today;
    for (final tick in chart.dayTicks) {
      if (tick.x + tick.width < left || tick.x > right) {
        continue;
      }
      if (tick.weekend) {
        canvas.drawRect(
          Rect.fromLTWH(tick.x, band, tick.width, band),
          wash,
        );
      }
      canvas.drawLine(
        Offset(tick.x, band),
        Offset(tick.x, height),
        line,
      );
      final isToday =
          tick.day <= todayDay &&
          todayDay < tick.day + (chart.pxPerDay >= 40 ? 1 : 7);
      if (!isToday || chart.pxPerDay < 40) {
        _text(
          canvas,
          tick.label,
          tick.x + 3,
          band,
          tick.width - 3,
          style.copyWith(color: colors.textMuted, fontSize: 11),
        );
      }
    }
    // Today's mark: a pill with its name, centred on the day.
    final todayX = (todayDay - chart.firstDay + 0.5) * chart.pxPerDay;
    final label = TextPainter(
      text: TextSpan(
        text: todayLabel,
        style: style.copyWith(
          color: colors.buttonText,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final pill = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(todayX, band + band / 2),
        width: label.width + 14,
        height: band - 4,
      ),
      const Radius.circular(band),
    );
    canvas.drawRRect(pill, Paint()..color = colors.accent);
    label.paint(
      canvas,
      Offset(pill.left + 7, pill.top + (pill.height - label.height) / 2),
    );
    canvas
      ..restore()
      ..drawLine(
        const Offset(0, height - 0.5),
        Offset(size.width, height - 0.5),
        line,
      );
  }

  void _text(
    Canvas canvas,
    String text,
    double x,
    double top,
    double width,
    TextStyle style,
  ) {
    if (text.isEmpty || width < 12) {
      return;
    }
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: width);
    painter.paint(canvas, Offset(x, top + (band - painter.height) / 2));
  }

  @override
  bool shouldRepaint(TimelineHeaderPainter oldDelegate) =>
      oldDelegate.chart != chart ||
      oldDelegate.colors != colors ||
      oldDelegate.style != style ||
      oldDelegate.todayLabel != todayLabel;
}
