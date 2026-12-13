// Kanso — blocker_picker_state.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

part of 'blocker_picker_bloc.dart';

@freezed
abstract class BlockerPickerState with _$BlockerPickerState {
  const factory BlockerPickerState({
    /// The note whose blocked-by is being picked; null until started.
    String? noteId,

    /// What was typed.
    @Default('') String query,

    /// Whether the notes have been read once.
    @Default(false) bool loaded,

    /// The notes with the typed words in their title.
    @Default(<PlanNoteChoice>[]) List<PlanNoteChoice> choices,
  }) = _BlockerPickerState;
}
