// Kanso — note_plan_bloc_test.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/bridge/api/plan_types.dart';
import 'package:kanso/plan/state/blocker_picker/blocker_picker_bloc.dart';
import 'package:kanso/plan/state/note_plan/note_plan_bloc.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixture_plan_repository.dart';
import '../../helpers/mock_repositories.dart';

void main() {
  late FixturePlanRepository plan;
  late MockLibraryRepository library;
  late StreamController<List<String>> changes;

  setUp(() {
    plan = FixturePlanRepository(notePlanValue: blockedNotePlan);
    library = MockLibraryRepository();
    changes = StreamController<List<String>>.broadcast();
    addTearDown(changes.close);
    when(() => library.changes()).thenAnswer((_) => changes.stream);
  });

  test('reads the note plan once started', () async {
    final bloc = NotePlanBloc(plan, library);
    addTearDown(bloc.close);
    bloc.add(const NotePlanEvent.started('note:build'));
    await bloc.stream.firstWhere((state) => state.loaded);
    expect(bloc.state.plan, blockedNotePlan);
  });

  test('a notebook with no plan has none to show', () async {
    plan.notePlanValue = null;
    final bloc = NotePlanBloc(plan, library);
    addTearDown(bloc.close);
    bloc.add(const NotePlanEvent.started('note:plain'));
    await bloc.stream.firstWhere((state) => state.loaded);
    expect(bloc.state.plan, isNull);
  });

  test('reads again when the library changes', () async {
    final bloc = NotePlanBloc(plan, library);
    addTearDown(bloc.close);
    bloc.add(const NotePlanEvent.started('note:build'));
    await bloc.stream.firstWhere((state) => state.loaded);
    plan.notePlanValue = null;
    changes.add(<String>['note:design']);
    await bloc.stream.firstWhere((state) => state.plan == null);
  });

  test('adding and removing a blocker asks the core and reads again', () async {
    final bloc = NotePlanBloc(plan, library);
    addTearDown(bloc.close);
    bloc.add(const NotePlanEvent.started('note:build'));
    await bloc.stream.firstWhere((state) => state.loaded);
    bloc
      ..add(const NotePlanEvent.blockerAdded('note:design'))
      ..add(const NotePlanEvent.blockerRemoved('API contract'));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(
      plan.calls,
      containsAllInOrder(<String>[
        'addBlocker note:build note:design',
        'removeBlocker note:build API contract',
      ]),
    );
    expect(plan.calls.where((call) => call.startsWith('notePlan')).length, 3);
  });

  test(
    'the picker offers the notes with the typed words in their title',
    () async {
      plan.choices = const <PlanNoteChoice>[
        PlanNoteChoice(id: 'a', title: 'API contract', notebook: 'Work'),
        PlanNoteChoice(id: 'b', title: 'Design review', notebook: 'Work'),
      ];
      final bloc = BlockerPickerBloc(plan);
      addTearDown(bloc.close);
      bloc.add(const BlockerPickerEvent.started('note:build'));
      await bloc.stream.firstWhere((state) => state.loaded);
      expect(bloc.state.choices.length, 2);
      bloc.add(const BlockerPickerEvent.queryChanged('design'));
      await bloc.stream.firstWhere(
        (state) => state.query == 'design' && state.choices.length == 1,
      );
      expect(bloc.state.choices.single.title, 'Design review');
    },
  );
}
