class Note {
  final String id;
  final String title;
  final String content;
  final int createdAtMs;
  final int updatedAtMs;
  final bool pinned;
  final int? deletedAtMs;

  const Note({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAtMs,
    required this.updatedAtMs,
    required this.pinned,
    required this.deletedAtMs,
  });

  bool get isDeleted => deletedAtMs != null;

  Note copyWith({
    String? id,
    String? title,
    String? content,
    int? createdAtMs,
    int? updatedAtMs,
    bool? pinned,
    int? deletedAtMs,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      pinned: pinned ?? this.pinned,
      deletedAtMs: deletedAtMs,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'createdAtMs': createdAtMs,
      'updatedAtMs': updatedAtMs,
      'pinned': pinned ? 1 : 0,
      'deletedAtMs': deletedAtMs,
    };
  }

  static Note fromMap(Map<String, Object?> map) {
    return Note(
      id: map['id'] as String,
      title: (map['title'] as String?) ?? '',
      content: (map['content'] as String?) ?? '',
      createdAtMs: map['createdAtMs'] as int,
      updatedAtMs: map['updatedAtMs'] as int,
      pinned: (map['pinned'] as int? ?? 0) == 1,
      deletedAtMs: map['deletedAtMs'] as int?,
    );
  }
}