// Kanso — blocker_picker_sheet.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/configs/kanso_spacing.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../core/views/widgets/kanso_bottom_sheet_route.dart';
import '../../../core/views/widgets/kanso_pressable.dart';
import '../../../core/views/widgets/kanso_search_input.dart';
import '../../../core/views/widgets/sheet_header.dart';
import '../../../injection.dart';
import '../../state/blocker_picker/blocker_picker_bloc.dart';

/// The note picker of Blocked by: a search over titles and the notes that
/// match, each with its notebook. It pops with the note picked, or nothing.
class BlockerPickerSheet extends StatelessWidget {
  const BlockerPickerSheet({super.key});

  /// Shows the picker over the whole app for the note [noteId] and
  /// completes with the note's ID that was picked.
  static Future<String?> show(BuildContext context, String noteId) {
    return showKansoBottomSheet<String>(
      context,
      restingFraction: 0.7,
      builder: (_) => BlocProvider<BlockerPickerBloc>(
        create: (_) =>
            getIt<BlockerPickerBloc>()..add(BlockerPickerEvent.started(noteId)),
        child: const BlockerPickerSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<BlockerPickerBloc>();
    return Column(
      children: <Widget>[
        SheetHeader(
          title: l10n.notePlanPickerTitle,
          actionLabel: l10n.planSettingsCancel,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            KansoSpacing.md,
            KansoSpacing.xs,
            KansoSpacing.md,
            KansoSpacing.xs,
          ),
          child: KansoSearchInput(
            hint: l10n.notePlanPickerHint,
            autofocus: true,
            onChanged: (query) =>
                bloc.add(BlockerPickerEvent.queryChanged(query)),
          ),
        ),
        Expanded(
          child: BlocBuilder<BlockerPickerBloc, BlockerPickerState>(
            builder: (context, state) {
              if (state.loaded && state.choices.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(KansoSpacing.lg),
                  child: Text(
                    l10n.notePlanPickerEmpty,
                    textAlign: TextAlign.center,
                    style: context.typography.secondary,
                  ),
                );
              }
              return ListView.builder(
                itemCount: state.choices.length,
                itemBuilder: (context, index) {
                  final choice = state.choices[index];
                  return KansoPressable(
                    onTap: () => Navigator.of(context).pop(choice.id),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: KansoSpacing.md,
                        vertical: KansoSpacing.xs,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            choice.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.typography.listTitle,
                          ),
                          if (choice.notebook.isNotEmpty)
                            Text(
                              choice.notebook,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.typography.meta,
                            ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
