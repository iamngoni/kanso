// Kanso — timeline_scroll.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:freezed_annotation/freezed_annotation.dart';

part 'timeline_scroll.freezed.dart';

/// A request to scroll the Timeline so [day] sits [align] of the way across
/// the screen (0 at the left edge, 0.5 in the middle). [serial] is new each
/// time, so asking for the same day twice scrolls twice.
@freezed
abstract class TimelineScroll with _$TimelineScroll {
  const factory TimelineScroll({
    required int day,
    required double align,
    required int serial,
  }) = _TimelineScroll;
}
