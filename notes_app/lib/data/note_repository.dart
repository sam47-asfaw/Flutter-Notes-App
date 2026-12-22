import '../models/note.dart';

/// Where notes are kept. The screens only know about this interface.
abstract interface class NoteRepository {
  /// Emits the current notes, newest edit first, and again on every change.
  Stream<List<Note>> watchNotes();

  /// Adds [note], or replaces the stored note that has the same id.
  Future<void> save(Note note);

  Future<void> delete(String id);
}
