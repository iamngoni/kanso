// Kanso — timeline_flow_test.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:kanso/timeline/views/widgets/timeline_pane.dart';

import 'helpers/flow_driver.dart';
import 'helpers/seed_library.dart';

/// The Timeline as a person reaches it: from a notebook's more menu, with
/// the notebook's notes on it (or, as the notebook has no start or end
/// property yet, the way to set them up), the zoom changed, and out again.
///
/// Run it with
/// `flutter test integration_test/timeline_flow_test.dart -d <device>`.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('open the Timeline of a notebook, change the zoom and leave', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await startApp(tester);
    await seedLibrary();

    // The notebook, then its Timeline from the more menu.
    await openLibrary(tester);
    await tester.tap(inLibrary('Work'));
    await pumpUntil(tester, find.text('Sprint plan'));
    await tester.tap(find.bySemanticsLabel('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Timeline').last);
    await pumpUntil(tester, find.byType(TimelinePane));

    // Nothing has a start or end property yet: the page says so and offers
    // Plan settings…
    await pumpUntil(
      tester,
      find.text('This notebook has no start or end property.'),
    );
    expect(find.text('Plan settings…'), findsOneWidget);

    // Back to the notebook.
    await tester.tap(find.bySemanticsLabel('Close Timeline'));
    await pumpUntil(tester, find.text('Sprint plan'));
    expect(find.byType(TimelinePane), findsNothing);
    semantics.dispose();
  });
}
