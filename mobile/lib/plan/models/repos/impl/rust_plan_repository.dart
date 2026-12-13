// Kanso — rust_plan_repository.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/bridge/api/library.dart';
import '../../../../core/bridge/api/plan_types.dart';
import '../../../../core/models/data/application_error.dart';
import '../../../../core/utils/kanso_error_mapping.dart';
import '../abs/plan_repository.dart';

/// [PlanRepository] over the Rust core's library.
@LazySingleton(as: PlanRepository)
class RustPlanRepository implements PlanRepository {
  RustPlanRepository(this._library);

  final KansoLibrary _library;

  @override
  Future<Either<ApplicationError, PlanSettings>> settings(String bookId) =>
      attempt(() => _library.planSettings(bookId: bookId));

  @override
  Future<Either<ApplicationError, PlanDraft>> usualNames(String bookId) =>
      attempt(() => _library.planUsualNames(bookId: bookId));

  @override
  Future<Either<ApplicationError, Unit>> save(
    String bookId,
    PlanDraft draft,
  ) => attempt(() async {
    await _library.savePlan(bookId: bookId, draft: draft);
    return unit;
  });

  @override
  Future<Either<ApplicationError, NotePlan?>> notePlan(String noteId) =>
      attempt(() => _library.notePlan(id: noteId));

  @override
  Future<Either<ApplicationError, List<PlanNoteChoice>>> noteChoices(
    String noteId,
    String query,
  ) => attempt(() => _library.planNoteChoices(id: noteId, query: query));

  @override
  Future<Either<ApplicationError, Unit>> addBlocker(
    String noteId,
    String blockerId,
    int nowMs,
  ) => attempt(() async {
    await _library.addBlocker(id: noteId, blockerId: blockerId, nowMs: nowMs);
    return unit;
  });

  @override
  Future<Either<ApplicationError, Unit>> removeBlocker(
    String noteId,
    String title,
    int nowMs,
  ) => attempt(() async {
    await _library.removeBlocker(id: noteId, title: title, nowMs: nowMs);
    return unit;
  });
}
