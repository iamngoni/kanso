// Kanso — timeline_empty_view.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/material.dart';

import '../../../core/bridge/api/timeline_types.dart';
import '../../../core/configs/kanso_icons.dart';
import '../../../core/configs/kanso_spacing.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../core/views/widgets/kanso_button.dart';
import '../../../core/views/widgets/kanso_empty_state.dart';

/// What the Timeline says when no note has dates: how to give them some, or,
/// for a notebook that has no start or end property at all, a button to
/// Plan settings.
class TimelineEmptyView extends StatelessWidget {
  const TimelineEmptyView({
    required this.reason,
    required this.onPlanSettings,
    super.key,
  });

  final TimelineEmpty reason;

  /// Opens the notebook's Plan settings.
  final VoidCallback onPlanSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final noRole = reason == TimelineEmpty.noRole;
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          KansoSpacing.md,
          KansoSpacing.md,
          KansoSpacing.md,
          KansoSpacing.xxl,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: KansoEmptyState.maxWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                noRole ? l10n.timelineEmptyNoRole : l10n.timelineEmptyNoDates,
                textAlign: TextAlign.center,
                style: context.typography.secondary,
              ),
              if (noRole) ...<Widget>[
                const SizedBox(height: KansoSpacing.lg),
                Center(
                  child: KansoButton(
                    label: l10n.planSettingsAction,
                    icon: KansoIcons.settings,
                    variant: KansoButtonVariant.secondary,
                    expanded: false,
                    onPressed: onPlanSettings,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
