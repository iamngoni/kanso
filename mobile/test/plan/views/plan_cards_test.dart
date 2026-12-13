// Kanso — plan_cards_test.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/board/views/widgets/board_card_tile.dart';
import 'package:kanso/core/bridge/api/schedule_types.dart';
import 'package:kanso/core/bridge/api/types.dart';
import 'package:kanso/core/views/widgets/kanso_progress.dart';
import 'package:kanso/plan/views/widgets/milestone_diamond.dart';
import 'package:kanso/plan/views/widgets/priority_chip.dart';
import 'package:kanso/schedule/views/widgets/schedule_item_tile.dart';
import 'package:kanso/tasks/views/widgets/task_row.dart';

import '../../helpers/fixture_schedule_repository.dart';
import '../../helpers/pump.dart';

const BoardCard blocked = BoardCard(
  key: CardKey.note(id: 'note:build'),
  title: 'Build the beta',
  noteTitle: '',
  snippet: 'First build.',
  checked: false,
  locked: false,
  priority: CardPriority(label: 'High', rank: 0),
  blocked: true,
  blockedBy: <String>['API contract', 'Design review'],
  progress: CardProgress(done: 7, total: 12),
);

const BoardCard plain = BoardCard(
  key: CardKey.note(id: 'note:plain'),
  title: 'Plain note',
  noteTitle: '',
  snippet: '',
  checked: false,
  locked: false,
  blocked: false,
  blockedBy: <String>[],
);

Widget tile(BoardCard card) => SizedBox(
  width: 300,
  child: BoardCardTile(card: card, onOpen: () {}, onMove: () {}),
);

TaskItem task({TaskPriority? priority}) => TaskItem(
  key: 'k',
  noteId: 'note:a',
  noteTitle: 'Plan',
  notebookId: 'book:a',
  notebookName: 'Work',
  line: 0,
  text: 'Ship the beta',
  sourceText: 'Ship the beta !high',
  checked: false,
  priority: priority,
);

void main() {
  group('a board card', () {
    testWidgets('shows its priority, what it waits for and its progress', (
      tester,
    ) async {
      await pumpKanso(tester, tile(blocked));
      expect(find.text('High'), findsOneWidget);
      expect(
        find.text('Blocked by API contract, Design review'),
        findsOneWidget,
      );
      expect(find.text('7/12'), findsOneWidget);
      expect(find.byType(KansoProgressBar), findsOneWidget);
      expect(
        find.byTooltip('Blocked by API contract, Design review'),
        findsOneWidget,
      );
    });

    testWidgets('a blocked card is drawn at 60% opacity', (tester) async {
      await pumpKanso(tester, tile(blocked));
      final opacity = tester.widget<Opacity>(
        find
            .ancestor(
              of: find.text('Build the beta'),
              matching: find.byType(Opacity),
            )
            .first,
      );
      expect(opacity.opacity, 0.6);
    });

    testWidgets('a card with no plan has none of it', (tester) async {
      await pumpKanso(tester, tile(plain));
      expect(find.byType(PriorityChip), findsNothing);
      expect(find.byType(KansoProgressBar), findsNothing);
      expect(find.textContaining('Blocked by'), findsNothing);
      expect(find.byType(Opacity), findsNothing);
    });
  });

  group('a task row', () {
    testWidgets('shows the priority as a chip', (tester) async {
      await pumpKanso(
        tester,
        TaskRow(
          task: task(priority: TaskPriority.high),
          onTick: () {},
          onOpen: () {},
        ),
      );
      expect(find.text('High'), findsOneWidget);
      // The token is not in the words.
      expect(find.text('Ship the beta'), findsOneWidget);
    });

    testWidgets('a task with none has no chip', (tester) async {
      await pumpKanso(
        tester,
        TaskRow(task: task(), onTick: () {}, onOpen: () {}),
      );
      expect(find.byType(PriorityChip), findsNothing);
    });
  });

  group('the Schedule', () {
    testWidgets('draws a milestone as a diamond', (tester) async {
      await pumpKanso(
        tester,
        ScheduleItemTile(
          row: scheduleRow(
            noteId: 'note:beta',
            noteTitle: 'Beta',
            date: const DayDate(year: 2026, month: 12, day: 20),
            title: 'Beta',
            kind: ScheduleRowKind.note,
            property: 'due',
            milestone: true,
          ),
          notebook: 'Work',
          onTick: () {},
          onOpen: () {},
          onMore: () {},
        ),
      );
      expect(find.byType(MilestoneDiamond), findsOneWidget);
    });

    testWidgets('a task shows its priority', (tester) async {
      await pumpKanso(
        tester,
        ScheduleItemTile(
          row: scheduleRow(
            noteId: 'note:a',
            noteTitle: 'Plan',
            date: const DayDate(year: 2026, month: 12, day: 20),
            title: 'Ship',
            priority: TaskPriority.medium,
          ),
          notebook: 'Work',
          onTick: () {},
          onOpen: () {},
          onMore: () {},
        ),
      );
      expect(find.text('Medium'), findsOneWidget);
      expect(find.byType(MilestoneDiamond), findsNothing);
    });
  });
}
