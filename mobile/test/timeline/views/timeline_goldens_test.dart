// Kanso — timeline_goldens_test.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/bridge/api/timeline_types.dart';
import 'package:kanso/timeline/state/timeline/timeline_bloc.dart';

import '../../helpers/fixture_timeline_repository.dart';
import '../../helpers/golden.dart';
import '../../helpers/kanso_viewport.dart';
import 'timeline_harness.dart';

// no-prop-test: pictures.
void main() {
  final viewports = <KansoViewport>[
    KansoViewport.phone,
    KansoViewport.iPadPortrait,
    KansoViewport.iPadLandscape,
    KansoViewport.androidTablet,
  ];
  for (final brightness in Brightness.values) {
    for (final viewport in viewports) {
      testWidgets(
        'the week grouped by parent, ${viewport.slug}, ${brightness.name}',
        (tester) async {
          final harness = await TimelineHarness.start(
            minDays: (viewport.size.width / 40).ceil(),
          );
          harness.bloc.add(
            const TimelineEvent.groupChanged(TimelineGroup.parent()),
          );
          await tester.runAsync(pumpEventQueue);
          await expectGoldenOnBothPlatforms(
            tester,
            harness.pane,
            name: '${viewport.slug}_timeline_week_parent_${brightness.name}',
            viewport: viewport,
            brightness: brightness,
          );
        },
      );

      testWidgets(
        'the empty Timeline, ${viewport.slug}, ${brightness.name}',
        (tester) async {
          final harness = await TimelineHarness.start(
            timeline: FixtureTimelineRepository(
              notes: const <FixtureNote>[
                FixtureNote('note:a', 'Write release notes', priority: 'Low'),
                FixtureNote('note:b', 'Plan the offsite', priority: 'High'),
                FixtureNote('note:c', 'Tidy the backlog'),
              ],
            ),
            minDays: (viewport.size.width / 40).ceil(),
          );
          await expectGoldenOnBothPlatforms(
            tester,
            harness.pane,
            name: '${viewport.slug}_timeline_empty_${brightness.name}',
            viewport: viewport,
            brightness: brightness,
          );
        },
      );
    }
  }
}
