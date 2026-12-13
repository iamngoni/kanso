// Kanso — plan_settings_sheet_test.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/bridge/api/plan_types.dart';
import 'package:kanso/plan/views/widgets/plan_settings_sheet.dart';

import '../../helpers/fixture_plan_repository.dart';
import '../../helpers/pump.dart';
import 'plan_harness.dart';

Finder inSheet(String label) => find.descendant(
  of: find.byType(PlanSettingsSheet),
  matching: find.text(label),
);

/// A tall phone, so that the whole sheet is on the screen.
void tallPhone(WidgetTester tester) {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(393, 1400);
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('shows the title, the words of each row and the buttons', (
    tester,
  ) async {
    tallPhone(tester);
    usePlanRepository(FixturePlanRepository());
    await pumpKanso(tester, const PlanSettingsOpener());
    await openPlanSettings(tester);
    expect(inSheet('Plan settings'), findsOneWidget);
    expect(
      inSheet(
        "Which of this notebook's properties the board, Timeline and "
        'progress read.',
      ),
      findsOneWidget,
    );
    for (final label in <String>[
      'Start',
      'End',
      'Priority',
      'Blocked by',
      'Parent',
      'Milestone',
      'Done when',
    ]) {
      expect(inSheet(label), findsOneWidget, reason: label);
    }
    expect(inSheet('When work on a note begins.'), findsOneWidget);
    expect(inSheet('Yes marks a milestone.'), findsOneWidget);
    expect(
      inSheet(
        'Which values mean a note is finished. A completed status always '
        'counts.',
      ),
      findsOneWidget,
    );
    // What each row reads now, the retyped property as missing.
    expect(inSheet('due'), findsOneWidget);
    expect(inSheet('epic (missing)'), findsOneWidget);
    expect(inSheet('None'), findsNWidgets(2));
    expect(inSheet('Use the usual names'), findsOneWidget);
    expect(inSheet('Cancel'), findsOneWidget);
    expect(inSheet('Save'), findsOneWidget);
    // The done rule's values, with the one that counts ticked.
    expect(inSheet('Planned'), findsOneWidget);
    expect(inSheet('In progress'), findsOneWidget);
  });

  testWidgets('a row offers its properties, None and New property…', (
    tester,
  ) async {
    tallPhone(tester);
    usePlanRepository(FixturePlanRepository());
    await pumpKanso(tester, const PlanSettingsOpener());
    await openPlanSettings(tester);
    await tester.tap(inSheet('When a note is due.'));
    await tester.pumpAndSettle();
    expect(find.text('start-day'), findsOneWidget);
    expect(find.text('New property…'), findsOneWidget);
    // The picked row reads the key a new property will have.
    await tester.tap(find.text('New property…'));
    await tester.pumpAndSettle();
    expect(inSheet('due'), findsOneWidget);
    await tester.tap(inSheet('When work on a note begins.'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New property…'));
    await tester.pumpAndSettle();
    expect(inSheet('start'), findsOneWidget);
  });

  testWidgets('Use the usual names sets every row', (tester) async {
    tallPhone(tester);
    usePlanRepository(FixturePlanRepository());
    await pumpKanso(tester, const PlanSettingsOpener());
    await openPlanSettings(tester);
    await tester.tap(inSheet('Use the usual names'));
    await tester.pumpAndSettle();
    for (final key in <String>[
      'start',
      'due',
      'priority',
      'blocked-by',
      'parent',
      'milestone',
    ]) {
      expect(inSheet(key), findsOneWidget, reason: key);
    }
    expect(inSheet('epic (missing)'), findsNothing);
  });

  testWidgets('Save writes the rows and closes the sheet', (tester) async {
    final plan = FixturePlanRepository();
    tallPhone(tester);
    usePlanRepository(plan);
    await pumpKanso(tester, const PlanSettingsOpener());
    await openPlanSettings(tester);
    await tester.tap(inSheet('In progress'));
    await tester.pumpAndSettle();
    await tester.tap(inSheet('Save'));
    await tester.pumpAndSettle();
    expect(find.byType(PlanSettingsSheet), findsNothing);
    expect(plan.saved?.doneValues, <String>['Done', 'In progress']);
    expect(plan.saved?.doneKey, 'stage');
    expect(
      plan.saved?.picks.firstWhere((p) => p.role == PlanRole.end).pick,
      const PlanPick.key(key: 'due'),
    );
  });

  testWidgets('Cancel closes the sheet and writes nothing', (tester) async {
    final plan = FixturePlanRepository();
    tallPhone(tester);
    usePlanRepository(plan);
    await pumpKanso(tester, const PlanSettingsOpener());
    await openPlanSettings(tester);
    await tester.tap(inSheet('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(PlanSettingsSheet), findsNothing);
    expect(plan.saved, isNull);
  });

  testWidgets('a refusal is said under the rows and the sheet stays', (
    tester,
  ) async {
    final plan = FixturePlanRepository()
      ..refusal = "The property 'epic' can't be the Parent: it isn't text.";
    tallPhone(tester);
    usePlanRepository(plan);
    await pumpKanso(tester, const PlanSettingsOpener());
    await openPlanSettings(tester);
    await tester.tap(inSheet('Save'));
    await tester.pumpAndSettle();
    expect(find.byType(PlanSettingsSheet), findsOneWidget);
    expect(
      inSheet("The property 'epic' can't be the Parent: it isn't text."),
      findsOneWidget,
    );
  });
}
