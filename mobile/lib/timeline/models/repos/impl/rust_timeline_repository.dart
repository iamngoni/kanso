// Kanso — rust_timeline_repository.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/bridge/api/library.dart';
import '../../../../core/bridge/api/timeline_types.dart';
import '../../../../core/bridge/api/types.dart';
import '../../../../core/models/data/application_error.dart';
import '../../../../core/utils/kanso_error_mapping.dart';
import '../abs/timeline_repository.dart';

/// [TimelineRepository] over the Rust core's library.
@LazySingleton(as: TimelineRepository)
class RustTimelineRepository implements TimelineRepository {
  RustTimelineRepository(this._library);

  final KansoLibrary _library;

  @override
  Future<Either<ApplicationError, TimelineChart>> timeline(
    TimelineRequest request,
  ) => attempt(() => _library.timeline(request: request));

  @override
  Future<Either<ApplicationError, CardMoved>> move(
    String noteId,
    TimelineEdit edit,
  ) => attempt(() => _library.movePlanDates(noteId: noteId, edit: edit));

  @override
  Future<Either<ApplicationError, CardMoved>> markDone(String noteId) =>
      attempt(() => _library.markPlanDone(noteId: noteId));
}
