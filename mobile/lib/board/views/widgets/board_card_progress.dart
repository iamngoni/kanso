// Kanso — board_card_progress.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/material.dart';

import '../../../core/bridge/api/types.dart';
import '../../../core/configs/kanso_spacing.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../core/views/widgets/kanso_progress.dart';

/// A thin bar along the bottom of a note's card with "7/12" beside it: the
/// card's own tasks and child notes, rolled up.
class BoardCardProgress extends StatelessWidget {
  const BoardCardProgress({required this.progress, super.key});

  final CardProgress progress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fraction = progress.total == 0
        ? 0.0
        : (progress.done / progress.total).clamp(0.0, 1.0);
    return Row(
      children: <Widget>[
        Expanded(
          child: KansoProgressBar(
            value: fraction,
            semanticLabel: l10n.boardCardProgressLabel(
              progress.done,
              progress.total,
            ),
          ),
        ),
        const SizedBox(width: KansoSpacing.xs),
        ExcludeSemantics(
          child: Text(
            l10n.boardCardProgress(progress.done, progress.total),
            style: context.typography.meta,
          ),
        ),
      ],
    );
  }
}
