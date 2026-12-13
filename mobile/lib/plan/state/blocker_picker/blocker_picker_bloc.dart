// Kanso — blocker_picker_bloc.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../core/bridge/api/plan_types.dart';
import '../../../core/utils/debounce.dart';
import '../../models/repos/abs/plan_repository.dart';

part 'blocker_picker_bloc.freezed.dart';
part 'blocker_picker_event.dart';
part 'blocker_picker_state.dart';

/// How long the typing may pause before the notes are searched.
const Duration blockerSearchDebounce = Duration(milliseconds: 120);

/// The notes the Add… picker offers while a title is typed: those with the
/// words in their title, other than the note itself.
@injectable
class BlockerPickerBloc extends Bloc<BlockerPickerEvent, BlockerPickerState> {
  BlockerPickerBloc(this._plan) : super(const BlockerPickerState()) {
    on<BlockerPickerStartedEvent>(_onStarted, transformer: restartable());
    on<BlockerPickerQueryChangedEvent>(
      _onQueryChanged,
      transformer: debounceRestartable<BlockerPickerQueryChangedEvent>(
        blockerSearchDebounce,
      ),
    );
  }

  Future<void> _onStarted(
    BlockerPickerStartedEvent event,
    Emitter<BlockerPickerState> emit,
  ) async {
    emit(BlockerPickerState(noteId: event.noteId));
    await _search(emit);
  }

  Future<void> _onQueryChanged(
    BlockerPickerQueryChangedEvent event,
    Emitter<BlockerPickerState> emit,
  ) async {
    emit(state.copyWith(query: event.query));
    await _search(emit);
  }

  Future<void> _search(Emitter<BlockerPickerState> emit) async {
    final id = state.noteId;
    if (id == null) {
      return;
    }
    final result = await _plan.noteChoices(id, state.query);
    if (emit.isDone) {
      return;
    }
    result.fold(
      (error) => emit(state.copyWith(loaded: true, choices: const [])),
      (choices) => emit(state.copyWith(loaded: true, choices: choices)),
    );
  }

  final PlanRepository _plan;
}
