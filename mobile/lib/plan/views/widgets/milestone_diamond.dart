// Kanso — milestone_diamond.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/material.dart';

import '../../../core/utils/context_extensions.dart';

/// The diamond a milestone is drawn as, in place of a note's icon.
class MilestoneDiamond extends StatelessWidget {
  const MilestoneDiamond({this.size = 14, this.color, super.key});

  /// The width and height of the diamond's box.
  final double size;

  /// The fill; the accent colour when null.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final fill = color ?? context.colors.accent;
    // A square turned a quarter-turn and shrunk to fit its box.
    return Semantics(
      label: context.l10n.scheduleMilestone,
      excludeSemantics: true,
      child: SizedBox(
        width: size,
        height: size,
        child: Center(
          child: Transform.rotate(
            angle: 0.7853981633974483,
            child: Container(
              width: size * 0.7,
              height: size * 0.7,
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(size * 0.1),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
