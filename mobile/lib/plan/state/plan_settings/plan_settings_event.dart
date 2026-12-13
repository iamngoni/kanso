// Kanso — plan_settings_event.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

part of 'plan_settings_bloc.dart';

@freezed
sealed class PlanSettingsEvent with _$PlanSettingsEvent {
  /// The sheet of notebook [bookId] was opened.
  const factory PlanSettingsEvent.started(String bookId) =
      PlanSettingsStartedEvent;

  /// The person picked what [role] reads.
  const factory PlanSettingsEvent.pickChanged({
    required PlanRole role,
    required PlanPick pick,
  }) = PlanSettingsPickChangedEvent;

  /// The person picked the select the done rule reads; null for none.
  const factory PlanSettingsEvent.doneKeyChanged(String? key) =
      PlanSettingsDoneKeyChangedEvent;

  /// The person ticked or unticked [value] as meaning done.
  const factory PlanSettingsEvent.doneValueToggled(String value) =
      PlanSettingsDoneValueToggledEvent;

  /// The person asked for "Use the usual names".
  const factory PlanSettingsEvent.usualNames() = PlanSettingsUsualNamesEvent;

  /// The person asked to save.
  const factory PlanSettingsEvent.saved() = PlanSettingsSavedEvent;
}
