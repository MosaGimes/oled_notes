/// Local snapshot of a note saved automatically before significant edits.
class NoteVersion {
  const NoteVersion({
    required this.id,
    required this.noteId,
    required this.title,
    required this.content,
    required this.savedAt,
  });

  final String id;
  final String noteId;
  final String title;
  final String content;
  final DateTime savedAt;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'noteId': noteId,
        'title': title,
        'content': content,
        'savedAt': savedAt.toIso8601String(),
      };

  factory NoteVersion.fromMap(Map<String, dynamic> map) => NoteVersion(
        id: map['id'] as String? ?? '',
        noteId: map['noteId'] as String? ?? '',
        title: map['title'] as String? ?? '',
        content: map['content'] as String? ?? '',
        savedAt: DateTime.tryParse(map['savedAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
