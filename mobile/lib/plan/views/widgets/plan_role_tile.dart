// Kanso — plan_role_tile.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/material.dart';

import '../../../core/configs/kanso_icons.dart';
import '../../../core/configs/kanso_sizes.dart';
import '../../../core/configs/kanso_spacing.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../core/views/widgets/kanso_icon.dart';
import '../../../core/views/widgets/kanso_pressable.dart';

/// One row of Plan settings: the role's name with what it means under it,
/// and what it is set to at the end. A tap picks another.
class PlanRoleTile extends StatelessWidget {
  const PlanRoleTile({
    required this.label,
    required this.help,
    required this.value,
    required this.onTap,
    this.missing = false,
    super.key,
  });

  final String label;
  final String help;

  /// What the role is set to, worded: a property, "None" or "x (missing)".
  final String value;

  /// Whether the property is gone or no longer fits: [value] is drawn as a
  /// warning.
  final bool missing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typography = context.typography;
    return Semantics(
      button: true,
      label: '$label, $value. $help',
      excludeSemantics: true,
      child: KansoPressable(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: KansoSizes.settingsRow),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: KansoSpacing.md,
              vertical: KansoSpacing.xs,
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(label, style: typography.body),
                      Text(help, style: typography.meta),
                    ],
                  ),
                ),
                const SizedBox(width: KansoSpacing.xs),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 140),
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: typography.body.copyWith(
                      color: missing ? colors.warning : colors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: KansoSpacing.xxs),
                KansoIcon(
                  KansoIcons.chevronRight,
                  size: KansoSizes.iconSmall,
                  color: colors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
