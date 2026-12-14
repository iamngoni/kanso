// Kanso — timeline_tray.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/bridge/api/timeline_types.dart';
import '../../../core/configs/kanso_icons.dart';
import '../../../core/configs/kanso_radii.dart';
import '../../../core/configs/kanso_shadows.dart';
import '../../../core/configs/kanso_sizes.dart';
import '../../../core/configs/kanso_spacing.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../core/views/widgets/kanso_icon.dart';
import '../../../core/views/widgets/kanso_pressable.dart';
import '../../../plan/views/widgets/priority_chip.dart';

/// The Unscheduled tray: a sheet at the foot of the Timeline that lists the
/// notes with no dates. Its header, "Unscheduled · 4", opens and closes it.
/// Touch and hold a note in it, then drag it onto a day of the chart to give
/// it that day; a tap asks what else can be done with it.
class TimelineTray extends StatelessWidget {
  const TimelineTray({
    required this.items,
    required this.open,
    required this.onTap,
    super.key,
  });

  final List<TimelineTrayItem> items;

  /// Whether the notes are listed, or only the header shows.
  final ValueNotifier<bool> open;

  /// A tap on a note.
  final ValueChanged<TimelineTrayItem> onTap;

  /// The height of the header alone.
  static const double headerHeight = 52;

  /// The height with the notes listed.
  static const double openHeight = 140;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final typography = context.typography;
    return ValueListenableBuilder<bool>(
      valueListenable: open,
      builder: (context, isOpen, _) {
        return Container(
          height: isOpen ? openHeight : headerHeight,
          decoration: BoxDecoration(
            color: colors.elevated,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(KansoRadii.large),
            ),
            border: Border(top: BorderSide(color: colors.divider)),
            boxShadow: KansoShadows.floating(context.brightness),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              KansoPressable(
                onTap: () => open.value = !isOpen,
                semanticLabel: l10n.timelineUnscheduled(items.length),
                child: SizedBox(
                  height: headerHeight - 1,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: KansoSpacing.md,
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            l10n.timelineUnscheduled(items.length),
                            style: typography.label.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        KansoIcon(
                          isOpen
                              ? KansoIcons.chevronDown
                              : KansoIcons.chevronRight,
                          size: KansoSizes.iconSmall,
                          color: colors.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (isOpen)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: KansoSpacing.md,
                        ),
                        child: Text(
                          l10n.timelineUnscheduledHint,
                          style: typography.meta,
                        ),
                      ),
                      const SizedBox(height: KansoSpacing.xs),
                      Expanded(
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(
                            horizontal: KansoSpacing.md,
                          ),
                          itemCount: items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(width: KansoSpacing.xs),
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return LongPressDraggable<TimelineTrayItem>(
                              data: item,
                              dragAnchorStrategy: pointerDragAnchorStrategy,
                              onDragStarted: () {
                                unawaited(HapticFeedback.selectionClick());
                              },
                              feedback: Material(
                                color: Colors.transparent,
                                child: TimelineTrayChip(
                                  item: item,
                                  lifted: true,
                                ),
                              ),
                              childWhenDragging: Opacity(
                                opacity: 0.35,
                                child: TimelineTrayChip(item: item),
                              ),
                              child: GestureDetector(
                                onTap: () => onTap(item),
                                child: TimelineTrayChip(item: item),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: KansoSpacing.sm),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// A note in the tray: a card with its title and priority.
class TimelineTrayChip extends StatelessWidget {
  const TimelineTrayChip({required this.item, this.lifted = false, super.key});

  final TimelineTrayItem item;

  /// It is being carried: drawn raised.
  final bool lifted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = item.priorityLabel;
    final rank = item.priorityRank;
    final stripe = item.color == null
        ? colors.accent
        : Color(0xFF000000 | item.color!);
    return Container(
      constraints: const BoxConstraints(maxWidth: 220, minHeight: 44),
      padding: const EdgeInsets.symmetric(
        horizontal: KansoSpacing.sm,
        vertical: KansoSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: colors.editor,
        borderRadius: KansoRadii.mediumBorder,
        border: Border.all(color: lifted ? colors.accent : colors.divider),
        boxShadow: lifted ? KansoShadows.floating(context.brightness) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 4,
            height: 24,
            decoration: BoxDecoration(
              color: stripe,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: KansoSpacing.xs),
          Flexible(
            child: Text(
              item.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.typography.secondary.copyWith(
                color: colors.text,
              ),
            ),
          ),
          if (label != null && rank != null) ...<Widget>[
            const SizedBox(width: KansoSpacing.xs),
            PriorityChip(label: label, rank: rank),
          ],
        ],
      ),
    );
  }
}
