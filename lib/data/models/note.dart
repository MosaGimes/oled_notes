/// A single interactive checklist / todo item inside a note.
class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.text,
    this.isDone = false,
  });

  final String id;
  final String text;
  final bool isDone;

  ChecklistItem copyWith({
    String? id,
    String? text,
    bool? isDone,
  }) {
    return ChecklistItem(
      id: id ?? this.id,
      text: text ?? this.text,
      isDone: isDone ?? this.isDone,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'text': text,
        'isDone': isDone,
      };

  factory ChecklistItem.fromMap(Map<String, dynamic> map) => ChecklistItem(
        id: map['id'] as String? ?? '',
        text: map['text'] as String? ?? '',
        isDone: map['isDone'] as bool? ?? false,
      );
}

/// Core immutable Note model serialized into Hive as a lightweight map/JSON.
class Note {
  const Note({
    required this.id,
    this.title = '',
    this.content = '',
    this.checklist = const <ChecklistItem>[],
    this.tags = const <String>[],
    this.attachmentPaths = const <String>[],
    this.colorValue = 0xFF141414,
    this.isPinned = false,
    this.isTrashed = false,
    this.folderId,
    required this.createdAt,
    required this.updatedAt,
    this.trashedAt,
  });

  final String id;
  final String title;
  final String content;
  final List<ChecklistItem> checklist;
  final List<String> tags;
  final List<String> attachmentPaths;
  final int colorValue;
  final bool isPinned;
  final bool isTrashed;
  final String? folderId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? trashedAt;

  bool get isEmptyContent =>
      title.trim().isEmpty &&
      content.trim().isEmpty &&
      checklist.isEmpty &&
      attachmentPaths.isEmpty;

  Note copyWith({
    String? id,
    String? title,
    String? content,
    List<ChecklistItem>? checklist,
    List<String>? tags,
    List<String>? attachmentPaths,
    int? colorValue,
    bool? isPinned,
    bool? isTrashed,
    Object? folderId = _sentinel,
    DateTime? createdAt,
    DateTime? updatedAt,
    Object? trashedAt = _sentinel,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      checklist: checklist ?? this.checklist,
      tags: tags ?? this.tags,
      attachmentPaths: attachmentPaths ?? this.attachmentPaths,
      colorValue: colorValue ?? this.colorValue,
      isPinned: isPinned ?? this.isPinned,
      isTrashed: isTrashed ?? this.isTrashed,
      folderId: folderId == _sentinel ? this.folderId : folderId as String?,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      trashedAt: trashedAt == _sentinel ? this.trashedAt : trashedAt as DateTime?,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'title': title,
        'content': content,
        'checklist': checklist.map((e) => e.toMap()).toList(),
        'tags': tags,
        'attachmentPaths': attachmentPaths,
        'colorValue': colorValue,
        'isPinned': isPinned,
        'isTrashed': isTrashed,
        'folderId': folderId,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'trashedAt': trashedAt?.toIso8601String(),
      };

  factory Note.fromMap(Map<String, dynamic> map) {
    final rawChecklist = map['checklist'] as List<dynamic>? ?? const <dynamic>[];
    return Note(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      content: map['content'] as String? ?? '',
      checklist: rawChecklist
          .map((e) => ChecklistItem.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      tags: (map['tags'] as List<dynamic>? ?? const <dynamic>[])
          .map((e) => e.toString())
          .toList(),
      attachmentPaths:
          (map['attachmentPaths'] as List<dynamic>? ?? const <dynamic>[])
              .map((e) => e.toString())
              .toList(),
      colorValue: map['colorValue'] as int? ?? 0xFF141414,
      isPinned: map['isPinned'] as bool? ?? false,
      isTrashed: map['isTrashed'] as bool? ?? false,
      folderId: map['folderId'] as String?,
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(map['updatedAt'] as String? ?? '') ??
          DateTime.now(),
      trashedAt: map['trashedAt'] != null
          ? DateTime.tryParse(map['trashedAt'] as String)
          : null,
    );
  }
}

const Object _sentinel = Object();
