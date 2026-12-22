import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/note.dart';
import 'note_repository.dart';

/// Keeps notes on this device, or in this browser on the web.
class LocalNoteRepository implements NoteRepository {
  LocalNoteRepository({this.initialNotes = const []});

  static const storageKey = 'memento.notes';

  /// Notes to show until something has been saved for the first time.
  final List<Note> initialNotes;

  final _preferences = SharedPreferencesAsync();
  final _changes = StreamController<Map<String, Note>>.broadcast();
  Future<Map<String, Note>>? _loading;
  Future<void> _lastWrite = Future.value();

  @override
  Stream<List<Note>> watchNotes() {
    late final StreamController<List<Note>> controller;
    StreamSubscription<Map<String, Note>>? changes;
    controller = StreamController(
      onListen: () async {
        void emit(Map<String, Note> notes) {
          if (controller.isClosed) return;
          controller.add(sortedByRecent(notes.values));
        }

        changes = _changes.stream.listen(emit);
        try {
          emit(await _load());
        } catch (error, stack) {
          if (!controller.isClosed) controller.addError(error, stack);
        }
      },
      onCancel: () => changes?.cancel(),
    );
    return controller.stream;
  }

  @override
  Future<void> save(Note note) => _change((notes) => notes[note.id] = note);

  @override
  Future<void> delete(String id) => _change((notes) => notes.remove(id));

  /// Runs changes one at a time and only shows a change once it is stored.
  Future<void> _change(void Function(Map<String, Note> notes) apply) {
    final write = _lastWrite.then((_) async {
      final notes = await _load();
      final next = {...notes};
      apply(next);
      await _preferences.setString(
        storageKey,
        jsonEncode([
          for (final note in next.values) {'id': note.id, ...note.toMap()},
        ]),
      );
      notes
        ..clear()
        ..addAll(next);
      _changes.add(notes);
    });
    _lastWrite = write.catchError((_) {});
    return write;
  }

  /// Reads the notes once. After a failure, the next call tries again.
  Future<Map<String, Note>> _load() =>
      _loading ??= _read().onError<Object>((error, stack) {
        _loading = null;
        Error.throwWithStackTrace(error, stack);
      });

  Future<Map<String, Note>> _read() async {
    final stored = await _preferences.getString(storageKey);
    if (stored == null) return {for (final note in initialNotes) note.id: note};
    return {
      for (final map
          in (jsonDecode(stored) as List).cast<Map<String, dynamic>>())
        map['id'] as String: Note.fromMap(map['id'] as String, map),
    };
  }
}
