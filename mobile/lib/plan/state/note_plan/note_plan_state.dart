// Kanso — note_plan_state.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

part of 'note_plan_bloc.dart';

@freezed
abstract class NotePlanState with _$NotePlanState {
  const factory NotePlanState({
    /// The note the plan is of; null until started.
    String? noteId,

    /// Whether the plan has been read once.
    @Default(false) bool loaded,

    /// The plan; null while the note's notebook has none.
    NotePlan? plan,

    /// Why the last change did not work, until it is dismissed.
    ApplicationError? failure,
  }) = _NotePlanState;
}
