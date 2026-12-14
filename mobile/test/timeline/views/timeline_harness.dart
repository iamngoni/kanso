// Kanso — timeline_harness.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kanso/core/models/data/load_status.dart';
import 'package:kanso/timeline/state/timeline/timeline_bloc.dart';
import 'package:kanso/timeline/views/widgets/timeline_pane.dart';

import '../../helpers/browse_blocs.dart';
import '../../helpers/close_bloc_later.dart';
import '../../helpers/fixture_timeline_repository.dart';

/// The Timeline over the fixtures: the shared BLoCs, the notes and the
/// started [bloc].
class TimelineHarness {
  TimelineHarness._(this.blocs, this.timeline, this.bloc);

  final BrowseBlocs blocs;
  final FixtureTimelineRepository timeline;
  final TimelineBloc bloc;

  /// The notes the pane was asked to open, in order.
  final List<String> opened = <String>[];

  /// Makes them, with the Timeline of notebook "book:projects" read, or only
  /// made when [read] is false.
  static Future<TimelineHarness> start({
    FixtureTimelineRepository? timeline,
    BrowseBlocs? blocs,
    bool read = true,
    int minDays = 30,
  }) async {
    final shared = blocs ?? await BrowseBlocs.start();
    final notes = timeline ?? FixtureTimelineRepository();
    final bloc = TimelineBloc(
      notes,
      shared.library,
      shared.haptics,
      shared.undoNotice,
    );
    closeBlocLater(bloc);
    if (read) {
      bloc.add(
        TimelineEvent.started(
          bookId: 'book:projects',
          today: timelineToday,
          minDays: minDays,
        ),
      );
      await bloc.stream.firstWhere(
        (state) => state.status != LoadStatus.loading,
      );
    }
    return TimelineHarness._(shared, notes, bloc);
  }

  /// The pane, with the BLoCs above it.
  Widget get pane => blocs.provide(
    BlocProvider<TimelineBloc>.value(
      value: bloc,
      child: TimelinePane(bookId: 'book:projects', onOpen: opened.add),
    ),
  );
}
