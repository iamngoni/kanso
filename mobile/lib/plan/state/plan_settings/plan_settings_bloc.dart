// Kanso — plan_settings_bloc.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../core/bridge/api/plan_types.dart';
import '../../../core/models/data/application_error.dart';
import '../../../core/models/data/load_status.dart';
import '../../models/repos/abs/plan_repository.dart';

part 'plan_settings_bloc.freezed.dart';
part 'plan_settings_event.dart';
part 'plan_settings_state.dart';

/// The Plan settings sheet of a notebook: its rows as the core has them,
/// what the person has changed since, and the save.
///
/// Nothing is written until [PlanSettingsSavedEvent]; the core then writes
/// the plan fields and the properties the "New property…" rows make in one
/// go, or refuses with the words the sheet shows under its rows.
@injectable
class PlanSettingsBloc extends Bloc<PlanSettingsEvent, PlanSettingsState> {
  PlanSettingsBloc(this._plan) : super(const PlanSettingsState()) {
    on<PlanSettingsStartedEvent>(_onStarted, transformer: restartable());
    on<PlanSettingsPickChangedEvent>(_onPickChanged);
    on<PlanSettingsDoneKeyChangedEvent>(_onDoneKeyChanged);
    on<PlanSettingsDoneValueToggledEvent>(_onDoneValueToggled);
    on<PlanSettingsUsualNamesEvent>(_onUsualNames, transformer: droppable());
    on<PlanSettingsSavedEvent>(_onSaved, transformer: droppable());
  }

  Future<void> _onStarted(
    PlanSettingsStartedEvent event,
    Emitter<PlanSettingsState> emit,
  ) async {
    emit(PlanSettingsState(bookId: event.bookId));
    final result = await _plan.settings(event.bookId);
    if (emit.isDone) {
      return;
    }
    result.fold(
      (error) => emit(
        state.copyWith(status: LoadStatus.failed, error: error),
      ),
      (settings) => emit(
        state.copyWith(
          status: LoadStatus.ready,
          settings: settings,
          picks: <PlanRole, PlanPick>{
            for (final row in settings.rows)
              row.role: row.key == null
                  ? const PlanPick.unset()
                  : PlanPick.key(key: row.key!),
          },
          doneKey: settings.done.key,
          doneValues: settings.done.values,
        ),
      ),
    );
  }

  void _onPickChanged(
    PlanSettingsPickChangedEvent event,
    Emitter<PlanSettingsState> emit,
  ) {
    emit(
      state.copyWith(
        picks: <PlanRole, PlanPick>{...state.picks, event.role: event.pick},
        error: null,
      ),
    );
  }

  void _onDoneKeyChanged(
    PlanSettingsDoneKeyChangedEvent event,
    Emitter<PlanSettingsState> emit,
  ) {
    if (event.key == state.doneKey) {
      return;
    }
    emit(
      state.copyWith(
        doneKey: event.key,
        doneValues: const <String>[],
        error: null,
      ),
    );
  }

  void _onDoneValueToggled(
    PlanSettingsDoneValueToggledEvent event,
    Emitter<PlanSettingsState> emit,
  ) {
    final values = state.doneValues.contains(event.value)
        ? <String>[
            for (final value in state.doneValues)
              if (value != event.value) value,
          ]
        : <String>[...state.doneValues, event.value];
    emit(state.copyWith(doneValues: values, error: null));
  }

  Future<void> _onUsualNames(
    PlanSettingsUsualNamesEvent event,
    Emitter<PlanSettingsState> emit,
  ) async {
    final bookId = state.bookId;
    if (bookId == null) {
      return;
    }
    final result = await _plan.usualNames(bookId);
    if (emit.isDone) {
      return;
    }
    result.fold(
      (error) => emit(state.copyWith(error: error)),
      (draft) => emit(
        state.copyWith(
          picks: <PlanRole, PlanPick>{
            ...state.picks,
            for (final pick in draft.picks) pick.role: pick.pick,
          },
          error: null,
        ),
      ),
    );
  }

  Future<void> _onSaved(
    PlanSettingsSavedEvent event,
    Emitter<PlanSettingsState> emit,
  ) async {
    final bookId = state.bookId;
    final settings = state.settings;
    if (bookId == null || settings == null) {
      return;
    }
    emit(state.copyWith(saving: true, error: null));
    final result = await _plan.save(
      bookId,
      PlanDraft(
        picks: <PlanRolePick>[
          for (final row in settings.rows)
            PlanRolePick(
              role: row.role,
              pick: state.picks[row.role] ?? const PlanPick.unset(),
            ),
        ],
        doneKey: state.doneKey,
        doneValues: state.doneValues,
      ),
    );
    if (emit.isDone) {
      return;
    }
    emit(
      result.fold(
        (error) => state.copyWith(saving: false, error: error),
        (_) => state.copyWith(saving: false, saved: true),
      ),
    );
  }

  final PlanRepository _plan;
}
