// Kanso — board_view_choice.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

/// What the board's view switcher offers: the notes by status, their tasks,
/// and, for a notebook, its Timeline, which opens on a page of its own.
enum BoardViewChoice {
  /// The notes as cards in columns.
  notes,

  /// The tasks as To do and Done.
  tasks,

  /// The notebook's notes as bars over days.
  timeline,
}
