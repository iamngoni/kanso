// Kanso — timeline_notice.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

/// Why a change on the Timeline did not happen, for the line that says so.
enum TimelineNotice {
  /// The note changed in the meantime: the Timeline was read again.
  moved,

  /// The note is locked.
  locked,

  /// Anything else.
  failed,
}
