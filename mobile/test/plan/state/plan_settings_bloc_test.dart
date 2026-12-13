// Kanso — plan_settings_bloc_test.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/bridge/api/plan_types.dart';
import 'package:kanso/core/models/data/application_error.dart';
import 'package:kanso/core/models/data/load_status.dart';
import 'package:kanso/plan/state/plan_settings/plan_settings_bloc.dart';

import '../../helpers/fixture_plan_repository.dart';

Future<PlanSettingsBloc> started(FixturePlanRepository plan) async {
  final bloc = PlanSettingsBloc(plan);
  addTearDown(bloc.close);
  bloc.add(const PlanSettingsEvent.started('book:work'));
  await bloc.stream.firstWhere((state) => state.status == LoadStatus.ready);
  return bloc;
}

void main() {
  test('reads the rows and starts each pick from what the core says', () async {
    final bloc = await started(FixturePlanRepository());
    expect(bloc.state.picks[PlanRole.end], const PlanPick.key(key: 'due'));
    expect(bloc.state.picks[PlanRole.start], const PlanPick.unset());
    // A property that is gone is kept, so the row can say it is missing.
    expect(bloc.state.picks[PlanRole.parent], const PlanPick.key(key: 'epic'));
    expect(bloc.state.doneKey, 'stage');
    expect(bloc.state.doneValues, <String>['Done']);
  });

  test('a pick changes only its own role', () async {
    final bloc = await started(FixturePlanRepository());
    bloc.add(
      const PlanSettingsEvent.pickChanged(
        role: PlanRole.start,
        pick: PlanPick.new_(),
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.picks[PlanRole.start], const PlanPick.new_());
    expect(bloc.state.picks[PlanRole.end], const PlanPick.key(key: 'due'));
  });

  test(
    'done values are ticked and unticked, and clear with the select',
    () async {
      final bloc = await started(FixturePlanRepository());
      bloc.add(const PlanSettingsEvent.doneValueToggled('In progress'));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.doneValues, <String>['Done', 'In progress']);
      bloc.add(const PlanSettingsEvent.doneValueToggled('Done'));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.doneValues, <String>['In progress']);
      bloc.add(const PlanSettingsEvent.doneKeyChanged('priority'));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.doneKey, 'priority');
      expect(bloc.state.doneValues, isEmpty);
      bloc.add(const PlanSettingsEvent.doneKeyChanged(null));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.doneKey, isNull);
    },
  );

  test('the usual names set every row the core says', () async {
    final bloc = await started(FixturePlanRepository());
    bloc.add(const PlanSettingsEvent.usualNames());
    await bloc.stream.firstWhere(
      (state) => state.picks[PlanRole.start] == const PlanPick.new_(),
    );
    expect(bloc.state.picks.values.toSet(), <PlanPick>{const PlanPick.new_()});
  });

  test('save hands the core every row and closes the sheet', () async {
    final plan = FixturePlanRepository();
    final bloc = await started(plan);
    bloc
      ..add(
        const PlanSettingsEvent.pickChanged(
          role: PlanRole.start,
          pick: PlanPick.new_(),
        ),
      )
      ..add(const PlanSettingsEvent.saved());
    await bloc.stream.firstWhere((state) => state.saved);
    final draft = plan.saved!;
    expect(draft.picks.map((pick) => pick.role), <PlanRole>[
      for (final row in workPlanSettings().rows) row.role,
    ]);
    expect(
      draft.picks.firstWhere((pick) => pick.role == PlanRole.start).pick,
      const PlanPick.new_(),
    );
    expect(draft.doneKey, 'stage');
    expect(draft.doneValues, <String>['Done']);
  });

  test('a refused save keeps the sheet and says why', () async {
    final plan = FixturePlanRepository()
      ..refusal = "The property 'x' can't be the End: it isn't a date.";
    final bloc = await started(plan);
    bloc.add(const PlanSettingsEvent.saved());
    await bloc.stream.firstWhere((state) => state.error != null);
    expect(bloc.state.saved, isFalse);
    expect(bloc.state.saving, isFalse);
    expect(
      bloc.state.error,
      isA<InvalidError>().having(
        (error) => error.message,
        'message',
        "The property 'x' can't be the End: it isn't a date.",
      ),
    );
    // Changing a row clears the words.
    bloc.add(
      const PlanSettingsEvent.pickChanged(
        role: PlanRole.start,
        pick: PlanPick.unset(),
      ),
    );
    await bloc.stream.firstWhere((state) => state.error == null);
  });
}
