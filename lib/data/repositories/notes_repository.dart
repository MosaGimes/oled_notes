import 'dart:convert';

import '../models/folder.dart';
import '../models/note.dart';
import '../models/note_version.dart';
import 'local_storage_service.dart';

/// Repository encapsulating all offline CRUD, folder, trash, and version history ops.
class NotesRepository {
  NotesRepository(this._storage);

  final LocalStorageService _storage;

  static const int maxVersionsPerNote = 20;

  List<Note> getAllNotes() {
    final result = <Note>[];
    for (final raw in _storage.notesBox.values) {
      try {
        if (raw is String) {
          final decoded = jsonDecode(raw) as Map<String, dynamic>;
          result.add(Note.fromMap(decoded));
        } else if (raw is Map) {
          result.add(Note.fromMap(Map<String, dynamic>.from(raw)));
        }
      } catch (_) {
        // Skip malformed legacy entries rather than crashing startup.
      }
    }
    return result;
  }

  Future<void> saveNote(Note note) async {
    await _storage.notesBox.put(note.id, jsonEncode(note.toMap()));
  }

  Future<void> deleteNotePermanently(String id) async {
    await _storage.notesBox.delete(id);
    await _storage.historyBox.delete(id);
  }

  List<NoteFolder> getAllFolders() {
    final result = <NoteFolder>[];
    for (final raw in _storage.foldersBox.values) {
      try {
        if (raw is String) {
          result.add(NoteFolder.fromMap(jsonDecode(raw) as Map<String, dynamic>));
        } else if (raw is Map) {
          result.add(NoteFolder.fromMap(Map<String, dynamic>.from(raw)));
        }
      } catch (_) {
        // Ignore corrupted entry.
      }
    }
    result.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return result;
  }

  Future<void> saveFolder(NoteFolder folder) async {
    await _storage.foldersBox.put(folder.id, jsonEncode(folder.toMap()));
  }

  Future<void> deleteFolder(String folderId) async {
    await _storage.foldersBox.delete(folderId);
  }

  List<NoteVersion> getVersionsForNote(String noteId) {
    final raw = _storage.historyBox.get(noteId);
    if (raw == null) return const <NoteVersion>[];
    try {
      final list = jsonDecode(raw.toString()) as List<dynamic>;
      return list
          .map((e) => NoteVersion.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList()
        ..sort((a, b) => b.savedAt.compareTo(a.savedAt));
    } catch (_) {
      return const <NoteVersion>[];
    }
  }

  Future<void> saveVersionSnapshot(NoteVersion version) async {
    final existing = List<NoteVersion>.from(getVersionsForNote(version.noteId));
    if (existing.isNotEmpty &&
        existing.first.title == version.title &&
        existing.first.content == version.content) {
      return;
    }
    existing.insert(0, version);
    final trimmed = existing.take(maxVersionsPerNote).toList();
    await _storage.historyBox.put(
      version.noteId,
      jsonEncode(trimmed.map((e) => e.toMap()).toList()),
    );
  }

  Future<void> replaceAllData({
    required List<Note> notes,
    required List<NoteFolder> folders,
  }) async {
    await _storage.notesBox.clear();
    await _storage.foldersBox.clear();
    for (final note in notes) {
      await saveNote(note);
    }
    for (final folder in folders) {
      await saveFolder(folder);
    }
  }
}
