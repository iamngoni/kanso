// Kanso — timeline_state.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

part of 'timeline_bloc.dart';

@freezed
abstract class TimelineState with _$TimelineState {
  const factory TimelineState({
    /// The notebook the Timeline is of; null until started.
    String? bookId,
    @Default(LoadStatus.loading) LoadStatus status,

    /// Today, as a day number.
    @Default(0) int today,

    /// How many days the screen shows at least.
    @Default(30) int minDays,
    @Default(TimelineZoom.week) TimelineZoom zoom,
    @Default(TimelineGroup.none()) TimelineGroup group,

    /// Whether the notebooks inside are in the Timeline.
    @Default(true) bool includeChildren,

    /// The group keys and parent notes whose rows are folded.
    @Default(<String>[]) List<String> collapsed,

    /// The Timeline as the core laid it out.
    TimelineChart? chart,

    /// The note whose bar is selected.
    String? selectedId,

    /// Where the chart should scroll to, once; the view acts on a new one.
    TimelineScroll? scroll,

    /// Why the last change did not happen.
    TimelineNotice? notice,

    /// Why the Timeline could not be read.
    ApplicationError? error,
  }) = _TimelineState;
}
