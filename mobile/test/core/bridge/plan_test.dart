// Kanso — plan_test.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter_test/flutter_test.dart';

import '../../helpers/core_library.dart';
import 'suites/plan_suite.dart';

void main() {
  setUpAll(initCoreForTests);
  planSuite(openTestLibrary);
}
