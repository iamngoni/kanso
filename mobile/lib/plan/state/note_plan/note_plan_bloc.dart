// Kanso — note_plan_bloc.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:clock/clock.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../core/bridge/api/plan_types.dart';
import '../../../core/models/data/application_error.dart';
import '../../../core/models/repos/abs/library_repository.dart';
import '../../../core/utils/debounce.dart';
import '../../models/repos/abs/plan_repository.dart';

part 'note_plan_bloc.freezed.dart';
part 'note_plan_event.dart';
part 'note_plan_state.dart';

/// How long the writes of a burst may be apart for the plan to be read
/// again once, after the last.
const Duration notePlanDebounce = Duration(milliseconds: 150);

/// What a note's notebook plan says of it: what it waits for, what waits
/// for it and how much of its work is done, kept up to date as the library
/// changes, and changed by adding or taking away what it waits for.
@injectable
class NotePlanBloc extends Bloc<NotePlanEvent, NotePlanState> {
  NotePlanBloc(this._plan, this._library) : super(const NotePlanState()) {
    on<NotePlanStartedEvent>(_onStarted, transformer: restartable());
    on<NotePlanChangesReceivedEvent>(
      (event, emit) => _read(emit),
      transformer: debounceRestartable<NotePlanChangesReceivedEvent>(
        notePlanDebounce,
      ),
    );
    on<NotePlanBlockerAddedEvent>(_onAdded, transformer: sequential());
    on<NotePlanBlockerRemovedEvent>(_onRemoved, transformer: sequential());
    on<NotePlanFailureDismissedEvent>(
      (event, emit) => emit(state.copyWith(failure: null)),
    );
  }

  Future<void> _onStarted(
    NotePlanStartedEvent event,
    Emitter<NotePlanState> emit,
  ) async {
    emit(NotePlanState(noteId: event.noteId));
    await _changes?.cancel();
    _changes = _library.changes().listen(
      (ids) => add(NotePlanEvent.changesReceived(ids)),
    );
    await _read(emit);
  }

  Future<void> _read(Emitter<NotePlanState> emit) async {
    final id = state.noteId;
    if (id == null) {
      return;
    }
    final reading = ++_reading;
    final result = await _plan.notePlan(id);
    if (reading != _reading || emit.isDone) {
      return;
    }
    result.fold(
      // A failed read leaves what was shown: the section is a nicety.
      (error) {},
      (plan) => emit(state.copyWith(plan: plan, loaded: true)),
    );
  }

  Future<void> _onAdded(
    NotePlanBlockerAddedEvent event,
    Emitter<NotePlanState> emit,
  ) async {
    final id = state.noteId;
    if (id == null) {
      return;
    }
    final result = await _plan.addBlocker(
      id,
      event.blockerId,
      clock.now().millisecondsSinceEpoch,
    );
    await _settle(result.swap().toOption().toNullable(), emit);
  }

  Future<void> _onRemoved(
    NotePlanBlockerRemovedEvent event,
    Emitter<NotePlanState> emit,
  ) async {
    final id = state.noteId;
    if (id == null) {
      return;
    }
    final result = await _plan.removeBlocker(
      id,
      event.title,
      clock.now().millisecondsSinceEpoch,
    );
    await _settle(result.swap().toOption().toNullable(), emit);
  }

  /// Notes a failure, if there was one, and reads the plan again.
  Future<void> _settle(
    ApplicationError? failure,
    Emitter<NotePlanState> emit,
  ) async {
    if (emit.isDone) {
      return;
    }
    emit(state.copyWith(failure: failure));
    await _read(emit);
  }

  @override
  Future<void> close() async {
    await _changes?.cancel();
    return super.close();
  }

  final PlanRepository _plan;
  final LibraryRepository _library;
  StreamSubscription<List<String>>? _changes;
  int _reading = 0;
}
