import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/models/note.dart';
import 'package:notes_app/widgets/note_date.dart';

void main() {
  test('a note survives being stored and read back', () {
    final note = Note.create(title: 'Tea', content: 'Green', colorId: 3);
    final copy = Note.fromMap(note.id, note.toMap());
    expect(copy.toMap(), note.toMap());
    expect(copy.createdAt, note.createdAt);
  });

  test('reads documents written by the first version of the app', () {
    final note = Note.fromMap('abc', {
      'note_title': 'Old',
      'created_at': '2022-10-15 18:22:31.123456',
      'note_content': 'Text',
      'color_id': 2,
    });
    expect(note.title, 'Old');
    expect(note.createdAt, DateTime(2022, 10, 15, 18, 22, 31, 123, 456));
    expect(note.updatedAt, note.createdAt);
  });

  test('search needs every word, in any order and case', () {
    final note = Note.create(
      title: 'Weekend trip',
      content: 'Book the train',
      colorId: 0,
    );
    expect(note.matches('TRAIN week'), isTrue);
    expect(note.matches('train plane'), isFalse);
    expect(note.matches(''), isTrue);
  });

  test('dates are short and relative when recent', () {
    final now = DateTime(2026, 3, 1, 9);
    String format(DateTime date) => formatNoteDate(date, now: now);
    expect(format(DateTime(2026, 3, 1, 8, 5)), 'Today, 08:05');
    expect(format(DateTime(2026, 2, 28, 23, 59)), 'Yesterday, 23:59');
    expect(format(DateTime(2026, 1, 9)), '9 Jan');
    expect(format(DateTime(2025, 12, 31)), '31 Dec 2025');
  });
}
