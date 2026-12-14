// Kanso — timeline_event.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

part of 'timeline_bloc.dart';

@freezed
sealed class TimelineEvent with _$TimelineEvent {
  /// The Timeline of notebook [bookId] was opened. [today] is the day number
  /// of today; [minDays] is how many days the screen shows at least, so the
  /// axis fills it.
  const factory TimelineEvent.started({
    required String bookId,
    required int today,
    required int minDays,
  }) = TimelineStartedEvent;

  /// The screen changed size: the axis must cover [minDays] days.
  const factory TimelineEvent.viewportChanged(int minDays) =
      TimelineViewportChangedEvent;

  /// The person chose how wide a day is. [focusDay] is the day to keep in
  /// the middle of the screen.
  const factory TimelineEvent.zoomChanged(TimelineZoom zoom, {int? focusDay}) =
      TimelineZoomChangedEvent;

  /// The person chose how the rows are grouped.
  const factory TimelineEvent.groupChanged(TimelineGroup group) =
      TimelineGroupChangedEvent;

  /// The person switched "Include notebooks inside".
  const factory TimelineEvent.childrenToggled({required bool include}) =
      TimelineChildrenToggledEvent;

  /// The person folded or unfolded the group or parent with [key].
  const factory TimelineEvent.foldToggled(String key) =
      TimelineFoldToggledEvent;

  /// The person pressed Today.
  const factory TimelineEvent.todayPressed() = TimelineTodayPressedEvent;

  /// The library changed, for these notes.
  const factory TimelineEvent.changesReceived(List<String> ids) =
      TimelineChangesReceivedEvent;

  /// The person asked to read the Timeline again.
  const factory TimelineEvent.retried() = TimelineRetriedEvent;

  /// The person selected the bar of note [noteId], or none.
  const factory TimelineEvent.selected(String? noteId) = TimelineSelectedEvent;

  /// The person changed the dates of note [noteId] by dragging, by a drop
  /// from Unscheduled, or by Clear dates.
  const factory TimelineEvent.datesChanged({
    required String noteId,
    required TimelineEdit edit,
  }) = TimelineDatesChangedEvent;

  /// The person marked note [noteId] done.
  const factory TimelineEvent.doneMarked(String noteId) =
      TimelineDoneMarkedEvent;

  /// The person has read the notice.
  const factory TimelineEvent.noticeDismissed() = TimelineNoticeDismissedEvent;
}
