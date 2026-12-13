// Kanso — fixture_timeline_repository.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'dart:math' as math;

import 'package:dartz/dartz.dart';
import 'package:kanso/core/bridge/api/timeline_types.dart';
import 'package:kanso/core/bridge/api/types.dart';
import 'package:kanso/core/models/data/application_error.dart';
import 'package:kanso/timeline/models/repos/abs/timeline_repository.dart';
import 'package:kanso/timeline/utils/timeline_days.dart';

/// 2026-12-10 as a day number: today in the Timeline's fixtures.
final int timelineToday = dayNumberOf(DateTime(2026, 12, 10));

/// A note of a fixture notebook, as the core hands it to the Timeline.
class FixtureNote {
  const FixtureNote(
    this.id,
    this.title, {
    this.first,
    this.last,
    this.parent,
    this.priority,
    this.done = false,
    this.blockedBy = const <String>[],
    this.milestone = false,
    this.progress,
    this.color = 0x5E7895,
  });

  final String id;
  final String title;

  /// The first and last day; both null for a note in the tray.
  final int? first;
  final int? last;

  /// The id of the note this one belongs to.
  final String? parent;

  /// "High", "Medium", "Low".
  final String? priority;
  final bool done;

  /// The ids of the notes it waits for.
  final List<String> blockedBy;
  final bool milestone;

  /// (done, total).
  final (int, int)? progress;
  final int color;
}

/// The day number of the [day] of December 2026.
int dec(int day) => dayNumberOf(DateTime(2026, 12, day));

/// The notes of a Projects notebook: Launch plan with children, a
/// milestone, a done note, a note that starts before its blocker ends (a red
/// arrow), and one in the tray.
final List<FixtureNote> projectNotes = <FixtureNote>[
  FixtureNote(
    'note:launch',
    'Launch plan',
    first: dec(8),
    last: dec(22),
    progress: (4, 9),
  ),
  FixtureNote(
    'note:design',
    'Design review',
    first: dec(8),
    last: dec(11),
    parent: 'note:launch',
    priority: 'High',
    progress: (1, 2),
    color: 0x7BAB78,
  ),
  FixtureNote(
    'note:build',
    'Build the beta',
    first: dec(10),
    last: dec(14),
    parent: 'note:launch',
    priority: 'High',
    blockedBy: const <String>['note:design'],
    progress: (3, 8),
  ),
  FixtureNote(
    'note:docs',
    'Ship the docs',
    first: dec(9),
    last: dec(10),
    parent: 'note:launch',
    priority: 'Medium',
    done: true,
    color: 0xC49A5A,
  ),
  FixtureNote(
    'note:beta',
    'Beta',
    first: dec(13),
    last: dec(13),
    parent: 'note:launch',
    milestone: true,
    progress: (4, 9),
  ),
  FixtureNote(
    'note:qa',
    'QA pass',
    first: dec(15),
    last: dec(19),
    parent: 'note:launch',
    priority: 'Medium',
    blockedBy: const <String>['note:build'],
    progress: (0, 4),
    color: 0x9B7BB5,
  ),
  FixtureNote(
    'note:release',
    'Release',
    first: dec(22),
    last: dec(22),
    parent: 'note:launch',
    milestone: true,
  ),
  const FixtureNote(
    'note:notes',
    'Write release notes',
    parent: 'note:launch',
    priority: 'Low',
  ),
];

/// The Timeline over [notes], laid out as the core does it, for a test.
class FixtureTimelineRepository implements TimelineRepository {
  FixtureTimelineRepository({
    List<FixtureNote>? notes,
    this.hasDates = true,
    this.truncated = false,
  }) : notes = notes ?? projectNotes;

  List<FixtureNote> notes;
  bool hasDates;
  bool truncated;

  /// What was asked for, in order.
  final List<TimelineRequest> requests = <TimelineRequest>[];

  /// The writes asked for, in order: note id and edit.
  final List<(String, TimelineEdit)> moves = <(String, TimelineEdit)>[];

  /// The notes marked done, in order.
  final List<String> doneMarked = <String>[];

  /// What the next write answers with; it counts tickets from 1.
  Either<ApplicationError, CardMoved>? nextAnswer;
  int _tickets = 0;

  /// Why the next reading fails, once.
  ApplicationError? failNext;

  @override
  Future<Either<ApplicationError, TimelineChart>> timeline(
    TimelineRequest request,
  ) async {
    requests.add(request);
    final error = failNext;
    if (error != null) {
      failNext = null;
      return Left<ApplicationError, TimelineChart>(error);
    }
    return Right<ApplicationError, TimelineChart>(
      layOut(
        notes,
        request,
        hasDates: hasDates,
        truncated: truncated,
      ),
    );
  }

