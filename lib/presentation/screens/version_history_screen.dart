import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/localization/app_localizations.dart';
import '../../data/models/note.dart';
import '../../data/models/note_version.dart';
import '../controllers/notes_controller.dart';

/// Displays local revision snapshots for a note with one-tap restore.
class VersionHistoryScreen extends StatelessWidget {
  const VersionHistoryScreen({
    super.key,
    required this.note,
    required this.notesController,
    required this.onRestore,
  });

  final Note note;
  final NotesController notesController;
  final ValueChanged<NoteVersion> onRestore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final versions = notesController.getVersions(note.id);
    final fmt = DateFormat('yyyy-MM-dd HH:mm');

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tr('history'))),
      body: versions.isEmpty
          ? Center(
              child: Text(
                l10n.tr('no_history'),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: versions.length,
              itemBuilder: (context, index) {
                final v = versions[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                fmt.format(v.savedAt),
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                onRestore(v);
                                Navigator.of(context).pop();
                              },
                              child: Text(l10n.tr('restore_version')),
                            ),
                          ],
                        ),
                        if (v.title.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 4),
                          Text(
                            v.title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                        if (v.content.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 4),
                          Text(
                            v.content,
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
