// Kanso — priority_chip.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/material.dart';

import '../../../core/configs/kanso_effects.dart';
import '../../../core/configs/kanso_radii.dart';
import '../../../core/utils/context_extensions.dart';

/// A small chip with a priority's name: the highest is red, the second
/// amber and the rest muted, so "Urgent, High, Normal, Low" and "High,
/// Medium, Low" both read well.
class PriorityChip extends StatelessWidget {
  const PriorityChip({required this.label, required this.rank, super.key});

  final String label;

  /// Its place in the list of options: 0 is the highest.
  final int rank;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = switch (rank) {
      0 => colors.danger,
      1 => colors.warning,
      _ => colors.textMuted,
    };
    final l10n = context.l10n;
    return Semantics(
      label: l10n.boardCardPriorityLabel(label),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        decoration: BoxDecoration(
          color: ink.withValues(alpha: KansoEffects.wash),
          borderRadius: KansoRadii.pillBorder,
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.typography.meta.copyWith(
            color: ink,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
