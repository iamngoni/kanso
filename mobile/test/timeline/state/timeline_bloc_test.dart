// Kanso — timeline_bloc_test.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/bridge/api/timeline_types.dart';
import 'package:kanso/core/bridge/api/types.dart';
import 'package:kanso/core/models/data/application_error.dart';
import 'package:kanso/core/models/data/load_status.dart';
import 'package:kanso/core/state/undo_notice/undo_notice_bloc.dart';
import 'package:kanso/timeline/models/data/timeline_notice.dart';
import 'package:kanso/timeline/state/timeline/timeline_bloc.dart';

import '../../helpers/browse_blocs.dart';
import '../../helpers/close_bloc_later.dart';
import '../../helpers/fixture_library_repository.dart';
import '../../helpers/fixture_timeline_repository.dart';

void main() {
  late FixtureTimelineRepository timeline;
  late FixtureLibraryRepository library;
  late RecordingHaptics haptics;
  late UndoNoticeBloc undo;

  setUp(() {
    timeline = FixtureTimelineRepository();
    library = FixtureLibraryRepository();
    haptics = RecordingHaptics();
    undo = UndoNoticeBloc(library, haptics);
    addTearDown(library.close);
    closeBlocLater(undo);
  });

  Future<TimelineBloc> started() async {
    final bloc = TimelineBloc(timeline, library, haptics, undo)
      ..add(
        TimelineEvent.started(
          bookId: 'book:projects',
          today: timelineToday,
          minDays: 30,
        ),
      );
    closeBlocLater(bloc);
    await bloc.stream.firstWhere((s) => s.status == LoadStatus.ready);
    return bloc;
  }

  group('TimelineBloc', () {
    test('reads the notebook, with the notebooks inside, by week', () async {
      final bloc = await started();
      final request = timeline.requests.single;
      expect(request.bookId, 'book:projects');
      expect(request.includeChildren, isTrue);
      expect(request.zoom, TimelineZoom.week);
      expect(request.group, const TimelineGroup.none());
      expect(request.collapsed, isEmpty);
      expect(request.today, timelineToday);
      expect(request.minDays, 30);
      expect(bloc.state.chart?.rows, isNotEmpty);
    });

    test('opens scrolled so today is a fifth across the screen', () async {
      final bloc = await started();
      final scroll = bloc.state.scroll!;
      expect(scroll.day, timelineToday);
      expect(scroll.align, timelineTodayAlign);
    });

    test('Today scrolls again, each time as a new request', () async {
      final bloc = await started();
      final first = bloc.state.scroll!.serial;
      bloc.add(const TimelineEvent.todayPressed());
      await pumpEventQueue();
      expect(bloc.state.scroll!.serial, greaterThan(first));
      bloc.add(const TimelineEvent.todayPressed());
      await pumpEventQueue();
      expect(bloc.state.scroll!.serial, greaterThan(first + 1));
      expect(bloc.state.scroll!.day, timelineToday);
    });

    test('a zoom reads again and keeps the day in the middle', () async {
      final bloc = await started();
      bloc.add(
        TimelineEvent.zoomChanged(TimelineZoom.month, focusDay: dec(20)),
      );
      await bloc.stream.firstWhere((s) => s.chart?.zoom == TimelineZoom.month);
      expect(timeline.requests.last.zoom, TimelineZoom.month);
      expect(bloc.state.scroll!.day, dec(20));
      expect(bloc.state.scroll!.align, 0.5);
      // The same zoom is no change.
      final reads = timeline.requests.length;
      bloc.add(const TimelineEvent.zoomChanged(TimelineZoom.month));
      await pumpEventQueue();
      expect(timeline.requests.length, reads);
    });

    test('grouping, folding and the notebooks switch read again', () async {
      final bloc = await started();
      bloc.add(const TimelineEvent.groupChanged(TimelineGroup.parent()));
      await bloc.stream.firstWhere(
        (s) => s.group == const TimelineGroup.parent(),
      );
      await pumpEventQueue();
      expect(timeline.requests.last.group, const TimelineGroup.parent());
      bloc.add(const TimelineEvent.foldToggled('note:launch'));
      await pumpEventQueue();
      expect(timeline.requests.last.collapsed, <String>['note:launch']);
      expect(bloc.state.chart!.rows, hasLength(1));
      bloc.add(const TimelineEvent.foldToggled('note:launch'));
      await pumpEventQueue();
      expect(timeline.requests.last.collapsed, isEmpty);
      bloc.add(const TimelineEvent.childrenToggled(include: false));
      await pumpEventQueue();
      expect(timeline.requests.last.includeChildren, isFalse);
      expect(bloc.state.includeChildren, isFalse);
    });

    test('a new grouping unfolds what was folded', () async {
      final bloc = await started();
      bloc
        ..add(const TimelineEvent.groupChanged(TimelineGroup.parent()))
        ..add(const TimelineEvent.foldToggled('note:launch'));
      await pumpEventQueue();
      expect(bloc.state.collapsed, <String>['note:launch']);
      bloc.add(const TimelineEvent.groupChanged(TimelineGroup.none()));
      await pumpEventQueue();
      expect(bloc.state.collapsed, isEmpty);
    });

    test('a longer screen asks for more days', () async {
      final bloc = await started();
      bloc.add(const TimelineEvent.viewportChanged(60));
      await pumpEventQueue();
      expect(timeline.requests.last.minDays, 60);
      expect(bloc.state.minDays, 60);
    });

    test('a selection goes when its bar does', () async {
      final bloc = await started();
      bloc.add(const TimelineEvent.selected('note:design'));
      await pumpEventQueue();
      expect(bloc.state.selectedId, 'note:design');
      timeline.notes = <FixtureNote>[
        for (final note in projectNotes)
          if (note.id != 'note:design') note,
      ];
      bloc.add(const TimelineEvent.retried());
      await pumpEventQueue();
      expect(bloc.state.selectedId, isNull);
    });

    test('a failed reading says so and Retry reads again', () async {
      timeline.failNext = const ApplicationError.storage(message: 'x');
      final bloc = TimelineBloc(timeline, library, haptics, undo)
        ..add(
          TimelineEvent.started(
            bookId: 'book:projects',
            today: timelineToday,
            minDays: 30,
          ),
        );
      closeBlocLater(bloc);
      await bloc.stream.firstWhere((s) => s.status == LoadStatus.failed);
      expect(bloc.state.error, isNotNull);
      bloc.add(const TimelineEvent.retried());
      await bloc.stream.firstWhere((s) => s.status == LoadStatus.ready);
      expect(bloc.state.error, isNull);
    });

    test('a failed reading after one that worked keeps the chart', () async {
      final bloc = await started();
      timeline.failNext = const ApplicationError.storage(message: 'x');
      bloc.add(const TimelineEvent.retried());
      await bloc.stream.firstWhere((s) => s.notice != null);
      expect(bloc.state.status, LoadStatus.ready);
      expect(bloc.state.chart, isNotNull);
      expect(bloc.state.notice, TimelineNotice.failed);
    });

    test('a library change reads again', () async {
      await started();
      final before = timeline.requests.length;
      library.changeStream.add(<String>['note:design']);
      await Future<void>.delayed(
        timelineDebounce + const Duration(milliseconds: 50),
      );
      expect(timeline.requests.length, greaterThan(before));
    });

    test('a drag writes the dates, shows them at once, offers Undo', () async {
      final bloc = await started();
      final before = bloc.state.chart!.rows.firstWhere(
        (r) => r.key == 'note:design',
      );
      final shown = <int?>[];
      final seen = bloc.stream.listen(
        (s) => shown.add(
          s.chart?.rows.firstWhere((r) => r.key == 'note:design').firstDay,
        ),
      );
      bloc.add(
        const TimelineEvent.datesChanged(
          noteId: 'note:design',
          edit: TimelineEdit.move(days: 2),
        ),
      );
      await pumpEventQueue();
      await seen.cancel();
      expect(timeline.moves.single.$1, 'note:design');
      expect(timeline.moves.single.$2, const TimelineEdit.move(days: 2));
      // The bar was drawn where it was dropped before the write came back.
      expect(shown, contains(before.firstDay! + 2));
      expect(undo.state.notice?.ticket, 1);
      expect(undo.state.notice?.message, 'Moved');
      expect(haptics.selections, 1);
      // And the Timeline was read again after it.
      expect(timeline.requests.length, 2);
    });

    test('a drop from Unscheduled schedules the note on the day', () async {
      final bloc = await started();
      bloc.add(
        TimelineEvent.datesChanged(
          noteId: 'note:notes',
          edit: TimelineEdit.set_(day: dec(14)),
        ),
      );
      await pumpEventQueue();
      expect(timeline.moves.single.$2, TimelineEdit.set_(day: dec(14)));
    });

    test('a write that changed nothing offers no Undo', () async {
      final bloc = await started();
      timeline.nextAnswer = const Right<ApplicationError, CardMoved>(
        CardMoved.unchanged(),
      );
      bloc.add(
        const TimelineEvent.datesChanged(
          noteId: 'note:design',
          edit: TimelineEdit.move(days: 1),
        ),
      );
      await pumpEventQueue();
      expect(undo.state.notice, isNull);
      expect(bloc.state.notice, isNull);
    });

    test('a note that is gone says the Timeline changed', () async {
      final bloc = await started();
      timeline.nextAnswer = const Right<ApplicationError, CardMoved>(
        CardMoved.missing(),
      );
      bloc.add(const TimelineEvent.doneMarked('note:design'));
      await pumpEventQueue();
      expect(bloc.state.notice, TimelineNotice.moved);
    });

    test('a locked note says so, any other failure says it failed', () async {
      final bloc = await started();
      timeline.nextAnswer = const Left<ApplicationError, CardMoved>(
        ApplicationError.locked(message: 'locked'),
      );
      bloc.add(
        const TimelineEvent.datesChanged(
          noteId: 'note:design',
          edit: TimelineEdit.clear(),
        ),
      );
      await pumpEventQueue();
      expect(bloc.state.notice, TimelineNotice.locked);
      bloc.add(const TimelineEvent.noticeDismissed());
      await pumpEventQueue();
      expect(bloc.state.notice, isNull);
      timeline.nextAnswer = const Left<ApplicationError, CardMoved>(
        ApplicationError.storage(message: 'x'),
      );
      bloc.add(
        const TimelineEvent.datesChanged(
          noteId: 'note:design',
          edit: TimelineEdit.clear(),
        ),
      );
      await pumpEventQueue();
      expect(bloc.state.notice, TimelineNotice.failed);
    });

    test('Mark done writes through the core and offers Undo', () async {
      final bloc = await started();
      bloc.add(const TimelineEvent.doneMarked('note:build'));
      await pumpEventQueue();
      expect(timeline.doneMarked, <String>['note:build']);
      expect(undo.state.notice?.message, 'Marked done');
    });
  });
}
