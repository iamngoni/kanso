// Kanso — timeline_pane.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/bridge/api/timeline_types.dart';
import '../../../core/bridge/api/types.dart';
import '../../../core/configs/kanso_icons.dart';
import '../../../core/configs/kanso_spacing.dart';
import '../../../core/models/data/browse_location.dart';
import '../../../core/models/data/load_status.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../core/views/widgets/kanso_button.dart';
import '../../../core/views/widgets/kanso_icon_button.dart';
import '../../../core/views/widgets/kanso_message_card.dart';
import '../../../core/views/widgets/kanso_notice.dart';
import '../../../core/views/widgets/kanso_top_bar.dart';
import '../../../journal/utils/open_made_note.dart';
import '../../../plan/views/widgets/plan_settings_sheet.dart';
import '../../models/data/timeline_notice.dart';
import '../../state/timeline/timeline_bloc.dart';
import 'timeline_actions_sheet.dart';
import 'timeline_chart_view.dart';
import 'timeline_empty_view.dart';
import 'timeline_options_sheet.dart';
import 'timeline_selection_bar.dart';
import 'timeline_toolbar.dart';
import 'timeline_tray.dart';

/// The Timeline of a notebook: a bar, the controls, the chart and, at the
/// foot, the Unscheduled tray and the strip of the selected bar. It reads
/// the [TimelineBloc] above it.
///
/// [onOpen] opens a note; by default the note opens on a page of its own, so
/// back is the Timeline.
class TimelinePane extends StatefulWidget {
  const TimelinePane({required this.bookId, this.onOpen, super.key});

  final String bookId;
  final ValueChanged<String>? onOpen;

  /// How wide the pinned title column is at [width] points of window: 300 on
  /// a wide tablet, 240 on a narrower one, and what fits a phone.
  static double titleWidthFor(double width) {
    if (width >= 1000) {
      return 300;
    }
    return width >= 600 ? 240 : 140;
  }

  @override
  State<TimelinePane> createState() => _TimelinePaneState();
}

