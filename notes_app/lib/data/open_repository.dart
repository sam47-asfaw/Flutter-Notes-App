import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_config.dart';
import 'firestore_note_repository.dart';
import 'local_note_repository.dart';
import 'note_repository.dart';
import 'sample_notes.dart';

/// Set with `--dart-define=DEMO=true` to start with sample notes.
const isDemo = bool.fromEnvironment('DEMO');

/// Uses Firestore when the build has Firebase settings, and otherwise keeps
/// notes on the device.
Future<NoteRepository> openRepository() async {
  const options = firebaseOptions;
  if (options == null || isDemo) {
    return LocalNoteRepository(initialNotes: isDemo ? sampleNotes() : const []);
  }

  if (Firebase.apps.isEmpty) await Firebase.initializeApp(options: options);
  final auth = FirebaseAuth.instance;
  final user =
      await auth.authStateChanges().first ??
      (await auth.signInAnonymously()).user!;
  return FirestoreNoteRepository(
    firestore: FirebaseFirestore.instance,
    ownerId: user.uid,
  );
}
