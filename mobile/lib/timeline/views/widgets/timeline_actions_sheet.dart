// Kanso — timeline_actions_sheet.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/material.dart';

import '../../../core/configs/kanso_icons.dart';
import '../../../core/configs/kanso_spacing.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../core/views/widgets/kanso_bottom_sheet_route.dart';
import '../../../core/views/widgets/kanso_settings_row.dart';
import '../../../core/views/widgets/kanso_sheet_group.dart';

/// What the actions sheet of a note on the Timeline can ask for.
enum TimelineAction {
  /// Open the note.
  open,

  /// Mark the note done.
  markDone,

  /// Take the start and end off the note, so it goes to Unscheduled.
  clearDates,

  /// Give an Unscheduled note today's date.
  scheduleToday,

  /// Open the notebook's Plan settings.
  planSettings,
}

/// What can be done with one note of the Timeline: open it, mark it done,
/// clear its dates, and the notebook's Plan settings. A note in the
/// Unscheduled tray can be scheduled for today instead of clearing dates it
/// has not got.
class TimelineActionsSheet extends StatelessWidget {
  const TimelineActionsSheet({
    required this.title,
    required this.done,
    required this.scheduled,
    super.key,
  });

  /// The note's title.
  final String title;

  /// The note is done already: Mark done is left out.
  final bool done;

  /// The note has dates (it is on the chart), not in the tray.
  final bool scheduled;

  /// Shows the sheet over the whole app and completes with the action
  /// chosen, or null.
  static Future<TimelineAction?> show(
    BuildContext context, {
    required String title,
    required bool done,
    required bool scheduled,
  }) {
    return showKansoBottomSheet<TimelineAction>(
      context,
      builder: (_) =>
          TimelineActionsSheet(title: title, done: done, scheduled: scheduled),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    void choose(TimelineAction action) => Navigator.of(context).pop(action);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            KansoSpacing.md,
            KansoSpacing.xs,
            KansoSpacing.md,
            0,
          ),
          child: Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.typography.barTitle,
          ),
        ),
        KansoSheetGroup(
          dividerIndent: KansoSettingsRow.iconInset,
          children: <Widget>[
            KansoSettingsRow(
              icon: KansoIcons.fileText,
              label: l10n.timelineActionOpen,
              onTap: () => choose(TimelineAction.open),
            ),
            if (!done)
              KansoSettingsRow(
                icon: KansoIcons.circleCheck,
                label: l10n.timelineActionMarkDone,
                onTap: () => choose(TimelineAction.markDone),
              ),
            if (scheduled)
              KansoSettingsRow(
                icon: KansoIcons.eraser,
                label: l10n.timelineActionClearDates,
                onTap: () => choose(TimelineAction.clearDates),
              )
            else
              KansoSettingsRow(
                icon: KansoIcons.calendarDays,
                label: l10n.timelineActionScheduleToday,
                onTap: () => choose(TimelineAction.scheduleToday),
              ),
            KansoSettingsRow(
              icon: KansoIcons.settings,
              label: l10n.planSettingsAction,
              onTap: () => choose(TimelineAction.planSettings),
            ),
          ],
        ),
        const SizedBox(height: KansoSpacing.md),
      ],
    );
  }
}
