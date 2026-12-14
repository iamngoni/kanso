// Kanso — timeline_toolbar.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bridge/api/timeline_types.dart';
import '../../../core/configs/kanso_spacing.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../core/views/widgets/kanso_chip.dart';
import '../../../core/views/widgets/kanso_segment.dart';
import '../../../core/views/widgets/kanso_segmented.dart';
import '../../state/timeline/timeline_bloc.dart';
import '../../utils/timeline_labels.dart';
import 'timeline_options_sheet.dart';

/// The controls over the chart: the zoom (Week, Month, Quarter), the way
/// the rows are grouped, Today, and the notebooks switch and Plan settings
/// behind the options.
class TimelineToolbar extends StatelessWidget {
  const TimelineToolbar({required this.state, required this.bookId, super.key});

  final TimelineState state;
  final String bookId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<TimelineBloc>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        KansoSpacing.md,
        KansoSpacing.xxs,
        KansoSpacing.md,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          KansoSegmented<TimelineZoom>(
            expanded: true,
            semanticLabel: l10n.timelineZoomLabel,
            selected: state.zoom,
            onChanged: (zoom) => bloc.add(TimelineEvent.zoomChanged(zoom)),
            segments: <KansoSegment<TimelineZoom>>[
              for (final zoom in TimelineZoom.values)
                KansoSegment<TimelineZoom>(
                  value: zoom,
                  label: zoomLabel(l10n, zoom),
                ),
            ],
          ),
          Row(
            children: <Widget>[
              KansoChip(
                label: groupButtonLabel(l10n, state.chart, state.group),
                onTap: () => TimelineOptionsSheet.show(context, bookId),
              ),
              const Spacer(),
              KansoChip(
                label: l10n.timelineToday,
                onTap: () => bloc.add(const TimelineEvent.todayPressed()),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
