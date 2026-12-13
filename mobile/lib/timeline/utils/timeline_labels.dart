// Kanso — timeline_labels.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import '../../core/bridge/api/timeline_types.dart';
import '../../gen/l10n/app_localizations.dart';

/// What a way of grouping the rows is called: the words for None and
/// Parent, and the property's own name for the others.
String groupLabel(AppLocalizations l10n, TimelineGroupChoice choice) {
  return switch (choice.group) {
    TimelineGroup_None() => l10n.timelineGroupNone,
    TimelineGroup_Parent() => l10n.timelineGroupParent,
    TimelineGroup_Property() => choice.label,
  };
}

/// What a zoom is called.
String zoomLabel(AppLocalizations l10n, TimelineZoom zoom) {
  return switch (zoom) {
    TimelineZoom.week => l10n.timelineZoomWeek,
    TimelineZoom.month => l10n.timelineZoomMonth,
    TimelineZoom.quarter => l10n.timelineZoomQuarter,
  };
}

/// The words the group button shows: "Group: Parent".
String groupButtonLabel(
  AppLocalizations l10n,
  TimelineChart? chart,
  TimelineGroup group,
) {
  final choices = chart?.groups ?? const <TimelineGroupChoice>[];
  for (final choice in choices) {
    if (choice.group == group) {
      return l10n.timelineGroupButton(groupLabel(l10n, choice));
    }
  }
  return l10n.timelineGroupButton(l10n.timelineGroupNone);
}