  Either<ApplicationError, CardMoved> _answer(String what) {
    final answer = nextAnswer;
    if (answer != null) {
      nextAnswer = null;
      return answer;
    }
    return Right<ApplicationError, CardMoved>(
      CardMoved.changed(message: what, undo: ++_tickets),
    );
  }

  @override
  Future<Either<ApplicationError, CardMoved>> move(
    String noteId,
    TimelineEdit edit,
  ) async {
    moves.add((noteId, edit));
    return _answer('Moved');
  }

  @override
  Future<Either<ApplicationError, CardMoved>> markDone(String noteId) async {
    doneMarked.add(noteId);
    return _answer('Marked done');
  }
}

const List<String> _months = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const List<String> _weekdays = <String>[
  'Mo',
  'Tu',
  'We',
  'Th',
  'Fr',
  'Sa',
  'Su',
];

/// Lays [notes] out as the core's Timeline does: rows in order with their
/// bars, the header, the arrows and the tray. Grouped by parent, a parent is
/// a bracket over its children, which are indented.
TimelineChart layOut(
  List<FixtureNote> notes,
  TimelineRequest request, {
  bool hasDates = true,
  bool truncated = false,
}) {
  final zoom = request.zoom;
  final px = switch (zoom) {
    TimelineZoom.week => 40.0,
    TimelineZoom.month => 14.0,
    TimelineZoom.quarter => 5.0,
  };
  final scheduled = <FixtureNote>[
    for (final note in notes)
      if (note.first != null) note,
  ];
  final byParent = request.group is TimelineGroup_Parent;
  final ordered = <(FixtureNote, int)>[];
  if (byParent) {
    final roots = scheduled
        .where(
          (n) => n.parent == null || !scheduled.any((p) => p.id == n.parent),
        )
        .toList();
    void add(FixtureNote note, int depth) {
      ordered.add((note, depth));
      if (request.collapsed.contains(note.id)) {
        return;
      }
      for (final child in scheduled.where((n) => n.parent == note.id)) {
        add(child, depth + 1);
      }
    }

    for (final root in roots) {
      add(root, 0);
    }
  } else {
    final sorted = List<FixtureNote>.of(scheduled)
      ..sort((a, b) => a.first!.compareTo(b.first!));
    for (final note in sorted) {
      ordered.add((note, 0));
    }
  }
  var lo = request.today;
  var hi = request.today;
  for (final note in scheduled) {
    lo = math.min(lo, note.first!);
    hi = math.max(hi, note.last!);
  }
  var first = math.max(lo - 7, request.today - 1800);
  final last = math.min(hi + 28, request.today + 1800);
  first -= (first + 3) % 7;
  final days = math.min(
    math.max(last - first + 1, request.minDays),
    3600,
  );
  double xOf(int day) => (day - first) * px;

  final rows = <TimelineRow>[];
  final rowOf = <String, int>{};
  var y = 0.0;
  for (final (note, depth) in ordered) {
    final children = scheduled.where((n) => n.parent == note.id).toList();
    final bracket = byParent && children.isNotEmpty;
    final lo = bracket
        ? children.map((c) => c.first!).reduce(math.min)
        : note.first!;
    final hi = bracket
        ? children.map((c) => c.last!).reduce(math.max)
        : note.last!;
    final blockers = <String>[
      for (final id in note.blockedBy)
        for (final other in notes)
          if (other.id == id && !other.done) other.title,
    ];
    rowOf[note.id] = rows.length;
    rows.add(
      TimelineRow(
        kind: TimelineRowKind.note,
        y: y,
        height: 32,
        key: note.id,
        title: note.title,
        groupCount: 0,
        groupDone: 0,
        collapsed: request.collapsed.contains(note.id),
        depth: depth,
        bracket: bracket,
        foldable: bracket,
        foldCount: children.length,
        firstDay: lo,
        lastDay: hi,
        x: xOf(lo),
        width: math.max((hi - lo + 1) * px, 6),
        priorityRank: switch (note.priority) {
          'High' => 0,
          'Medium' => 1,
          'Low' => 2,
          _ => null,
        },
        priorityLabel: note.priority,
        milestone: note.milestone,
        done: note.done,
        blocked: blockers.isNotEmpty,
        blockedBy: blockers,
        progressDone: note.progress?.$1 ?? 0,
        progressTotal: note.progress?.$2 ?? 0,
        color: note.color,
        bookId: 'book:projects',
      ),
    );
    y += 32;
  }

  final arrows = <TimelineArrow>[];
  for (final (note, _) in ordered) {
    for (final id in note.blockedBy) {
      final from = rowOf[id];
      final to = rowOf[note.id];
      if (from == null || to == null) {
        continue;
      }
      final blockerRow = rows[from];
      final blockedRow = rows[to];
      final conflict = blockedRow.firstDay! <= blockerRow.lastDay!;
      arrows.add(
        TimelineArrow(
          blockerId: id,
          blockedId: note.id,
          points: route(
            (xOf(blockerRow.lastDay! + 1), blockerRow.y + 16),
            (xOf(blockedRow.firstDay!), blockedRow.y + 16),
          ),
          conflict: conflict,
          warning: conflict
              ? 'Starts before ${blockerRow.title} ends '
                    '(${_endLabel(blockerRow.lastDay!)})'
              : null,
        ),
      );
    }
  }

  final monthTicks = <TimelineTick>[];
  var month = DateTime.utc(
    dateOfDayNumber(first).year,
    dateOfDayNumber(first).month,
  );
  while (dayNumberOf(month) < first + days) {
    final next = DateTime.utc(month.year, month.month + 1);
    final from = math.max(dayNumberOf(month), first);
    final to = math.min(dayNumberOf(next), first + days);
    if (to > from) {
      final width = (to - from) * px;
      monthTicks.add(
        TimelineTick(
          x: xOf(from),
          width: width,
          label: width >= 96
              ? '${_months[month.month - 1]} ${month.year}'
              : width >= 44
              ? _months[month.month - 1].substring(0, 3)
              : '',
          day: from,
          weekend: false,
        ),
      );
    }
    month = next;
  }
  final dayTicks = <TimelineTick>[];
  if (zoom == TimelineZoom.week) {
    for (var day = first; day < first + days; day++) {
      final weekday = (day + 3) % 7;
      dayTicks.add(
        TimelineTick(
          x: xOf(day),
          width: px,
          label: '${_weekdays[weekday]} ${dateOfDayNumber(day).day}',
          day: day,
          weekend: weekday >= 5,
        ),
      );
    }
  } else {
    for (var day = first; day < first + days; day += 7) {
      dayTicks.add(
        TimelineTick(
          x: xOf(day),
          width: math.min(7, first + days - day) * px,
          label: '${dateOfDayNumber(day).day}',
          day: day,
          weekend: false,
        ),
      );
    }
  }
  return TimelineChart(
    bookId: request.bookId,
    bookName: 'Projects',
    zoom: zoom,
    pxPerDay: px,
    firstDay: first,
    days: days,
    width: days * px,
    height: y,
    today: request.today,
    monthTicks: monthTicks,
    dayTicks: dayTicks,
    rows: rows,
    arrows: arrows,
    tray: <TimelineTrayItem>[
      for (final note in notes)
        if (note.first == null)
          TimelineTrayItem(
            noteId: note.id,
            title: note.title,
            priorityRank: switch (note.priority) {
              'High' => 0,
              'Medium' => 1,
              'Low' => 2,
              _ => null,
            },
            priorityLabel: note.priority,
            color: note.color,
          ),
    ],
    groups: const <TimelineGroupChoice>[
      TimelineGroupChoice(group: TimelineGroup.none(), label: 'None'),
      TimelineGroupChoice(group: TimelineGroup.parent(), label: 'Parent'),
    ],
    group: request.group,
    empty: !hasDates
        ? TimelineEmpty.noRole
        : rows.isEmpty
        ? TimelineEmpty.noDates
        : null,
    hasDates: hasDates,
    truncated: truncated,
  );
}

