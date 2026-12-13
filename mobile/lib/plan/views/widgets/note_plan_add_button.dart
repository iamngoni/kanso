// Kanso — note_plan_add_button.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/material.dart';

import '../../../core/configs/kanso_icons.dart';
import '../../../core/configs/kanso_sizes.dart';
import '../../../core/configs/kanso_spacing.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../core/views/widgets/kanso_icon.dart';
import '../../../core/views/widgets/kanso_pressable.dart';

/// The Add… button at the end of the Blocked by chips.
class NotePlanAddButton extends StatelessWidget {
  const NotePlanAddButton({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return KansoPressable(
      onTap: onTap,
      child: SizedBox(
        height: KansoSizes.chip,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            KansoIcon(
              KansoIcons.plus,
              size: KansoSizes.iconSmall,
              color: colors.accent,
            ),
            const SizedBox(width: KansoSpacing.xxs),
            Text(
              context.l10n.notePlanAdd,
              style: context.typography.label.copyWith(color: colors.accent),
            ),
          ],
        ),
      ),
    );
  }
}
