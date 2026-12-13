// Kanso — fixture_plan_repository.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:dartz/dartz.dart';
import 'package:kanso/core/bridge/api/plan_types.dart';
import 'package:kanso/core/models/data/application_error.dart';
import 'package:kanso/plan/models/repos/abs/plan_repository.dart';

/// The Plan settings of a notebook "Work" as the core words them: usual
/// names for end, priority and blocked by, a retyped property under Parent
/// ("(missing)"), and a done rule over `stage`.
PlanSettings workPlanSettings() => const PlanSettings(
  bookId: 'book:work',
  name: 'Work',
  subtitle:
      "Which of this notebook's properties the board, Timeline and "
      'progress read.',
  rows: <PlanRoleRow>[
    PlanRoleRow(
      role: PlanRole.start,
      label: 'Start',
      help: 'When work on a note begins.',
      missing: false,
      candidates: <String>['start-day'],
      usualKey: 'start',
    ),
    PlanRoleRow(
      role: PlanRole.end,
      label: 'End',
      help: 'When a note is due.',
      key: 'due',
      missing: false,
      candidates: <String>['start-day', 'due'],
      usualKey: 'due',
    ),
    PlanRoleRow(
      role: PlanRole.priority,
      label: 'Priority',
      help: 'A select whose options run from highest to lowest.',
      key: 'priority',
      missing: false,
      candidates: <String>['stage', 'priority'],
      usualKey: 'priority',
    ),
    PlanRoleRow(
      role: PlanRole.blockedBy,
      label: 'Blocked by',
      help: 'Links to the notes this one waits for.',
      key: 'blocked-by',
      missing: false,
      candidates: <String>['blocked-by'],
      usualKey: 'blocked-by',
    ),
    PlanRoleRow(
      role: PlanRole.parent,
      label: 'Parent',
      help: 'A link to the note this one belongs to.',
      key: 'epic',
      missing: true,
      candidates: <String>[],
      usualKey: 'parent',
    ),
    PlanRoleRow(
      role: PlanRole.milestone,
      label: 'Milestone',
      help: 'Yes marks a milestone.',
      missing: false,
      candidates: <String>[],
      usualKey: 'milestone',
    ),
  ],
  done: PlanDoneRow(
    label: 'Done when',
    help:
        'Which values mean a note is finished. A completed status always '
        'counts.',
    key: 'stage',
    missing: false,
    candidates: <PlanSelect>[
      PlanSelect(
        key: 'stage',
        options: <String>['Planned', 'In progress', 'Done'],
      ),
      PlanSelect(key: 'priority', options: <String>['High', 'Medium', 'Low']),
    ],
    values: <String>['Done'],
  ),
);

/// A note's plan with a done blocker, an open one and a missing one, and a
/// note waiting for it.
const NotePlan blockedNotePlan = NotePlan(
  blockedByKey: 'blocked-by',
  blockedBy: <PlanLink>[
    PlanLink(
      noteId: 'note:api',
      title: 'API contract',
      state: PlanLinkState.done,
    ),
    PlanLink(
      noteId: 'note:design',
      title: 'Design review',
      state: PlanLinkState.open,
    ),
    PlanLink(title: 'Legal sign-off', state: PlanLinkState.missing),
  ],
  blocking: <PlanLink>[
    PlanLink(
      noteId: 'note:launch',
      title: 'Launch day',
      state: PlanLinkState.open,
    ),
  ],
  circular: 'Circular: Design review → Build the beta → Design review',
  blocked: true,
  done: 7,
  total: 12,
  childNotes: 3,
  tasks: 9,
);

/// [PlanRepository] over fields: what it is asked is recorded in [calls],
/// a save really changes [saved], and a refusal can be set.
class FixturePlanRepository implements PlanRepository {
  FixturePlanRepository({
    PlanSettings? settings,
    this.notePlanValue,
    this.choices = const <PlanNoteChoice>[],
  }) : current = settings ?? workPlanSettings();

  PlanSettings current;

  /// What [notePlan] answers.
  NotePlan? notePlanValue;

  /// What [noteChoices] answers.
  List<PlanNoteChoice> choices;

  /// What the last save was handed.
  PlanDraft? saved;

  /// Set to refuse the next save with these words.
  String? refusal;

  /// What was asked, in order.
  final List<String> calls = <String>[];

  @override
  Future<Either<ApplicationError, PlanSettings>> settings(String bookId) async {
    calls.add('settings $bookId');
    return Right<ApplicationError, PlanSettings>(current);
  }

  @override
  Future<Either<ApplicationError, PlanDraft>> usualNames(String bookId) async {
    calls.add('usualNames $bookId');
    return Right<ApplicationError, PlanDraft>(
      PlanDraft(
        picks: <PlanRolePick>[
          for (final row in current.rows)
            PlanRolePick(role: row.role, pick: const PlanPick.new_()),
        ],
        doneValues: const <String>[],
      ),
    );
  }

  @override
  Future<Either<ApplicationError, Unit>> save(
    String bookId,
    PlanDraft draft,
  ) async {
    calls.add('save $bookId');
    final words = refusal;
    if (words != null) {
      return Left<ApplicationError, Unit>(
        ApplicationError.invalid(message: words),
      );
    }
    saved = draft;
    return const Right<ApplicationError, Unit>(unit);
  }

  @override
  Future<Either<ApplicationError, NotePlan?>> notePlan(String noteId) async {
    calls.add('notePlan $noteId');
    return Right<ApplicationError, NotePlan?>(notePlanValue);
  }

  @override
  Future<Either<ApplicationError, List<PlanNoteChoice>>> noteChoices(
    String noteId,
    String query,
  ) async {
    calls.add('noteChoices $noteId $query');
    return Right<ApplicationError, List<PlanNoteChoice>>(
      <PlanNoteChoice>[
        for (final choice in choices)
          if (choice.title.toLowerCase().contains(query.toLowerCase())) choice,
      ],
    );
  }

  @override
  Future<Either<ApplicationError, Unit>> addBlocker(
    String noteId,
    String blockerId,
    int nowMs,
  ) async {
    calls.add('addBlocker $noteId $blockerId');
    return const Right<ApplicationError, Unit>(unit);
  }

  @override
  Future<Either<ApplicationError, Unit>> removeBlocker(
    String noteId,
    String title,
    int nowMs,
  ) async {
    calls.add('removeBlocker $noteId $title');
    return const Right<ApplicationError, Unit>(unit);
  }
}
