// Kanso — timeline_handle.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/material.dart';

import '../../../core/utils/context_extensions.dart';
import '../../utils/timeline_geometry.dart';

/// The round handle on an end of the selected bar: drag it sideways to
/// change when the note starts or ends. Its touch target is 44 points; the
/// circle drawn in it is smaller, so it does not hide the bar.
class TimelineHandle extends StatelessWidget {
  const TimelineHandle({
    required this.semanticLabel,
    required this.onStart,
    required this.onUpdate,
    required this.onEnd,
    super.key,
  });

  final String semanticLabel;

  /// The finger took hold.
  final VoidCallback onStart;

  /// The finger moved sideways by this many points since the last call.
  final ValueChanged<double> onUpdate;

  /// The finger let go.
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      label: semanticLabel,
      slider: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragStart: (_) => onStart(),
        onHorizontalDragUpdate: (details) => onUpdate(details.delta.dx),
        onHorizontalDragEnd: (_) => onEnd(),
        onHorizontalDragCancel: onEnd,
        child: SizedBox.square(
          dimension: timelineHandleTarget,
          child: Center(
            child: Container(
              width: timelineHandleSize,
              height: timelineHandleSize,
              decoration: BoxDecoration(
                color: colors.editor,
                shape: BoxShape.circle,
                border: Border.all(color: colors.accent, width: 2.5),
                boxShadow: const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
