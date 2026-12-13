// Kanso — timeline_selection_bar.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/material.dart';

import '../../../core/configs/kanso_icons.dart';
import '../../../core/configs/kanso_radii.dart';
import '../../../core/configs/kanso_shadows.dart';
import '../../../core/configs/kanso_spacing.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../core/views/widgets/kanso_button.dart';

/// The strip over the chart that names the selected bar, says when its
/// dependency arrow runs backwards, and has the Actions button: Open, Mark
/// done, Clear dates and Plan settings, for a person who does not know a
/// touch and hold does the same.
class TimelineSelectionBar extends StatelessWidget {
  const TimelineSelectionBar({
    required this.title,
    required this.onActions,
    this.warning,
    super.key,
  });

  final String title;

  /// "Starts before API contract ends (Dec 12)", when it does.
  final String? warning;

  /// Asks what to do with the note.
  final VoidCallback onActions;

  /// The height of the strip, for the room the chart leaves under its rows.
  static const double height = 56;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typography = context.typography;
    final note = warning;
    return Container(
      height: height,
      padding: const EdgeInsetsDirectional.only(
        start: KansoSpacing.md,
        end: KansoSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: colors.elevated,
        borderRadius: KansoRadii.mediumBorder,
        border: Border.all(color: colors.divider),
        boxShadow: KansoShadows.floating(context.brightness),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  context.l10n.timelineSelectedBar(title),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: typography.label.copyWith(fontWeight: FontWeight.w600),
                ),
                if (note != null)
                  Text(
                    note,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: typography.meta.copyWith(color: colors.danger),
                  ),
              ],
            ),
          ),
          KansoButton(
            label: context.l10n.timelineActions,
            icon: KansoIcons.ellipsis,
            variant: KansoButtonVariant.quiet,
            expanded: false,
            compact: true,
            onPressed: onActions,
          ),
        ],
      ),
    );
  }
}
