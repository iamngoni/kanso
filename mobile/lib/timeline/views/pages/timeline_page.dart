// Kanso — timeline_page.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/context_extensions.dart';
import '../../../core/views/widgets/kanso_page.dart';
import '../../../injection.dart';
import '../../state/timeline/timeline_bloc.dart';
import '../../utils/timeline_days.dart';
import '../widgets/timeline_pane.dart';

/// The Timeline of notebook [bookId], at `/timeline?book=`: its notes as
/// bars over days. Read when it is opened and given up when it is left. It
/// covers the whole window, on a tablet too, so the chart has all the width.
class TimelinePage extends StatelessWidget {
  const TimelinePage({required this.bookId, this.onOpen, super.key});

  final String bookId;

  /// Opens a note; by default on a page of its own.
  final ValueChanged<String>? onOpen;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TimelineBloc>(
      key: ValueKey<String>(bookId),
      create: (_) => getIt<TimelineBloc>()
        ..add(
          TimelineEvent.started(
            bookId: bookId,
            today: dayNumberOf(clock.now()),
            minDays: 30,
          ),
        ),
      child: KansoPage(
        resizeToAvoidBottomInset: false,
        backgroundColor: context.colors.editor,
        body: TimelinePane(bookId: bookId, onOpen: onOpen),
      ),
    );
  }
}
