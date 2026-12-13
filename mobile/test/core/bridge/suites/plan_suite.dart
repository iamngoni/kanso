// Kanso — plan_suite.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/bridge/api/types.dart';

import 'open_library.dart';

/// A notebook's plan through the bridge: its settings and the usual names, a
/// save, a note waiting on another, the picker's choices and the board order.
/// It runs on this computer (`test/core/bridge`) and on a simulator or an
/// emulator (`integration_test`).
void planSuite(OpenLibrary open) {
  group('KansoLibrary plan', () {
    test('usual names are saved, and a note waits for another', () async {
      final library = await open();
      final book = await library.createNotebook(name: 'Roadmap');

      final before = await library.planSettings(bookId: book.id);
      expect(before.rows, isNotEmpty);

      final draft = await library.planUsualNames(bookId: book.id);
      await library.savePlan(bookId: book.id, draft: draft);

      final design = await library.create(
        note: NewNote(notebookId: book.id, title: 'Design', body: '# Design'),
      );
      final build = await library.create(
        note: NewNote(notebookId: book.id, title: 'Build', body: '# Build'),
      );
      expect(await library.notePlan(id: build.id), isNotNull);

      final choices = await library.planNoteChoices(id: build.id, query: 'des');
      expect(choices.map((choice) => choice.id), contains(design.id));

      await library.addBlocker(id: build.id, blockerId: design.id, nowMs: 5);
      final blocked = await library.notePlan(id: build.id);
      expect(blocked!.blocked, isTrue);

      await library.removeBlocker(id: build.id, title: 'Design', nowMs: 6);
      expect((await library.notePlan(id: build.id))!.blocked, isFalse);
    });

    test('the board order is set for a notebook', () async {
      final library = await open();
      final book = await library.createNotebook(name: 'Roadmap');
      final draft = await library.planUsualNames(bookId: book.id);
      await library.savePlan(bookId: book.id, draft: draft);
      // The board groups by a select property the notebook has.
      final settings = await library.planSettings(bookId: book.id);
      await library.setBoardGroup(
        bookId: book.id,
        by: settings.done.candidates.first.key,
      );
      await library.setBoardOrder(
        bookId: book.id,
        order: BoardOrderChoice.priority,
      );
    });
  });
}
