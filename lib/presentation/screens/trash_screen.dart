import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';
import '../controllers/notes_controller.dart';

/// Trash bin screen allowing one-click restore or permanent deletion.
class TrashScreen extends StatelessWidget {
  const TrashScreen({super.key, required this.notesController});

  final NotesController notesController;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tr('trash')),
        actions: <Widget>[
          ListenableBuilder(
            listenable: notesController,
            builder: (context, _) {
              if (notesController.trashedNotes.isEmpty) {
                return const SizedBox.shrink();
              }
              return TextButton.icon(
                onPressed: notesController.emptyTrash,
                icon: const Icon(Icons.delete_forever_rounded, size: 18),
                label: Text(l10n.tr('empty_trash')),
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: notesController,
        builder: (context, _) {
          final trashed = notesController.trashedNotes;
          if (trashed.isEmpty) {
            return Center(
              child: Text(
                l10n.tr('trash_empty'),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: trashed.length,
            itemBuilder: (context, index) {
              final note = trashed[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text(
                    note.title.isEmpty ? '...' : note.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    note.content,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      IconButton(
                        tooltip: l10n.tr('restore'),
                        icon: const Icon(Icons.restore_rounded),
                        onPressed: () => notesController.restoreFromTrash(note),
                      ),
                      IconButton(
                        tooltip: l10n.tr('delete_forever'),
                        icon: const Icon(Icons.delete_forever_outlined),
                        onPressed: () =>
                            notesController.deletePermanently(note.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
