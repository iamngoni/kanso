// Kanso — note_plan_section_test.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/bridge/api/plan_types.dart';
import 'package:kanso/plan/views/widgets/blocker_chip.dart';
import 'package:kanso/plan/views/widgets/note_plan_section.dart';

import '../../helpers/fixture_plan_repository.dart';
import '../../helpers/pump.dart';
import 'plan_harness.dart';

Future<void> show(
  WidgetTester tester,
  FixturePlanRepository plan, {
  bool readOnly = false,
}) async {
  usePlanRepository(plan);
  await pumpKanso(
    tester,
    Padding(
      padding: const EdgeInsets.all(16),
      child: NotePlanSection(noteId: 'note:build', readOnly: readOnly),
    ),
    settle: false,
  );
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('lists what the note waits for with its state, and Add…', (
    tester,
  ) async {
    await show(tester, FixturePlanRepository(notePlanValue: blockedNotePlan));
    expect(find.text('Blocked by'), findsOneWidget);
    expect(find.text('Blocking'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Add…'), findsOneWidget);
    expect(find.text('API contract'), findsOneWidget);
    expect(find.text('Legal sign-off'), findsOneWidget);
    // A note that does not exist is struck through.
    final missing = tester.widget<Text>(find.text('Legal sign-off'));
    expect(missing.style?.decoration, TextDecoration.lineThrough);
    final done = tester.widget<Text>(find.text('API contract'));
    expect(done.style?.decoration, isNull);
    expect(
      find.byTooltip('No note called “Legal sign-off”'),
      findsOneWidget,
    );
    expect(find.byType(BlockerChip), findsNWidgets(4));
    expect(
      find.text('Circular: Design review → Build the beta → Design review'),
      findsOneWidget,
    );
    expect(find.text('7 of 12 done'), findsOneWidget);
    expect(find.text('3 child notes, 9 tasks'), findsOneWidget);
  });

  testWidgets('draws nothing for a notebook with no plan', (tester) async {
    await show(tester, FixturePlanRepository());
    expect(find.text('Blocked by'), findsNothing);
    expect(find.text('Progress'), findsNothing);
  });

  testWidgets('read-only keeps the chips and takes Add… away', (tester) async {
    await show(
      tester,
      FixturePlanRepository(notePlanValue: blockedNotePlan),
      readOnly: true,
    );
    expect(find.text('API contract'), findsOneWidget);
    expect(find.text('Add…'), findsNothing);
    expect(find.bySemanticsLabel('Remove API contract'), findsNothing);
  });

  testWidgets('taking a blocker away asks the core', (tester) async {
    final plan = FixturePlanRepository(notePlanValue: blockedNotePlan);
    await show(tester, plan);
    await tester.tap(find.bySemanticsLabel('Remove API contract'));
    await tester.pumpAndSettle();
    expect(plan.calls, contains('removeBlocker note:build API contract'));
  });

  testWidgets('Add… searches the notes and links the one picked', (
    tester,
  ) async {
    final plan = FixturePlanRepository(
      notePlanValue: blockedNotePlan,
      choices: const <PlanNoteChoice>[
        PlanNoteChoice(id: 'note:ux', title: 'UX research', notebook: 'Work'),
        PlanNoteChoice(id: 'note:ops', title: 'Ops handover', notebook: 'Work'),
      ],
    );
    await show(tester, plan);
    await tester.tap(find.text('Add…'));
    await tester.pumpAndSettle();
    expect(find.text('Search notes'), findsOneWidget);
    expect(find.text('UX research'), findsOneWidget);
    expect(find.text('Ops handover'), findsOneWidget);
    await tester.tap(find.text('UX research'));
    await tester.pumpAndSettle();
    expect(plan.calls, contains('addBlocker note:build note:ux'));
    expect(find.text('Search notes'), findsNothing);
  });
}
