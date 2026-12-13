// Kanso — timeline_days.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:intl/intl.dart';

/// The number of days since 1970-01-01 of [date]'s calendar day, as the
/// Timeline counts them (the core's day numbers).
int dayNumberOf(DateTime date) {
  final utc = DateTime.utc(date.year, date.month, date.day);
  return utc.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
}

/// Midnight on the device's clock of day number [day].
DateTime dateOfDayNumber(int day) {
  final utc = DateTime.fromMillisecondsSinceEpoch(
    day * Duration.millisecondsPerDay,
    isUtc: true,
  );
  return DateTime(utc.year, utc.month, utc.day);
}

/// "Dec 12": day number [day] in [locale]'s words.
String dayLabelOf(int day, String locale) =>
    DateFormat.MMMd(locale).format(dateOfDayNumber(day));

/// "Dec 12 – Dec 18", or "Dec 12" for one day.
String spanLabelOf(int first, int last, String locale) {
  final from = dayLabelOf(first, locale);
  return first == last ? from : '$from – ${dayLabelOf(last, locale)}';
}
