// Kanso — timeline_bloc.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:dartz/dartz.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../core/bridge/api/timeline_types.dart';
import '../../../core/bridge/api/types.dart';
import '../../../core/models/data/application_error.dart';
import '../../../core/models/data/load_status.dart';
import '../../../core/models/repos/abs/haptics_repository.dart';
import '../../../core/models/repos/abs/library_repository.dart';
import '../../../core/state/undo_notice/undo_notice_bloc.dart';
import '../../../core/utils/debounce.dart';
import '../../models/data/timeline_notice.dart';
import '../../models/data/timeline_scroll.dart';
import '../../models/repos/abs/timeline_repository.dart';
import '../../utils/timeline_geometry.dart';

part 'timeline_bloc.freezed.dart';
part 'timeline_event.dart';
part 'timeline_state.dart';

/// How long the writes of a burst may be apart for the Timeline to be read
/// again once, after the last.
const Duration timelineDebounce = Duration(milliseconds: 100);

/// How far across the screen Today is put when the Timeline opens and when
/// Today is pressed.
const double timelineTodayAlign = 0.2;

/// A notebook's Timeline: its notes as bars over days, laid out by the
/// core, kept up to date as the library changes. A bar is moved, resized,
/// scheduled from the Unscheduled tray, cleared or marked done one change
/// at a time, each with the Undo notice.
@injectable
class TimelineBloc extends Bloc<TimelineEvent, TimelineState> {
  TimelineBloc(
    this._timeline,
    this._library,
    this._haptics,
    this._undoNotice,
  ) : super(const TimelineState()) {
    on<TimelineStartedEvent>(_onStarted, transformer: restartable());
    on<TimelineViewportChangedEvent>(
      (event, emit) async {
        if (event.minDays == state.minDays) {
          return;
        }
        emit(state.copyWith(minDays: event.minDays));
        await _read(emit);
      },
      transformer: restartable(),
    );
    on<TimelineZoomChangedEvent>((event, emit) async {
      if (event.zoom == state.zoom) {
        return;
      }
      emit(state.copyWith(zoom: event.zoom));
      await _read(emit, focusDay: event.focusDay ?? state.today);
    }, transformer: restartable());
    on<TimelineGroupChangedEvent>((event, emit) async {
      emit(state.copyWith(group: event.group, collapsed: const <String>[]));
      await _read(emit);
    }, transformer: restartable());
    on<TimelineChildrenToggledEvent>((event, emit) async {
      emit(state.copyWith(includeChildren: event.include));
      await _read(emit);
    }, transformer: restartable());
    on<TimelineFoldToggledEvent>((event, emit) async {
      final folded = state.collapsed.contains(event.key);
      emit(
        state.copyWith(
          collapsed: folded
              ? <String>[
                  for (final key in state.collapsed)
                    if (key != event.key) key,
                ]
              : <String>[...state.collapsed, event.key],
        ),
      );
      await _read(emit);
    }, transformer: restartable());
    on<TimelineTodayPressedEvent>((event, emit) {
      emit(
        state.copyWith(
          scroll: TimelineScroll(
            day: state.today,
            align: timelineTodayAlign,
            serial: ++_scrolls,
          ),
        ),
      );
    });
    on<TimelineChangesReceivedEvent>(
      (event, emit) => _read(emit),
      transformer: debounceRestartable<TimelineChangesReceivedEvent>(
        timelineDebounce,
      ),
    );
    on<TimelineRetriedEvent>((event, emit) async {
      emit(state.copyWith(status: LoadStatus.loading, error: null));
      await _read(emit);
    });
    on<TimelineSelectedEvent>(
      (event, emit) => emit(state.copyWith(selectedId: event.noteId)),
    );
    on<TimelineDatesChangedEvent>(_onDatesChanged, transformer: sequential());
    on<TimelineDoneMarkedEvent>(_onDoneMarked, transformer: sequential());
    on<TimelineNoticeDismissedEvent>(
      (event, emit) => emit(state.copyWith(notice: null)),
    );
  }

  final TimelineRepository _timeline;
  final LibraryRepository _library;
  final HapticsRepository _haptics;
  final UndoNoticeBloc _undoNotice;
  StreamSubscription<List<String>>? _changes;
  int _reading = 0;
  int _scrolls = 0;

  Future<void> _onStarted(
    TimelineStartedEvent event,
    Emitter<TimelineState> emit,
  ) async {
    emit(
      TimelineState(
        bookId: event.bookId,
        today: event.today,
        minDays: event.minDays,
      ),
    );
    await _changes?.cancel();
    _changes = _library.changes().listen(
      (ids) => add(TimelineEvent.changesReceived(ids)),
    );
    await _read(emit, focusDay: event.today, align: timelineTodayAlign);
  }

