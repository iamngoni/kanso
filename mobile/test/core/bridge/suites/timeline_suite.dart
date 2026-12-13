// Kanso — timeline_suite.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/bridge/api/timeline_types.dart';
import 'package:kanso/core/bridge/api/types.dart';

import 'open_library.dart';

/// A notebook's Timeline through the bridge: the chart of the notes with
/// dates, a move of one, and a note ticked off. It runs on this computer
/// (`test/core/bridge`) and on a simulator or an emulator
/// (`integration_test`).
void timelineSuite(OpenLibrary open) {
  group('KansoLibrary timeline', () {
    test('dates are laid out, moved and ticked off', () async {
      final library = await open();
      final book = await library.createNotebook(name: 'Roadmap');
      final draft = await library.planUsualNames(bookId: book.id);
      await library.savePlan(bookId: book.id, draft: draft);
      final settings = await library.planSettings(bookId: book.id);
      expect(settings.rows, isNotEmpty);

      final design = await library.create(
        note: NewNote(
          notebookId: book.id,
          title: 'Design',
          body: '---\nstart: 2026-12-01\ndue: 2026-12-05\n---\n# Design',
        ),
      );
      await library.create(
        note: NewNote(notebookId: book.id, title: 'Idea', body: '# Idea'),
      );

      final today =
          DateTime.utc(2026, 12, 10).millisecondsSinceEpoch ~/ 86400000;
      final request = TimelineRequest(
        bookId: book.id,
        includeChildren: true,
        zoom: TimelineZoom.week,
        group: const TimelineGroup.none(),
        collapsed: const <String>[],
        today: today,
        minDays: 30,
      );
      final chart = await library.timeline(request: request);
      expect(chart.zoom, TimelineZoom.week);
      expect(chart.pxPerDay, greaterThan(0));

      final moved = await library.movePlanDates(
        noteId: design.id,
        edit: const TimelineEdit.move(days: 2),
      );
      expect(moved, isNotNull);

      final done = await library.markPlanDone(noteId: design.id);
      expect(done, isNotNull);

      final after = await library.timeline(request: request);
      expect(after.zoom, TimelineZoom.week);
    });
  });
}