class _TimelinePaneState extends State<TimelinePane> {
  final ValueNotifier<bool> _trayOpen = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _trayOpen.dispose();
    super.dispose();
  }

  void _open(String noteId) {
    final open = widget.onOpen;
    if (open != null) {
      open(noteId);
    } else {
      openNoteById(context, noteId, push: true);
    }
  }

  TimelineRow? _row(TimelineChart? chart, String? id) {
    if (chart == null || id == null) {
      return null;
    }
    for (final row in chart.rows) {
      if (row.key == id) {
        return row;
      }
    }
    return null;
  }

  Future<void> _actions(String noteId) async {
    final bloc = context.read<TimelineBloc>();
    final row = _row(bloc.state.chart, noteId);
    if (row == null) {
      return;
    }
    bloc.add(TimelineEvent.selected(noteId));
    final action = await TimelineActionsSheet.show(
      context,
      title: row.title,
      done: row.done,
      scheduled: true,
    );
    await _perform(action, noteId);
  }

  Future<void> _trayActions(TimelineTrayItem item) async {
    final action = await TimelineActionsSheet.show(
      context,
      title: item.title,
      done: false,
      scheduled: false,
    );
    await _perform(action, item.noteId);
  }

  Future<void> _perform(TimelineAction? action, String noteId) async {
    if (!mounted || action == null) {
      return;
    }
    final bloc = context.read<TimelineBloc>();
    switch (action) {
      case TimelineAction.open:
        _open(noteId);
      case TimelineAction.markDone:
        bloc.add(TimelineEvent.doneMarked(noteId));
      case TimelineAction.clearDates:
        bloc.add(
          TimelineEvent.datesChanged(
            noteId: noteId,
            edit: const TimelineEdit.clear(),
          ),
        );
      case TimelineAction.scheduleToday:
        bloc.add(
          TimelineEvent.datesChanged(
            noteId: noteId,
            edit: TimelineEdit.set_(day: bloc.state.today),
          ),
        );
      case TimelineAction.planSettings:
        await PlanSettingsSheet.show(context, widget.bookId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final bloc = context.read<TimelineBloc>();
    final width = MediaQuery.sizeOf(context).width;
    return ColoredBox(
      color: colors.editor,
      child: BlocBuilder<TimelineBloc, TimelineState>(
        builder: (context, state) {
          final chart = state.chart;
          return Stack(
            children: <Widget>[
              Column(
                children: <Widget>[
                  KansoTopBar(
                    bordered: false,
                    leading: KansoIconButton(
                      icon: KansoIcons.chevronLeft,
                      semanticLabel: l10n.timelineBack,
                      onPressed: () => _close(context),
                    ),
                    title: l10n.timelineTitle,
                    subtitle: chart?.bookName,
                    trailing: <Widget>[
                      KansoIconButton(
                        icon: KansoIcons.ellipsis,
                        semanticLabel: l10n.timelineOptions,
                        onPressed: () =>
                            TimelineOptionsSheet.show(context, widget.bookId),
                      ),
                    ],
                  ),
                  TimelineToolbar(state: state, bookId: widget.bookId),
                  Expanded(child: _content(context, state, width)),
                ],
              ),
              if (state.notice != null)
                PositionedDirectional(
                  start: KansoSpacing.md,
                  end: KansoSpacing.md,
                  bottom:
                      MediaQuery.paddingOf(context).bottom +
                      KansoSpacing.xl +
                      _overlayHeight(state),
                  child: KansoNotice(
                    message: switch (state.notice!) {
                      TimelineNotice.moved => l10n.timelineNoticeMoved,
                      TimelineNotice.locked => l10n.timelineNoticeLocked,
                      TimelineNotice.failed => l10n.timelineNoticeFailed,
                    },
                    dismissLabel: l10n.timelineNoticeDismiss,
                    onDismiss: () =>
                        bloc.add(const TimelineEvent.noticeDismissed()),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  /// How much of the foot of the chart the strip and the tray cover.
  double _overlayHeight(TimelineState state) {
    final chart = state.chart;
    if (chart == null) {
      return 0;
    }
    final row = _row(chart, state.selectedId);
    var height = row == null ? 0.0 : TimelineSelectionBar.height;
    if (chart.hasDates && chart.tray.isNotEmpty) {
      height += _trayOpen.value
          ? TimelineTray.openHeight
          : TimelineTray.headerHeight;
    }
    return height;
  }

  Widget _content(BuildContext context, TimelineState state, double width) {
    final l10n = context.l10n;
    final chart = state.chart;
    final bloc = context.read<TimelineBloc>();
    if (state.status == LoadStatus.failed && chart == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(KansoSpacing.md),
          child: KansoMessageCard(
            icon: KansoIcons.fileText,
            title: l10n.timelineFailedTitle,
            message: l10n.timelineFailedMessage,
            actions: <Widget>[
              KansoButton(
                label: l10n.retry,
                onPressed: () => bloc.add(const TimelineEvent.retried()),
              ),
            ],
          ),
        ),
      );
    }
    if (chart == null) {
      return const SizedBox.shrink();
    }
    if (chart.empty == TimelineEmpty.noRole) {
      return TimelineEmptyView(
        reason: TimelineEmpty.noRole,
        onPlanSettings: () => PlanSettingsSheet.show(context, widget.bookId),
      );
    }
    final bottom = MediaQuery.paddingOf(context).bottom;
    final selected = _row(chart, state.selectedId);
    final warning = selected == null ? null : _warningOf(chart, selected.key);
    return ValueListenableBuilder<bool>(
      valueListenable: _trayOpen,
      builder: (context, open, _) {
        final tray = chart.hasDates && chart.tray.isNotEmpty;
        final inset =
            (selected == null ? 0.0 : TimelineSelectionBar.height) +
            (tray
                ? (open ? TimelineTray.openHeight : TimelineTray.headerHeight)
                : 0.0);
        return Stack(
          children: <Widget>[
            Column(
              children: <Widget>[
                Expanded(
                  child: Stack(
                    children: <Widget>[
                      TimelineChartView(
                        chart: chart,
                        selectedId: state.selectedId,
                        scroll: state.scroll,
                        titleWidth: TimelinePane.titleWidthFor(width),
                        bottomInset: inset + KansoSpacing.md,
                        onOpen: _open,
                        onSelect: (id) => bloc.add(TimelineEvent.selected(id)),
                        onEdit: (id, edit) => bloc.add(
                          TimelineEvent.datesChanged(noteId: id, edit: edit),
                        ),
                        onFold: (key) =>
                            bloc.add(TimelineEvent.foldToggled(key)),
                        onZoom: (zoom, day) => bloc.add(
                          TimelineEvent.zoomChanged(zoom, focusDay: day),
                        ),
                        onActions: (id) => unawaited(_actions(id)),
                        onDrop: (id, day) => bloc.add(
                          TimelineEvent.datesChanged(
                            noteId: id,
                            edit: TimelineEdit.set_(day: day),
                          ),
                        ),
                        onViewport: (days) =>
                            bloc.add(TimelineEvent.viewportChanged(days)),
                      ),
                      if (chart.empty == TimelineEmpty.noDates)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: TimelineEmptyView(
                              reason: TimelineEmpty.noDates,
                              onPlanSettings: () {},
                            ),
                          ),
                        ),
                      if (chart.truncated)
                        PositionedDirectional(
                          top: 0,
                          end: KansoSpacing.xs,
                          child: IgnorePointer(
                            child: Text(
                              l10n.timelineTruncated,
                              style: context.typography.meta,
                            ),
                          ),
                        ),
                      PositionedDirectional(
                        start: 0,
                        end: 0,
                        bottom: 0,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            if (selected != null)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: KansoSpacing.sm,
                                ),
                                child: TimelineSelectionBar(
                                  title: selected.title,
                                  warning: warning,
                                  onActions: () =>
                                      unawaited(_actions(selected.key)),
                                ),
                              ),
                            if (tray)
                              TimelineTray(
                                items: chart.tray,
                                open: _trayOpen,
                                onTap: (item) => unawaited(_trayActions(item)),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    KansoSpacing.md,
                    KansoSpacing.xs,
                    KansoSpacing.md,
                    math.max(KansoSpacing.sm, bottom),
                  ),
                  child: Text(
                    l10n.timelineHint,
                    textAlign: TextAlign.center,
                    style: context.typography.meta,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  /// "Starts before Design review ends (Dec 5)" for the selected note, when
  /// an arrow into it runs backwards.
  String? _warningOf(TimelineChart chart, String noteId) {
    for (final arrow in chart.arrows) {
      if (arrow.blockedId == noteId && arrow.conflict) {
        return arrow.warning;
      }
    }
    return null;
  }

  void _close(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(
        BrowseLocation.place(ListPlace.notebook(id: widget.bookId)).location,
      );
    }
  }
}
