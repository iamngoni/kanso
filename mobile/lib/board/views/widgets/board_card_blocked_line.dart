// Kanso — board_card_blocked_line.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/material.dart';

import '../../../core/configs/kanso_icons.dart';
import '../../../core/configs/kanso_sizes.dart';
import '../../../core/configs/kanso_spacing.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../core/views/widgets/kanso_icon.dart';

/// The line on a blocked card: a lock and "Blocked by API contract, Design
/// review". It is also the card's tooltip, so a long press on the lock (or
/// a screen reader) says what the card waits for.
class BoardCardBlockedLine extends StatelessWidget {
  const BoardCardBlockedLine({required this.titles, super.key});

  /// What the card waits for, by name; may be empty (a note that waits for
  /// notes the reader can't see).
  final List<String> titles;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final words = titles.isEmpty
        ? context.l10n.notePlanBlockedBy
        : context.l10n.boardCardBlockedBy(titles.join(', '));
    return Tooltip(
      message: words,
      child: Semantics(
        label: words,
        excludeSemantics: true,
        child: Row(
          children: <Widget>[
            KansoIcon(
              KansoIcons.hourglass,
              size: KansoSizes.glyph,
              color: colors.textMuted,
            ),
            const SizedBox(width: KansoSpacing.xxs),
            Expanded(
              child: Text(
                words,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.typography.meta,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