  /// Reads the Timeline. A reading that a later one overtook is dropped, so
  /// the state never goes back to older data. With [focusDay] the chart is
  /// asked to scroll there once it is shown.
  Future<void> _read(
    Emitter<TimelineState> emit, {
    int? focusDay,
    double align = 0.5,
  }) async {
    final bookId = state.bookId;
    if (bookId == null) {
      return;
    }
    final reading = ++_reading;
    final result = await _timeline.timeline(
      TimelineRequest(
        bookId: bookId,
        includeChildren: state.includeChildren,
        zoom: state.zoom,
        group: state.group,
        collapsed: state.collapsed,
        today: state.today,
        minDays: state.minDays,
      ),
    );
    if (reading != _reading || emit.isDone) {
      return;
    }
    result.fold(
      (error) => emit(
        state.chart == null
            ? state.copyWith(status: LoadStatus.failed, error: error)
            : state.copyWith(
                status: LoadStatus.ready,
                notice: TimelineNotice.failed,
              ),
      ),
      (chart) {
        final selected = state.selectedId;
        emit(
          state.copyWith(
            status: LoadStatus.ready,
            chart: chart,
            // A grouping the notebook no longer offers falls back to none.
            group: chart.group,
            error: null,
            selectedId:
                selected != null && chart.rows.any((row) => row.key == selected)
                ? selected
                : null,
            scroll: focusDay == null
                ? state.scroll
                : TimelineScroll(
                    day: focusDay,
                    align: align,
                    serial: ++_scrolls,
                  ),
          ),
        );
      },
    );
  }

  Future<void> _onDatesChanged(
    TimelineDatesChangedEvent event,
    Emitter<TimelineState> emit,
  ) async {
    _show(emit, event.noteId, event.edit);
    final result = await _timeline.move(event.noteId, event.edit);
    if (emit.isDone) {
      return;
    }
    await _after(result, emit);
  }

  Future<void> _onDoneMarked(
    TimelineDoneMarkedEvent event,
    Emitter<TimelineState> emit,
  ) async {
    final result = await _timeline.markDone(event.noteId);
    if (emit.isDone) {
      return;
    }
    await _after(result, emit);
  }

  /// Shows the dates of note [noteId] as [edit] will leave them, before the
  /// write is done and the Timeline read again, so a bar stays where it was
  /// dropped.
  void _show(Emitter<TimelineState> emit, String noteId, TimelineEdit edit) {
    final chart = state.chart;
    if (chart == null) {
      return;
    }
    emit(
      state.copyWith(
        chart: TimelineChart(
          bookId: chart.bookId,
          bookName: chart.bookName,
          zoom: chart.zoom,
          pxPerDay: chart.pxPerDay,
          firstDay: chart.firstDay,
          days: chart.days,
          width: chart.width,
          height: chart.height,
          today: chart.today,
          monthTicks: chart.monthTicks,
          dayTicks: chart.dayTicks,
          rows: <TimelineRow>[
            for (final row in chart.rows)
              row.key == noteId ? patchedRow(chart, row, edit) : row,
          ],
          arrows: chart.arrows,
          tray: chart.tray,
          groups: chart.groups,
          group: chart.group,
          empty: chart.empty,
          hasDates: chart.hasDates,
          truncated: chart.truncated,
        ),
      ),
    );
  }

  Future<void> _after(
    Either<ApplicationError, CardMoved> result,
    Emitter<TimelineState> emit,
  ) async {
    await result.fold(
      (error) async => emit(state.copyWith(notice: _noticeOf(error))),
      (moved) async {
        switch (moved) {
          case CardMoved_Changed(:final undo, :final message):
            if (undo != null) {
              _undoNotice.add(UndoNoticeEvent.shown(undo, message ?? ''));
            }
            emit(state.copyWith(notice: null));
            await _haptics.selection();
          case CardMoved_Unchanged():
            break;
          case CardMoved_Missing():
            emit(state.copyWith(notice: TimelineNotice.moved));
        }
      },
    );
    if (!emit.isDone) {
      await _read(emit);
    }
  }

  static TimelineNotice _noticeOf(ApplicationError error) =>
      error is LockedError ? TimelineNotice.locked : TimelineNotice.failed;

  @override
  Future<void> close() async {
    await _changes?.cancel();
    return super.close();
  }
}
