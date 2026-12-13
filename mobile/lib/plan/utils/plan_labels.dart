// Kanso — plan_labels.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import '../../core/bridge/api/types.dart';
import '../../core/models/data/application_error.dart';
import '../../gen/l10n/app_localizations.dart';

/// The chip's words for a task's priority.
String taskPriorityLabel(AppLocalizations l10n, TaskPriority priority) {
  return switch (priority) {
    TaskPriority.high => l10n.taskPriorityHigh,
    TaskPriority.medium => l10n.taskPriorityMedium,
    TaskPriority.low => l10n.taskPriorityLow,
  };
}

/// A task priority's place in a list of options, as a note's priority chip
/// has it: 0 is the highest.
int taskPriorityRank(TaskPriority priority) {
  return switch (priority) {
    TaskPriority.high => 0,
    TaskPriority.medium => 1,
    TaskPriority.low => 2,
  };
}

/// The words for [error] under a plan form: the core's own when it refused
/// the change (it says which property cannot play which role), else
/// [fallback].
String planErrorWords(ApplicationError error, String fallback) {
  return switch (error) {
    InvalidError(:final message) => message,
    _ => fallback,
  };
}

/// What the order of a board's cards is called.
String boardOrderLabel(AppLocalizations l10n, BoardOrderChoice order) {
  return switch (order) {
    BoardOrderChoice.manual => l10n.boardOrderManual,
    BoardOrderChoice.priority => l10n.boardOrderPriority,
    BoardOrderChoice.end => l10n.boardOrderEnd,
  };
}
