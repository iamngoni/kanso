// Kanso — timeline_options_sheet.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bridge/api/timeline_types.dart';
import '../../../core/configs/kanso_icons.dart';
import '../../../core/configs/kanso_spacing.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../core/views/widgets/kanso_bottom_sheet_route.dart';
import '../../../core/views/widgets/kanso_check_row.dart';
import '../../../core/views/widgets/kanso_settings_row.dart';
import '../../../core/views/widgets/kanso_sheet_group.dart';
import '../../../core/views/widgets/kanso_switch.dart';
import '../../../plan/views/widgets/plan_settings_sheet.dart';
import '../../state/timeline/timeline_bloc.dart';
import '../../utils/timeline_labels.dart';

/// How the Timeline is read: what its rows are grouped by, whether the
/// notebooks inside the notebook are in it, and the notebook's Plan
/// settings. Changes apply at once.
class TimelineOptionsSheet extends StatelessWidget {
  const TimelineOptionsSheet({required this.bookId, super.key});

  final String bookId;

  /// Shows the sheet over the whole app. It reads the [TimelineBloc] of
  /// [context].
  static Future<void> show(BuildContext context, String bookId) {
    final bloc = context.read<TimelineBloc>();
    return showKansoBottomSheet<void>(
      context,
      builder: (_) => BlocProvider<TimelineBloc>.value(
        value: bloc,
        child: TimelineOptionsSheet(bookId: bookId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<TimelineBloc>();
    return BlocBuilder<TimelineBloc, TimelineState>(
      builder: (context, state) {
        final choices =
            state.chart?.groups ??
            <TimelineGroupChoice>[
              const TimelineGroupChoice(
                group: TimelineGroup.none(),
                label: '',
              ),
            ];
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
                l10n.timelineOptions,
                style: context.typography.barTitle,
              ),
            ),
            KansoSheetGroup(
              title: l10n.timelineGroupBy,
              children: <Widget>[
                for (final choice in choices)
                  KansoCheckRow(
                    label: groupLabel(l10n, choice),
                    checked: choice.group == state.group,
                    onTap: () {
                      bloc.add(TimelineEvent.groupChanged(choice.group));
                    },
                  ),
              ],
            ),
            KansoSheetGroup(
              children: <Widget>[
                KansoSettingsRow(
                  label: l10n.timelineIncludeChildren,
                  trailing: KansoSwitch(
                    value: state.includeChildren,
                    onChanged: (include) => bloc.add(
                      TimelineEvent.childrenToggled(include: include),
                    ),
                  ),
                  onTap: () => bloc.add(
                    TimelineEvent.childrenToggled(
                      include: !state.includeChildren,
                    ),
                  ),
                ),
                KansoSettingsRow(
                  icon: KansoIcons.settings,
                  label: l10n.planSettingsAction,
                  chevron: true,
                  onTap: () {
                    Navigator.of(context).pop();
                    PlanSettingsSheet.show(context, bookId);
                  },
                ),
              ],
            ),
            const SizedBox(height: KansoSpacing.md),
          ],
        );
      },
    );
  }
}
