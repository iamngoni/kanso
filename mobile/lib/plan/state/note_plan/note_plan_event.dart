// Kanso — note_plan_event.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

part of 'note_plan_bloc.dart';

@freezed
sealed class NotePlanEvent with _$NotePlanEvent {
  /// The plan of note [noteId] was asked for.
  const factory NotePlanEvent.started(String noteId) = NotePlanStartedEvent;

  /// The library wrote [ids]: read the plan again, once the writes of a
  /// burst have stopped.
  const factory NotePlanEvent.changesReceived(List<String> ids) =
      NotePlanChangesReceivedEvent;

  /// The person picked note [blockerId] as one this note waits for.
  const factory NotePlanEvent.blockerAdded(String blockerId) =
      NotePlanBlockerAddedEvent;

  /// The person took away the link to the note called [title].
  const factory NotePlanEvent.blockerRemoved(String title) =
      NotePlanBlockerRemovedEvent;

  /// The person has read that a change did not work.
  const factory NotePlanEvent.failureDismissed() =
      NotePlanFailureDismissedEvent;
}
