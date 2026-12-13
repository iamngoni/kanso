// Kanso — plan_link_row.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/material.dart';

import '../../../core/configs/kanso_spacing.dart';
import '../../../core/utils/context_extensions.dart';

/// A row of a note's plan: its label, and under it the chips, wrapping.
class PlanLinkRow extends StatelessWidget {
  const PlanLinkRow({required this.label, required this.chips, super.key});

  final String label;
  final List<Widget> chips;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: KansoSpacing.xxs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: context.typography.meta),
          const SizedBox(height: KansoSpacing.xxs),
          Wrap(
            spacing: KansoSpacing.xs,
            runSpacing: KansoSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: chips,
          ),
        ],
      ),
    );
  }
}