/// The corners of a line from [from] to [to], as the core routes arrows.
List<TimelinePoint> route((double, double) from, (double, double) to) {
  const stub = 8.0;
  final (x1, y1) = from;
  final (x2, y2) = to;
  if (x2 - x1 >= 2 * stub) {
    final mid = x1 + math.min(math.max(stub, (x2 - x1) / 2), x2 - x1 - stub);
    return <TimelinePoint>[
      TimelinePoint(x: x1, y: y1),
      TimelinePoint(x: mid, y: y1),
      TimelinePoint(x: mid, y: y2),
      TimelinePoint(x: x2, y: y2),
    ];
  }
  final down = y2 >= y1 ? 1.0 : -1.0;
  final around = y1 + down * 16;
  return <TimelinePoint>[
    TimelinePoint(x: x1, y: y1),
    TimelinePoint(x: x1 + stub, y: y1),
    TimelinePoint(x: x1 + stub, y: around),
    TimelinePoint(x: x2 - stub, y: around),
    TimelinePoint(x: x2 - stub, y: y2),
    TimelinePoint(x: x2, y: y2),
  ];
}

/// "Dec 11": the day shown in a conflict warning.
String _endLabel(int day) {
  final date = dateOfDayNumber(day);
  return '${_months[date.month - 1].substring(0, 3)} ${date.day}';
}
