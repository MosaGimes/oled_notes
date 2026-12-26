import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/app_settings.dart';
import '../../data/models/folder.dart';
import '../../data/models/note.dart';
import '../../data/models/note_version.dart';
import '../../data/repositories/notes_repository.dart';

/// Modular state controller for notes, folders, search, filtering, trash, and history.
class NotesController extends ChangeNotifier {
  NotesController({required NotesRepository repository})
      : _repository = repository;

  final NotesRepository _repository;
  final Uuid _uuid = const Uuid();

  List<Note> _notes = <Note>[];
  List<NoteFolder> _folders = <NoteFolder>[];

  String _searchQuery = '';
  String? _selectedFolderId;
  String? _selectedTag;
  NoteSortOrder _sortOrder = NoteSortOrder.updatedDesc;

  List<Note> get allNotes => List<Note>.unmodifiable(_notes);
  List<NoteFolder> get folders => List<NoteFolder>.unmodifiable(_folders);
  String get searchQuery => _searchQuery;
  String? get selectedFolderId => _selectedFolderId;
  String? get selectedTag => _selectedTag;

  List<Note> get trashedNotes =>
      _notes.where((n) => n.isTrashed).toList()
        ..sort((a, b) => (b.trashedAt ?? b.updatedAt)
            .compareTo(a.trashedAt ?? a.updatedAt));

  List<String> get allTags {
    final set = <String>{};
    for (final note in _notes.where((n) => !n.isTrashed)) {
      set.addAll(note.tags);
    }
    final list = set.toList()..sort();
    return list;
  }

  List<Note> get visibleNotes {
    final q = _searchQuery.trim().toLowerCase();
    final filtered = _notes.where((note) {
      if (note.isTrashed) return false;
      if (_selectedFolderId != null && note.folderId != _selectedFolderId) {
        return false;
      }
      if (_selectedTag != null && !note.tags.contains(_selectedTag)) {
        return false;
      }
      if (q.isNotEmpty) {
        final inTitle = note.title.toLowerCase().contains(q);
        final inContent = note.content.toLowerCase().contains(q);
        final inTags = note.tags.any((t) => t.toLowerCase().contains(q));
        final inTodos =
            note.checklist.any((c) => c.text.toLowerCase().contains(q));
        return inTitle || inContent || inTags || inTodos;
      }
      return true;
    }).toList();

    filtered.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      switch (_sortOrder) {
        case NoteSortOrder.createdDesc:
          return b.createdAt.compareTo(a.createdAt);
        case NoteSortOrder.titleAsc:
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        case NoteSortOrder.updatedDesc:
          return b.updatedAt.compareTo(a.updatedAt);
      }
    });
    return filtered;
  }

  void load({required NoteSortOrder sortOrder}) {
    _sortOrder = sortOrder;
    _notes = _repository.getAllNotes();
    _folders = _repository.getAllFolders();
    notifyListeners();
  }

  void setSortOrder(NoteSortOrder order) {
    if (_sortOrder == order) return;
    _sortOrder = order;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void selectFolder(String? folderId) {
    _selectedFolderId = folderId;
    notifyListeners();
  }

  void selectTag(String? tag) {
    _selectedTag = _selectedTag == tag ? null : tag;
    notifyListeners();
  }

  Future<Note> createNote({
    String title = '',
    String content = '',
    List<String> attachmentPaths = const <String>[],
  }) async {
    final now = DateTime.now();
    final note = Note(
      id: _uuid.v4(),
      title: title,
      content: content,
      attachmentPaths: attachmentPaths,
      folderId: _selectedFolderId,
      createdAt: now,
      updatedAt: now,
    );
    _notes.insert(0, note);
    await _repository.saveNote(note);
    notifyListeners();
    return note;
  }

  Future<void> saveNote(Note updated, {bool saveVersion = false}) async {
    final stamped = updated.copyWith(updatedAt: DateTime.now());
    final index = _notes.indexWhere((n) => n.id == stamped.id);
    if (index >= 0) {
      if (saveVersion) {
        final prev = _notes[index];
        await _repository.saveVersionSnapshot(
          NoteVersion(
            id: _uuid.v4(),
            noteId: prev.id,
            title: prev.title,
            content: prev.content,
            savedAt: DateTime.now(),
          ),
        );
      }
      _notes[index] = stamped;
    } else {
      _notes.insert(0, stamped);
    }
    await _repository.saveNote(stamped);
    notifyListeners();
  }

  Future<void> togglePin(Note note) async {
    await saveNote(note.copyWith(isPinned: !note.isPinned));
  }

  Future<void> moveToTrash(Note note) async {
    await saveNote(
      note.copyWith(isTrashed: true, isPinned: false, trashedAt: DateTime.now()),
    );
  }

  Future<void> restoreFromTrash(Note note) async {
    await saveNote(note.copyWith(isTrashed: false, trashedAt: null));
  }

  Future<void> deletePermanently(String id) async {
    _notes.removeWhere((n) => n.id == id);
    await _repository.deleteNotePermanently(id);
    notifyListeners();
  }

  Future<void> emptyTrash() async {
    final toDelete = trashedNotes.map((n) => n.id).toList();
    for (final id in toDelete) {
      await _repository.deleteNotePermanently(id);
    }
    _notes.removeWhere((n) => n.isTrashed);
    notifyListeners();
  }

  Future<void> attachImageToNote(String noteId, String imagePath) async {
    final index = _notes.indexWhere((n) => n.id == noteId);
    if (index < 0) return;
    final note = _notes[index];
    final nextPaths = List<String>.from(note.attachmentPaths)..add(imagePath);
    await saveNote(note.copyWith(attachmentPaths: nextPaths));
  }

  List<NoteVersion> getVersions(String noteId) =>
      _repository.getVersionsForNote(noteId);

  Future<void> restoreVersion(Note note, NoteVersion version) async {
    await saveNote(
      note.copyWith(title: version.title, content: version.content),
      saveVersion: true,
    );
  }

  Future<NoteFolder> createFolder(String name) async {
    final folder = NoteFolder(
      id: _uuid.v4(),
      name: name.trim(),
      createdAt: DateTime.now(),
    );
    _folders.add(folder);
    await _repository.saveFolder(folder);
    notifyListeners();
    return folder;
  }

  Future<void> deleteFolder(String folderId) async {
    _folders.removeWhere((f) => f.id == folderId);
    for (var i = 0; i < _notes.length; i++) {
      if (_notes[i].folderId == folderId) {
        final updated = _notes[i].copyWith(folderId: null);
        _notes[i] = updated;
        await _repository.saveNote(updated);
      }
    }
    if (_selectedFolderId == folderId) _selectedFolderId = null;
    await _repository.deleteFolder(folderId);
    notifyListeners();
  }

  Future<void> replaceFromBackup({
    required List<Note> notes,
    required List<NoteFolder> folders,
  }) async {
    _notes = List<Note>.from(notes);
    _folders = List<NoteFolder>.from(folders);
    await _repository.replaceAllData(notes: notes, folders: folders);
    notifyListeners();
  }
}
