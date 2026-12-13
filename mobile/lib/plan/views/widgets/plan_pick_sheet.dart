// Kanso — plan_pick_sheet.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/material.dart';

import '../../../core/bridge/api/plan_types.dart';
import '../../../core/configs/kanso_spacing.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../core/views/widgets/kanso_bottom_sheet_route.dart';
import '../../../core/views/widgets/kanso_check_row.dart';
import '../../../core/views/widgets/kanso_sheet_group.dart';
import '../../../core/views/widgets/sheet_header.dart';

/// The properties that could play a role of a plan, then None, then New
/// property… (which makes the property the role usually reads). It pops
/// with what was picked, or nothing when it was closed.
class PlanPickSheet extends StatelessWidget {
  const PlanPickSheet({
    required this.title,
    required this.candidates,
    required this.current,
    required this.usualKey,
    required this.allowNew,
    super.key,
  });

  final String title;

  /// The properties that fit the role.
  final List<String> candidates;

  /// What the role is set to now.
  final PlanPick current;

  /// The key "New property…" makes.
  final String usualKey;

  /// Whether "New property…" is offered (the done rule has none).
  final bool allowNew;

  /// Shows the sheet over the whole app and completes with the pick.
  static Future<PlanPick?> show(
    BuildContext context, {
    required String title,
    required List<String> candidates,
    required PlanPick current,
    required String usualKey,
    bool allowNew = true,
  }) {
    return showKansoBottomSheet<PlanPick>(
      context,
      builder: (_) => PlanPickSheet(
        title: title,
        candidates: candidates,
        current: current,
        usualKey: usualKey,
        allowNew: allowNew,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final key = switch (current) {
      PlanPick_Key(:final key) => key,
      _ => null,
    };
    void pick(PlanPick value) => Navigator.of(context).pop(value);
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: KansoSpacing.md),
      children: <Widget>[
        SheetHeader(
          title: l10n.planSettingsPickTitle(title),
          actionLabel: l10n.planSettingsCancel,
        ),
        KansoSheetGroup(
          children: <Widget>[
            for (final candidate in candidates)
              KansoCheckRow(
                label: candidate,
                checked: key == candidate,
                onTap: () => pick(PlanPick.key(key: candidate)),
              ),
            KansoCheckRow(
              label: l10n.planSettingsNone,
              checked: current is PlanPick_Unset,
              onTap: () => pick(const PlanPick.unset()),
            ),
            if (allowNew)
              KansoCheckRow(
                label: l10n.planSettingsNewProperty,
                checked: current is PlanPick_New,
                onTap: () => pick(const PlanPick.new_()),
              ),
          ],
        ),
      ],
    );
  }
}
