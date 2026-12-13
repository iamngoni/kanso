// Kanso — plan_harness.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/board/views/widgets/board_column_view.dart';
import 'package:kanso/core/bridge/api/plan_types.dart';
import 'package:kanso/core/bridge/api/types.dart';
import 'package:kanso/core/configs/kanso_spacing.dart';
import 'package:kanso/core/utils/context_extensions.dart';
import 'package:kanso/core/views/widgets/kanso_button.dart';
import 'package:kanso/injection.dart';
import 'package:kanso/plan/state/blocker_picker/blocker_picker_bloc.dart';
import 'package:kanso/plan/state/note_plan/note_plan_bloc.dart';
import 'package:kanso/plan/state/plan_settings/plan_settings_bloc.dart';
import 'package:kanso/plan/views/widgets/plan_settings_sheet.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixture_plan_repository.dart';
import '../../helpers/mock_repositories.dart';

/// Makes [plan] the plan repository the plan BLoCs of the app are over, for
/// a test.
void usePlanRepository(FixturePlanRepository plan) {
  final library = MockLibraryRepository();
  when(library.changes).thenAnswer((_) => const Stream<List<String>>.empty());
  void swap<T extends Object>(T Function() make) {
    if (getIt.isRegistered<T>()) {
      getIt.unregister<T>();
    }
    getIt.registerFactory<T>(make);
    addTearDown(() {
      if (getIt.isRegistered<T>()) {
        getIt.unregister<T>();
      }
    });
  }

  swap<PlanSettingsBloc>(() => PlanSettingsBloc(plan));
  swap<NotePlanBloc>(() => NotePlanBloc(plan, library));
  swap<BlockerPickerBloc>(() => BlockerPickerBloc(plan));
}

/// A page with a button that opens Plan settings of notebook "Work".
class PlanSettingsOpener extends StatelessWidget {
  const PlanSettingsOpener({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(KansoSpacing.md),
        child: KansoButton(
          label: 'Open',
          onPressed: () => PlanSettingsSheet.show(context, 'book:work'),
        ),
      ),
    );
  }
}

/// Opens the sheet [PlanSettingsOpener] has.
Future<void> openPlanSettings(WidgetTester tester) async {
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

const BoardCard _build = BoardCard(
  key: CardKey.note(id: 'note:build'),
  title: 'Build the beta',
  noteTitle: '',
  snippet: 'The first build for the people on the list.',
  checked: false,
  locked: false,
  priority: CardPriority(label: 'High', rank: 0),
  blocked: true,
  blockedBy: <String>['API contract', 'Design review'],
  progress: CardProgress(done: 7, total: 12),
);

const BoardCard _design = BoardCard(
  key: CardKey.note(id: 'note:design'),
  title: 'Design review',
  noteTitle: '',
  snippet: 'Walk the flows with the team.',
  checked: false,
  locked: false,
  priority: CardPriority(label: 'Medium', rank: 1),
  blocked: false,
  blockedBy: <String>[],
  progress: CardProgress(done: 2, total: 5),
);

const BoardCard _notes = BoardCard(
  key: CardKey.note(id: 'note:notes'),
  title: 'Write release notes',
  noteTitle: '',
  snippet: '',
  checked: false,
  locked: false,
  priority: CardPriority(label: 'Low', rank: 2),
  blocked: false,
  blockedBy: <String>[],
);

const BoardCard _api = BoardCard(
  key: CardKey.note(id: 'note:api'),
  title: 'API contract',
  noteTitle: '',
  snippet: 'Agreed with the mobile team.',
  checked: false,
  locked: false,
  blocked: false,
  blockedBy: <String>[],
  progress: CardProgress(done: 4, total: 4),
);

/// The cards of a Projects board by stage: a blocked card, priority chips of
/// every colour and progress bars.
const List<BoardColumn> planColumns = <BoardColumn>[
  BoardColumn(
    lane: BoardLane.value(value: 'Planned'),
    label: 'Planned',
    cards: <BoardCard>[_build, _notes],
  ),
  BoardColumn(
    lane: BoardLane.value(value: 'In progress'),
    label: 'In progress',
    cards: <BoardCard>[_design],
  ),
  BoardColumn(
    lane: BoardLane.value(value: 'Done'),
    label: 'Done',
    cards: <BoardCard>[_api],
  ),
];

/// The columns side by side as the board draws them, [count] of them.
class PlanBoardPreview extends StatelessWidget {
  const PlanBoardPreview({this.count = 1, super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.editor,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(KansoSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (final column in planColumns.take(count)) ...<Widget>[
                SizedBox(
                  width: 300,
                  child: BoardColumnView(
                    column: column,
                    draggable: false,
                    onOpen: (_) {},
                    onMove: (_) {},
                    onDrop: (_, _) {},
                    onToggle: ({required card, required checked}) {},
                  ),
                ),
                const SizedBox(width: KansoSpacing.sm),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A note whose plan has done, open and missing blockers.
const NotePlan planOfBuild = blockedNotePlan;
