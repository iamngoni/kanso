// Kanso — plan_settings_state.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

part of 'plan_settings_bloc.dart';

@freezed
abstract class PlanSettingsState with _$PlanSettingsState {
  const factory PlanSettingsState({
    /// The notebook the sheet is of; null until started.
    String? bookId,
    @Default(LoadStatus.loading) LoadStatus status,

    /// The rows as the core has them.
    PlanSettings? settings,

    /// What each role is set to now, edits included.
    @Default(<PlanRole, PlanPick>{}) Map<PlanRole, PlanPick> picks,

    /// The select the done rule reads now, and the values that count.
    String? doneKey,
    @Default(<String>[]) List<String> doneValues,

    /// Whether a save is under way.
    @Default(false) bool saving,

    /// Whether the save went through: the sheet closes.
    @Default(false) bool saved,

    /// Why reading or saving failed.
    ApplicationError? error,
  }) = _PlanSettingsState;
}
