// Kanso — timeline_grab.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

/// What a touch on a bar takes hold of.
enum TimelineGrab {
  /// The body: start and end move together.
  body,

  /// The left end: the start.
  start,

  /// The right end: the end.
  end,
}
