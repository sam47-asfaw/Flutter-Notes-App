import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/data/local_note_repository.dart';
import 'package:notes_app/models/note.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

Note _note(String title, {int minute = 0}) => Note.create(
  title: title,
  content: '',
  colorId: 0,
  now: DateTime(2026, 1, 1, 12, minute),
);

Future<List<String>> _titles(LocalNoteRepository repository) async => [
  for (final note in await repository.watchNotes().first) note.title,
];

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('notes are still there after a restart, newest first', () async {
    final repository = LocalNoteRepository();
    await Future.wait([
      repository.save(_note('Older')),
      repository.save(_note('Newer', minute: 5)),
    ]);
    expect(await _titles(LocalNoteRepository()), ['Newer', 'Older']);
  });

  test('listeners see saves, edits and deletes', () async {
    final repository = LocalNoteRepository();
    final seen = <List<String>>[];
    final subscription = repository.watchNotes().listen(
      (notes) => seen.add([for (final note in notes) note.title]),
    );
    await pumpEventQueue();
    final note = _note('First');
    await repository.save(note);
    await repository.save(note.copyWith(title: 'Edited'));
    await repository.delete(note.id);
    await pumpEventQueue();
    await subscription.cancel();
    expect(seen, [
      <String>[],
      ['First'],
      ['Edited'],
      <String>[],
    ]);
  });

  test('sample notes do not return once they are deleted', () async {
    final sample = _note('Sample');
    final repository = LocalNoteRepository(initialNotes: [sample]);
    expect(await _titles(repository), ['Sample']);
    await repository.delete(sample.id);
    expect(await _titles(LocalNoteRepository(initialNotes: [sample])), isEmpty);
  });

  test('unreadable notes are reported and never overwritten', () async {
    final preferences = SharedPreferencesAsync();
    await preferences.setString(LocalNoteRepository.storageKey, 'broken');
    final repository = LocalNoteRepository();
    await expectLater(repository.watchNotes().first, throwsFormatException);
    await expectLater(repository.save(_note('New')), throwsFormatException);
    expect(
      await preferences.getString(LocalNoteRepository.storageKey),
      'broken',
    );
  });
}
