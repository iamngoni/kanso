// Kanso — timeline_title_row.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/material.dart';

import '../../../core/bridge/api/timeline_types.dart';
import '../../../core/configs/kanso_icons.dart';
import '../../../core/configs/kanso_sizes.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../core/views/widgets/kanso_icon.dart';
import '../../../plan/views/widgets/milestone_diamond.dart';

/// One row of the Timeline's pinned title column: a group's header with its
/// count, or a note's title with the mark of what it is (a diamond for a
/// milestone, an hourglass for a note that waits) and, for a parent, a
/// button that folds the notes under it.
class TimelineTitleRow extends StatelessWidget {
  const TimelineTitleRow({
    required this.row,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
    required this.onFold,
    super.key,
  });

  final TimelineRow row;
  final bool selected;

  /// What a tap does: opens the note.
  final VoidCallback onTap;

  /// What a touch and hold does: asks what to do with the note.
  final VoidCallback onLongPress;

  /// Folds or unfolds a group, or the notes under a parent.
  final VoidCallback onFold;

  /// How far each level of a parent's children is indented.
  static const double indent = 10;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typography = context.typography;
    final l10n = context.l10n;
    final isGroup = row.kind == TimelineRowKind.group;
    final foldable = isGroup || row.foldable;
    final fold = Semantics(
      button: true,
      label: row.collapsed
          ? l10n.timelineUnfold(row.title)
          : l10n.timelineFold(row.title),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onFold,
        child: SizedBox(
          width: 22,
          height: row.height,
          child: Center(
            child: foldable
                ? KansoIcon(
                    row.collapsed
                        ? KansoIcons.chevronRight
                        : KansoIcons.chevronDown,
                    size: 14,
                    color: colors.textMuted,
                  )
                : null,
          ),
        ),
      ),
    );
    final title = Text(
      row.title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: (isGroup ? typography.meta : typography.secondary).copyWith(
        color: row.done ? colors.textMuted : colors.text,
        fontWeight: isGroup ? FontWeight.w700 : FontWeight.w500,
        decoration: row.done ? TextDecoration.lineThrough : null,
        decorationColor: colors.textMuted,
      ),
    );
    return Semantics(
      container: true,
      selected: selected,
      onTap: onTap,
      onLongPress: onLongPress,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: isGroup ? onFold : onTap,
        onLongPress: isGroup ? null : onLongPress,
        child: Container(
          height: row.height,
          padding: EdgeInsetsDirectional.only(
            start: 4 + row.depth * indent,
            end: 6,
          ),
          decoration: BoxDecoration(
            color: selected
                ? colors.selected
                : isGroup
                ? colors.fill.withValues(alpha: 0.5)
                : null,
          ),
          child: Row(
            children: <Widget>[
              fold,
              if (row.milestone) ...<Widget>[
                const MilestoneDiamond(size: 12),
                const SizedBox(width: 4),
              ],
              Expanded(child: title),
              if (row.blocked) ...<Widget>[
                const SizedBox(width: 4),
                KansoIcon(
                  KansoIcons.hourglass,
                  size: KansoSizes.glyph,
                  color: colors.textMuted,
                ),
              ],
              if (isGroup) ...<Widget>[
                const SizedBox(width: 4),
                Text(
                  l10n.timelineGroupProgress(row.groupDone, row.groupCount),
                  style: typography.meta.copyWith(color: colors.textMuted),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
