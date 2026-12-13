// Kanso — plan_settings_sheet.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bridge/api/plan_types.dart';
import '../../../core/configs/kanso_spacing.dart';
import '../../../core/models/data/load_status.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../core/views/widgets/kanso_bottom_sheet_route.dart';
import '../../../core/views/widgets/kanso_button.dart';
import '../../../core/views/widgets/kanso_inline_message.dart';
import '../../../core/views/widgets/kanso_sheet_group.dart';
import '../../../injection.dart';
import '../../state/plan_settings/plan_settings_bloc.dart';
import '../../utils/plan_labels.dart';
import 'plan_done_section.dart';
import 'plan_pick_sheet.dart';
import 'plan_role_tile.dart';

/// Which of a notebook's properties its board, Timeline and progress read:
/// a row for each role (start, end, priority, blocked by, parent,
/// milestone), the done rule with a checklist of its values, and, under
/// them, Use the usual names, Cancel and Save.
///
/// Nothing is written until Save, which also makes the properties that
/// "New property…" rows stand for; a refusal is said under the rows in the
/// core's words and the sheet stays.
class PlanSettingsSheet extends StatelessWidget {
  const PlanSettingsSheet({super.key});

  /// Shows the sheet over the whole app, for notebook [bookId].
  static Future<void> show(BuildContext context, String bookId) {
    return showKansoBottomSheet<void>(
      context,
      builder: (_) => BlocProvider<PlanSettingsBloc>(
        create: (_) =>
            getIt<PlanSettingsBloc>()..add(PlanSettingsEvent.started(bookId)),
        child: const PlanSettingsSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<PlanSettingsBloc, PlanSettingsState>(
      listenWhen: (before, now) => !before.saved && now.saved,
      listener: (context, state) => Navigator.of(context).maybePop(),
      builder: (context, state) {
        final settings = state.settings;
        final bloc = context.read<PlanSettingsBloc>();
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                KansoSpacing.md,
                KansoSpacing.sm,
                KansoSpacing.md,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.planSettingsTitle,
                    style: context.typography.barTitle,
                  ),
                  if (settings != null) ...<Widget>[
                    const SizedBox(height: KansoSpacing.xxs),
                    Text(settings.subtitle, style: context.typography.meta),
                  ],
                ],
              ),
            ),
            if (state.status == LoadStatus.failed)
              Padding(
                padding: const EdgeInsets.all(KansoSpacing.md),
                child: KansoInlineMessage(message: l10n.planSettingsLoadFailed),
              ),
            if (settings != null)
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.only(bottom: KansoSpacing.xs),
                  children: <Widget>[
                    KansoSheetGroup(
                      children: <Widget>[
                        for (final row in settings.rows)
                          PlanRoleTile(
                            label: row.label,
                            help: row.help,
                            value: _valueOf(context, row, state),
                            missing: _missing(row, state),
                            onTap: () async {
                              final pick = await PlanPickSheet.show(
                                context,
                                title: row.label,
                                candidates: row.candidates,
                                current:
                                    state.picks[row.role] ??
                                    const PlanPick.unset(),
                                usualKey: row.usualKey,
                              );
                              if (pick != null) {
                                bloc.add(
                                  PlanSettingsEvent.pickChanged(
                                    role: row.role,
                                    pick: pick,
                                  ),
                                );
                              }
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: KansoSpacing.xs),
                    PlanDoneSection(state: state),
                  ],
                ),
              ),
            if (settings != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  KansoSpacing.md,
                  KansoSpacing.xs,
                  KansoSpacing.md,
                  KansoSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (state.error case final error?)
                      Padding(
                        padding: const EdgeInsets.only(bottom: KansoSpacing.xs),
                        child: KansoInlineMessage(
                          message: planErrorWords(
                            error,
                            l10n.planSettingsFailed,
                          ),
                        ),
                      ),
                    KansoButton(
                      label: l10n.planSettingsUsualNames,
                      variant: KansoButtonVariant.quiet,
                      compact: true,
                      onPressed: () =>
                          bloc.add(const PlanSettingsEvent.usualNames()),
                    ),
                    const SizedBox(height: KansoSpacing.xs),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: KansoButton(
                            label: l10n.planSettingsCancel,
                            variant: KansoButtonVariant.secondary,
                            onPressed: () => Navigator.of(context).maybePop(),
                          ),
                        ),
                        const SizedBox(width: KansoSpacing.xs),
                        Expanded(
                          child: KansoButton(
                            label: l10n.planSettingsSave,
                            onPressed: state.saving
                                ? null
                                : () => bloc.add(
                                    const PlanSettingsEvent.saved(),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  /// What a row reads as: its property, "None", the usual key a New
  /// property… will make, or the property with "(missing)".
  String _valueOf(
    BuildContext context,
    PlanRoleRow row,
    PlanSettingsState state,
  ) {
    final l10n = context.l10n;
    return switch (state.picks[row.role] ?? const PlanPick.unset()) {
      PlanPick_Unset() => l10n.planSettingsNone,
      PlanPick_New() => row.usualKey,
      PlanPick_Key(:final key) =>
        _missing(row, state) ? l10n.planSettingsMissing(key) : key,
    };
  }

  /// Whether a row still names the property the core says is gone or no
  /// longer fits.
  bool _missing(PlanRoleRow row, PlanSettingsState state) {
    return switch (state.picks[row.role]) {
      PlanPick_Key(:final key) => !row.candidates.any(
        (candidate) => candidate.toLowerCase() == key.toLowerCase(),
      ),
      _ => false,
    };
  }
}
