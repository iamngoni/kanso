// Kanso — plan_done_section.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bridge/api/plan_types.dart';
import '../../../core/configs/kanso_spacing.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../core/views/widgets/kanso_check_row.dart';
import '../../../core/views/widgets/kanso_sheet_group.dart';
import '../../state/plan_settings/plan_settings_bloc.dart';
import 'plan_pick_sheet.dart';
import 'plan_role_tile.dart';

/// The "Done when" row of Plan settings and, under it, a checklist of the
/// options of the select it reads: the ones ticked mean a note is done.
class PlanDoneSection extends StatelessWidget {
  const PlanDoneSection({required this.state, super.key});

  final PlanSettingsState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final done = state.settings?.done;
    if (done == null) {
      return const SizedBox.shrink();
    }
    final key = state.doneKey;
    final select = done.candidates
        .where((candidate) => candidate.key == key)
        .firstOrNull;
    final missing = key != null && select == null;
    final bloc = context.read<PlanSettingsBloc>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        KansoSheetGroup(
          children: <Widget>[
            PlanRoleTile(
              label: done.label,
              help: done.help,
              value: key == null
                  ? l10n.planSettingsNone
                  : missing
                  ? l10n.planSettingsMissing(key)
                  : key,
              missing: missing,
              onTap: () async {
                final pick = await PlanPickSheet.show(
                  context,
                  title: done.label,
                  candidates: <String>[
                    for (final candidate in done.candidates) candidate.key,
                  ],
                  current: key == null
                      ? const PlanPick.unset()
                      : PlanPick.key(key: key),
                  usualKey: '',
                  allowNew: false,
                );
                if (pick == null) {
                  return;
                }
                bloc.add(
                  PlanSettingsEvent.doneKeyChanged(switch (pick) {
                    PlanPick_Key(:final key) => key,
                    _ => null,
                  }),
                );
              },
            ),
          ],
        ),
        if (select != null)
          Padding(
            padding: const EdgeInsets.only(top: KansoSpacing.xs),
            child: KansoSheetGroup(
              children: <Widget>[
                for (final option in select.options)
                  KansoCheckRow(
                    label: option,
                    checked: state.doneValues.contains(option),
                    onTap: () =>
                        bloc.add(PlanSettingsEvent.doneValueToggled(option)),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
