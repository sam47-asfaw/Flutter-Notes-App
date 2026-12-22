import 'dart:math';

/// A single note.
///
/// The map keys match the documents the first version of the app wrote to
/// Firestore, so those documents can still be read.
class Note {
  const Note({
    required this.id,
    required this.title,
    required this.content,
    required this.colorId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Note.create({
    required String title,
    required String content,
    required int colorId,
    DateTime? now,
  }) {
    final time = now ?? DateTime.now();
    return Note(
      id: _newId(time),
      title: title,
      content: content,
      colorId: colorId,
      createdAt: time,
      updatedAt: time,
    );
  }

  factory Note.fromMap(String id, Map<String, dynamic> map) {
    final created =
        _readDate(map['created_at']) ?? DateTime.fromMillisecondsSinceEpoch(0);
    return Note(
      id: id,
      title: map['note_title'] as String? ?? '',
      content: map['note_content'] as String? ?? '',
      colorId: (map['color_id'] as num?)?.toInt() ?? 0,
      createdAt: created,
      updatedAt: _readDate(map['updated_at']) ?? created,
    );
  }

  final String id;
  final String title;
  final String content;
  final int colorId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, dynamic> toMap() => {
    'note_title': title,
    'note_content': content,
    'color_id': colorId,
    'created_at': createdAt.toUtc().toIso8601String(),
    'updated_at': updatedAt.toUtc().toIso8601String(),
  };

  Note copyWith({
    String? title,
    String? content,
    int? colorId,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      colorId: colorId ?? this.colorId,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Whether every word in [query] appears somewhere in the note.
  bool matches(String query) {
    final text = '$title\n$content'.toLowerCase();
    return query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .every((word) => text.contains(word));
  }

  static DateTime? _readDate(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toLocal() : null;

  static String _newId(DateTime time) {
    final suffix = Random().nextInt(0x7fffffff).toRadixString(36);
    return '${time.microsecondsSinceEpoch.toRadixString(36)}-$suffix';
  }
}

/// Most recently edited first.
List<Note> sortedByRecent(Iterable<Note> notes) =>
    notes.toList()..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
