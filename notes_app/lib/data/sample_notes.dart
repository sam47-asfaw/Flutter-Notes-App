import '../models/note.dart';

/// The notes the demo opens with.
List<Note> sampleNotes() {
  final now = DateTime.now();
  Note note(
    String id,
    Duration age,
    int colorId,
    String title,
    String content,
  ) {
    final time = now.subtract(age);
    return Note(
      id: 'sample-$id',
      title: title,
      content: content,
      colorId: colorId,
      createdAt: time,
      updatedAt: time,
    );
  }

  return [
    note(
      'groceries',
      const Duration(minutes: 12),
      3,
      'Groceries',
      'Red lentils\nOnions, garlic, ginger\nBerbere\nLemons\nCoffee beans\n'
          'Something sweet for Sunday',
    ),
    note(
      'standup',
      const Duration(hours: 3),
      5,
      'Standup notes',
      'Search is in review. Next up is the empty state, then the release '
          'build. Ask about the new icon before Thursday.',
    ),
    note(
      'books',
      const Duration(days: 1, hours: 2),
      2,
      'Books to read',
      'The Shadow King by Maaza Mengiste\nPiranesi by Susanna Clarke\n'
          'A Philosophy of Software Design by John Ousterhout',
    ),
    note(
      'plants',
      const Duration(days: 3),
      0,
      'Watering',
      'Fern twice a week. Snake plant once a month, less in winter.',
    ),
    note(
      'trip',
      const Duration(days: 6),
      4,
      'Weekend trip',
      'Book the early train\nPack the good walking shoes\nCheck the museum '
          'opening hours\nFind somewhere for breakfast near the station',
    ),
    note(
      'idea',
      const Duration(days: 9),
      1,
      'App idea',
      'A timer that starts when you put the kettle on.',
    ),
  ];
}
