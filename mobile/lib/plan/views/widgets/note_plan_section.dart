// Kanso — note_plan_section.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../injection.dart';
import '../../state/note_plan/note_plan_bloc.dart';
import 'note_plan_rows.dart';

/// What a note's notebook plan says of it, under its properties: the notes
/// it waits for (Blocked by, with Add…), the notes that wait for it
/// (Blocking), the loop it is in, if any, and how much of its work is done.
///
/// It draws nothing while the notebook has no plan fields. [readOnly] keeps
/// the chips and the progress but takes Add… and the remove buttons away.
class NotePlanSection extends StatelessWidget {
  const NotePlanSection({
    required this.noteId,
    this.readOnly = false,
    super.key,
  });

  final String noteId;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<NotePlanBloc>(
      key: ValueKey<String>(noteId),
      create: (_) => getIt<NotePlanBloc>()..add(NotePlanEvent.started(noteId)),
      child: NotePlanRows(noteId: noteId, readOnly: readOnly),
    );
  }
}
