// Kanso — blocker_picker_event.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

part of 'blocker_picker_bloc.dart';

@freezed
sealed class BlockerPickerEvent with _$BlockerPickerEvent {
  /// The picker was opened for note [noteId].
  const factory BlockerPickerEvent.started(String noteId) =
      BlockerPickerStartedEvent;

  /// The person typed [query] in the search field.
  const factory BlockerPickerEvent.queryChanged(String query) =
      BlockerPickerQueryChangedEvent;
}
