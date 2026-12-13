// Kanso — timeline_repository.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:dartz/dartz.dart';

import '../../../../core/bridge/api/timeline_types.dart';
import '../../../../core/bridge/api/types.dart';
import '../../../../core/models/data/application_error.dart';

/// A notebook's Timeline: its notes as bars over days, laid out by the core,
/// and the writes that move them.
abstract interface class TimelineRepository {
  /// The Timeline [request] asks for: rows, header, arrows and the
  /// Unscheduled tray, in day numbers and pixels. Locked and dropped notes
  /// are left out.
  Future<Either<ApplicationError, TimelineChart>> timeline(
    TimelineRequest request,
  );

  /// Changes the dates of note [noteId] as [edit] says, keeping the time and
  /// zone of each date. The result carries the ticket for Undo.
  Future<Either<ApplicationError, CardMoved>> move(
    String noteId,
    TimelineEdit edit,
  );

  /// Marks note [noteId] done: the notebook's done value, or the status
  /// Completed when it has no done rule. The result carries the ticket for
  /// Undo.
  Future<Either<ApplicationError, CardMoved>> markDone(String noteId);
}
