// Kanso — blocker_chip.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/material.dart';

import '../../../core/bridge/api/plan_types.dart';
import '../../../core/configs/kanso_icons.dart';
import '../../../core/configs/kanso_radii.dart';
import '../../../core/configs/kanso_sizes.dart';
import '../../../core/configs/kanso_spacing.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../core/views/widgets/kanso_icon.dart';
import '../../../core/views/widgets/kanso_pressable.dart';

/// A note a note waits for, or is waited for by: its title with a check
/// when it is done and a red dot when it is not. A note that does not exist
/// is struck through, with "No note called “X”" as its tooltip. A tap opens
/// the note; [onRemove] adds a button that takes the link away.
class BlockerChip extends StatelessWidget {
  const BlockerChip({
    required this.link,
    this.onOpen,
    this.onRemove,
    super.key,
  });

  final PlanLink link;

  /// Opens the note; null for a link with no note to open.
  final VoidCallback? onOpen;

  /// Takes the link away; null where it can't be (a read-only row).
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final missing = link.state == PlanLinkState.missing;
    final mark = switch (link.state) {
      PlanLinkState.done => KansoIcon(
        KansoIcons.check,
        size: KansoSizes.glyph,
        color: colors.success,
      ),
      PlanLinkState.open => Container(
        width: KansoSizes.dot,
        height: KansoSizes.dot,
        decoration: BoxDecoration(color: colors.danger, shape: BoxShape.circle),
      ),
      PlanLinkState.missing || PlanLinkState.hidden => null,
    };
    final words = switch (link.state) {
      PlanLinkState.done => l10n.notePlanDone(link.title),
      PlanLinkState.open => l10n.notePlanNotDone(link.title),
      PlanLinkState.missing => l10n.notePlanMissingNote(link.title),
      PlanLinkState.hidden => link.title,
    };
    final label = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (mark != null) ...<Widget>[
          mark,
          const SizedBox(width: KansoSpacing.xs),
        ],
        Flexible(
          child: Text(
            link.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.typography.label.copyWith(
              color: missing ? colors.textMuted : colors.textSecondary,
              decoration: missing ? TextDecoration.lineThrough : null,
            ),
          ),
        ),
      ],
    );
    final open = onOpen;
    final remove = onRemove;
    return Container(
      constraints: const BoxConstraints(minHeight: KansoSizes.chip),
      padding: EdgeInsetsDirectional.only(
        start: KansoSpacing.sm,
        end: remove == null ? KansoSpacing.sm : KansoSpacing.xxs,
      ),
      decoration: BoxDecoration(
        borderRadius: KansoRadii.pillBorder,
        border: Border.all(color: colors.divider),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Flexible(
            child: Tooltip(
              message: words,
              child: Semantics(
                button: open != null,
                label: words,
                excludeSemantics: true,
                child: open == null
                    ? label
                    : KansoPressable(onTap: open, child: label),
              ),
            ),
          ),
          if (remove != null)
            KansoPressable(
              onTap: remove,
              child: Semantics(
                button: true,
                label: l10n.notePlanRemove(link.title),
                excludeSemantics: true,
                child: Padding(
                  padding: const EdgeInsets.all(KansoSpacing.xs),
                  child: KansoIcon(
                    KansoIcons.close,
                    size: KansoSizes.glyph,
                    color: colors.textMuted,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
