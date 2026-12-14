// Kanso — timeline_drag.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:freezed_annotation/freezed_annotation.dart';

import 'timeline_grab.dart';

part 'timeline_drag.freezed.dart';

/// A bar being dragged: which note, what is held and how many whole days it
/// has gone.
@freezed
abstract class TimelineDrag with _$TimelineDrag {
  const factory TimelineDrag({
    required String noteId,
    required TimelineGrab grab,
    required int delta,
  }) = _TimelineDrag;
}
