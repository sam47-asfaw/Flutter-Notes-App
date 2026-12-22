import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/data/local_note_repository.dart';
import 'package:notes_app/data/note_repository.dart';
import 'package:notes_app/main.dart';
import 'package:notes_app/models/note.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _FullDisk extends LocalNoteRepository {
  @override
  Future<void> save(Note note) => Future.error('disk full');
}

final _tea = Note.create(
  title: 'Tea',
  content: 'Buy more ${'green tea ' * 80}',
  colorId: 3,
);
final _trip = Note.create(title: 'Trip', content: 'Book train', colorId: 4);

Future<void> _open(WidgetTester tester, NoteRepository repository) async {
  await tester.pumpWidget(MementoApp(open: () async => repository));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('writes a first note', (tester) async {
    await _open(tester, LocalNoteRepository());
    expect(find.text('No notes yet'), findsOneWidget);

    await _tap(tester, find.text('Write a note'));
    await tester.enterText(find.byType(TextField).first, 'Hello');
    await tester.enterText(find.byType(TextField).last, 'World');
    await tester.pump();
    await _tap(tester, find.text('Save'));

    expect(find.text('Hello'), findsOneWidget);
    expect(find.text('World'), findsOneWidget);
  });

  testWidgets('edits a note', (tester) async {
    await _open(tester, LocalNoteRepository(initialNotes: [_tea, _trip]));
    await _tap(tester, find.text('Trip'));
    await _tap(tester, find.byTooltip('Edit note'));
    await tester.enterText(find.byType(TextField).first, 'Holiday');
    await tester.pump();
    await _tap(tester, find.byTooltip('Pink'));
    await _tap(tester, find.text('Save'));
    expect(find.text('Holiday'), findsOneWidget);

    await _tap(tester, find.byType(BackButton));
    expect(find.text('Holiday'), findsOneWidget);
    expect(find.text('Trip'), findsNothing);
    expect(find.text('Tea'), findsOneWidget);
  });

  testWidgets('deletes a note and brings it back', (tester) async {
    await _open(tester, LocalNoteRepository(initialNotes: [_tea, _trip]));
    await _tap(tester, find.text('Tea'));
    await _tap(tester, find.byTooltip('Delete note'));
    expect(find.text('Tea'), findsNothing);
    expect(find.text('Trip'), findsOneWidget);

    await _tap(tester, find.text('Undo'));
    expect(find.text('Tea'), findsOneWidget);
  });

  testWidgets('searches notes', (tester) async {
    await _open(tester, LocalNoteRepository(initialNotes: [_tea, _trip]));
    await tester.enterText(find.byType(TextField), 'train');
    await tester.pump();
    expect(find.text('Trip'), findsOneWidget);
    expect(find.text('Tea'), findsNothing);

    await tester.enterText(find.byType(TextField), 'plane');
    await tester.pump();
    expect(find.text('No matching notes'), findsOneWidget);
  });

  testWidgets('asks before throwing away changes', (tester) async {
    await _open(tester, LocalNoteRepository());
    await _tap(tester, find.byTooltip('New note'));
    await tester.enterText(find.byType(TextField).first, 'Draft');
    await tester.pump();

    await _tap(tester, find.byType(BackButton));
    await _tap(tester, find.text('Keep writing'));
    expect(find.text('Draft'), findsOneWidget);

    await _tap(tester, find.byType(BackButton));
    await _tap(tester, find.text('Discard'));
    expect(find.text('No notes yet'), findsOneWidget);
  });

  testWidgets('keeps the text when saving fails', (tester) async {
    await _open(tester, _FullDisk());
    await _tap(tester, find.byTooltip('New note'));
    await tester.enterText(find.byType(TextField).first, 'Draft');
    await tester.pump();
    await _tap(tester, find.text('Save'));
    expect(find.text('Could not save the note. Try again.'), findsOneWidget);
    expect(find.text('Draft'), findsOneWidget);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await _open(tester, LocalNoteRepository(initialNotes: [_tea]));
    await _tap(tester, find.text('Tea'));
    await _tap(tester, find.byTooltip('Edit note'));
    expect(tester.takeException(), isNull);
  });
}
