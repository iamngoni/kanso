// Kanso — note_plan_rows.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bridge/api/plan_types.dart';
import '../../../core/configs/kanso_spacing.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../core/views/widgets/kanso_progress.dart';
import '../../../journal/utils/open_made_note.dart';
import '../../state/note_plan/note_plan_bloc.dart';
import 'blocker_chip.dart';
import 'blocker_picker_sheet.dart';
import 'note_plan_add_button.dart';
import 'plan_link_row.dart';

/// The rows of `NotePlanSection`, read from the `NotePlanBloc` above.
class NotePlanRows extends StatelessWidget {
  const NotePlanRows({
    required this.noteId,
    required this.readOnly,
    super.key,
  });

  final String noteId;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return BlocBuilder<NotePlanBloc, NotePlanState>(
      builder: (context, state) {
        final plan = state.plan;
        if (plan == null) {
          return const SizedBox.shrink();
        }
        final bloc = context.read<NotePlanBloc>();
        void open(PlanLink link) {
          final id = link.noteId;
          if (id != null) {
            openNoteById(context, id, push: true);
          }
        }

        return Padding(
          padding: const EdgeInsets.only(bottom: KansoSpacing.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (plan.blockedByKey != null)
                PlanLinkRow(
                  label: l10n.notePlanBlockedBy,
                  chips: <Widget>[
                    for (final link in plan.blockedBy)
                      BlockerChip(
                        link: link,
                        onOpen: link.noteId == null ? null : () => open(link),
                        onRemove: readOnly
                            ? null
                            : () => bloc.add(
                                NotePlanEvent.blockerRemoved(link.title),
                              ),
                      ),
                    if (!readOnly)
                      NotePlanAddButton(
                        onTap: () async {
                          final picked = await BlockerPickerSheet.show(
                            context,
                            noteId,
                          );
                          if (picked != null) {
                            bloc.add(NotePlanEvent.blockerAdded(picked));
                          }
                        },
                      ),
                  ],
                ),
              if (plan.circular case final circular?)
                Padding(
                  padding: const EdgeInsets.only(bottom: KansoSpacing.xxs),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      circular,
                      style: context.typography.meta.copyWith(
                        color: colors.warning,
                      ),
                    ),
                  ),
                ),
              if (plan.blocking.isNotEmpty)
                PlanLinkRow(
                  label: l10n.notePlanBlocking,
                  chips: <Widget>[
                    for (final link in plan.blocking)
                      BlockerChip(link: link, onOpen: () => open(link)),
                  ],
                ),
              if (plan.total > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: KansoSpacing.xxs,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.notePlanProgress,
                        style: context.typography.meta,
                      ),
                      const SizedBox(height: KansoSpacing.xxs),
                      KansoProgressBar(
                        value: plan.done / plan.total,
                        height: 5,
                        semanticLabel: l10n.notePlanProgressWords(
                          plan.done,
                          plan.total,
                        ),
                      ),
                      const SizedBox(height: KansoSpacing.xxs),
                      Text(
                        l10n.notePlanProgressWords(plan.done, plan.total),
                        style: context.typography.secondary,
                      ),
                      if (plan.childNotes > 0 || plan.tasks > 0)
                        Text(
                          l10n.notePlanProgressDetail(
                            plan.childNotes,
                            plan.tasks,
                          ),
                          style: context.typography.meta,
                        ),
                    ],
                  ),
                ),
              if (state.failure != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: KansoSpacing.xxs,
                  ),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      l10n.notePlanFailed,
                      style: context.typography.meta.copyWith(
                        color: colors.danger,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
