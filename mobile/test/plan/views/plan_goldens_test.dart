// Kanso — plan_goldens_test.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/bridge/api/schedule_types.dart';
import 'package:kanso/core/bridge/api/types.dart';
import 'package:kanso/core/configs/kanso_spacing.dart';
import 'package:kanso/core/utils/context_extensions.dart';
import 'package:kanso/plan/views/widgets/note_plan_section.dart';
import 'package:kanso/schedule/views/widgets/schedule_item_tile.dart';
import 'package:kanso/tasks/views/widgets/task_row.dart';

import '../../helpers/fixture_plan_repository.dart';
import '../../helpers/fixture_schedule_repository.dart';
import '../../helpers/golden.dart';
import 'plan_harness.dart';

/// The properties of a note in the editor's page: the plan under them.
class NotePage extends StatelessWidget {
  const NotePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.editor,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(KansoSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text('Build the beta', style: context.typography.heading1),
              const SizedBox(height: KansoSpacing.sm),
              const NotePlanSection(noteId: 'note:build'),
            ],
          ),
        ),
      ),
    );
  }
}

/// A few rows of the Tasks place and the Schedule, with the new marks.
class RowsPage extends StatelessWidget {
  const RowsPage({super.key});

  @override
  Widget build(BuildContext context) {
    TaskItem task(String text, TaskPriority? priority) => TaskItem(
      key: text,
      noteId: 'note:a',
      noteTitle: 'Launch plan',
      notebookId: 'book:a',
      notebookName: 'Projects',
      line: 0,
      text: text,
      sourceText: text,
      checked: false,
      dueLabel: 'Fri 20 Dec',
      dueTone: DueTone.plain,
      priority: priority,
    );
    return ColoredBox(
      color: context.colors.editor,
      child: SafeArea(
        child: Column(
          children: <Widget>[
            TaskRow(
              task: task('Ship the beta', TaskPriority.high),
              onTick: () {},
              onOpen: () {},
            ),
            TaskRow(
              task: task('Write release notes', TaskPriority.medium),
              onTick: () {},
              onOpen: () {},
            ),
            TaskRow(
              task: task('Tidy the backlog', TaskPriority.low),
              onTick: () {},
              onOpen: () {},
            ),
            TaskRow(task: task('Call Sam', null), onTick: () {}, onOpen: () {}),
            const SizedBox(height: KansoSpacing.md),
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
              notebook: 'Projects',
              onTick: () {},
              onOpen: () {},
              onMore: () {},
            ),
            ScheduleItemTile(
              row: scheduleRow(
                noteId: 'note:a',
                noteTitle: 'Launch plan',
                date: const DayDate(year: 2026, month: 12, day: 20),
                title: 'Ship the beta',
                priority: TaskPriority.high,
                time: '09:00',
              ),
              notebook: 'Projects',
              onTick: () {},
              onOpen: () {},
              onMore: () {},
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> tapOpen(WidgetTester tester) async {
  await tester.tap(find.text('Open'));
}

// no-prop-test: pictures.
void main() {
  final sizes = <String, Size>{
    'phone': phoneSize,
    'tablet_portrait': tabletPortraitSize,
    'tablet_landscape': tabletLandscapeSize,
  };

  for (final brightness in Brightness.values) {
    final name = brightness.name;
    group('the plan pictures, $name', () {
      for (final entry in sizes.entries) {
        // The tablets are drawn in light only.
        if (entry.key != 'phone' && brightness == Brightness.dark) {
          continue;
        }
        testWidgets('Plan settings, ${entry.key}', (tester) async {
          usePlanRepository(FixturePlanRepository());
          await expectGoldenOnBothPlatforms(
            tester,
            const PlanSettingsOpener(),
            name: '${entry.key}_plan_settings_$name',
            size: entry.value,
            brightness: brightness,
            interact: tapOpen,
          );
        });

        testWidgets('board cards with plan fields, ${entry.key}', (
          tester,
        ) async {
          await expectGoldenOnBothPlatforms(
            tester,
            PlanBoardPreview(
              count: entry.key == 'phone'
                  ? 1
                  : entry.key == 'tablet_portrait'
                  ? 2
                  : 3,
            ),
            name: '${entry.key}_board_plan_$name',
            size: entry.value,
            brightness: brightness,
          );
        });

        testWidgets('a note plan section, ${entry.key}', (tester) async {
          usePlanRepository(
            FixturePlanRepository(notePlanValue: blockedNotePlan),
          );
          await expectGoldenOnBothPlatforms(
            tester,
            const NotePage(),
            name: '${entry.key}_note_plan_$name',
            size: entry.value,
            brightness: brightness,
          );
        });
      }

      testWidgets('task and schedule rows, phone', (tester) async {
        await expectGoldenOnBothPlatforms(
          tester,
          const RowsPage(),
          name: 'phone_plan_rows_$name',
          size: phoneSize,
          brightness: brightness,
        );
      });
    });
  }
}
