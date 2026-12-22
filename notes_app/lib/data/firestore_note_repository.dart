import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/note.dart';
import 'note_repository.dart';

/// Keeps notes in the `notes` collection, each marked with its owner's id.
///
/// `firestore.rules` only lets people reach notes that carry their own id.
class FirestoreNoteRepository implements NoteRepository {
  FirestoreNoteRepository({
    required FirebaseFirestore firestore,
    required this.ownerId,
  }) : _notes = firestore.collection('notes');

  final String ownerId;
  final CollectionReference<Map<String, dynamic>> _notes;

  // Sorting here rather than in the query avoids needing a composite index.
  @override
  Stream<List<Note>> watchNotes() => _notes
      .where('owner_id', isEqualTo: ownerId)
      .snapshots()
      .map(
        (snapshot) => sortedByRecent(
          snapshot.docs.map((doc) => Note.fromMap(doc.id, doc.data())),
        ),
      );

  @override
  Future<void> save(Note note) => _unlessOffline(
    _notes.doc(note.id).set({...note.toMap(), 'owner_id': ownerId}),
  );

  @override
  Future<void> delete(String id) => _unlessOffline(_notes.doc(id).delete());

  /// Firestore applies writes locally at once, but their futures only finish
  /// when the server answers. Offline, stop waiting: the write stays queued.
  Future<void> _unlessOffline(Future<void> write) =>
      write.timeout(const Duration(seconds: 3), onTimeout: () {});
}
