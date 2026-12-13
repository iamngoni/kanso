// Kanso — plan_repository.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:dartz/dartz.dart';

import '../../../../core/bridge/api/plan_types.dart';
import '../../../../core/models/data/application_error.dart';

/// A notebook's plan: which of its properties mean start, end, priority,
/// blocked by, parent, milestone and done, and what a note's plan says.
abstract interface class PlanRepository {
  /// Plan settings for notebook [bookId], as they are now.
  Future<Either<ApplicationError, PlanSettings>> settings(String bookId);

  /// The rows "Use the usual names" sets for notebook [bookId].
  Future<Either<ApplicationError, PlanDraft>> usualNames(String bookId);

  /// Saves [draft] as notebook [bookId]'s plan fields, with the properties
  /// its "New property…" rows make, in one write. A refused draft is an
  /// invalid error whose message is the core's words for why.
  Future<Either<ApplicationError, Unit>> save(String bookId, PlanDraft draft);

  /// Note [noteId]'s blocked-by, blocking and progress; null when its
  /// notebook has no plan fields.
  Future<Either<ApplicationError, NotePlan?>> notePlan(String noteId);

  /// The notes the picker offers for [noteId]'s blocked-by, whose title has
  /// [query] in it.
  Future<Either<ApplicationError, List<PlanNoteChoice>>> noteChoices(
    String noteId,
    String query,
  );

  /// Makes note [noteId] wait for note [blockerId].
  Future<Either<ApplicationError, Unit>> addBlocker(
    String noteId,
    String blockerId,
    int nowMs,
  );

  /// Takes the link to the note called [title] out of [noteId]'s
  /// blocked-by.
  Future<Either<ApplicationError, Unit>> removeBlocker(
    String noteId,
    String title,
    int nowMs,
  );
}
