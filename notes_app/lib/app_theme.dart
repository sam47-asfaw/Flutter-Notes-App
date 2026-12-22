import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const navy = Color(0xFF000633);
  static const ink = Color(0xFF14172B);
  static const fadedInk = Color(0xB314172B);

  /// A note stores its position in this list, so only ever add to the end.
  static const noteColors = [
    NoteColor('White', Color(0xFFFFFFFF)),
    NoteColor('Blush', Color(0xFFFFEBEE)),
    NoteColor('Pink', Color(0xFFF8BBD0)),
    NoteColor('Orange', Color(0xFFFFE0B2)),
    NoteColor('Indigo', Color(0xFFC5CAE9)),
    NoteColor('Blue', Color(0xFFBBDEFB)),
    NoteColor('Slate', Color(0xFFCFD8DC)),
  ];

  static Color noteColor(int id) => noteColors[id % noteColors.length].color;

  static const title = TextStyle(
    fontFamily: 'Poppins',
    fontWeight: FontWeight.w600,
    fontSize: 24,
    height: 1.25,
    color: ink,
  );
  static const cardTitle = TextStyle(
    fontFamily: 'Poppins',
    fontWeight: FontWeight.w600,
    fontSize: 17,
    height: 1.25,
    color: ink,
  );
  static const body = TextStyle(fontSize: 17, height: 1.5, color: ink);
  static const cardBody = TextStyle(fontSize: 15, height: 1.4, color: ink);
  static const date = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.bold,
    color: fadedInk,
  );

  /// The navy theme of the home screen.
  static final home = _theme(
    ColorScheme.fromSeed(
      seedColor: navy,
      brightness: Brightness.dark,
      surface: navy,
      onSurface: Colors.white,
      primary: Colors.white,
      onPrimary: ink,
    ),
  );

  /// The light theme of dialogs and of screens that show one note.
  static final note = _theme(
    ColorScheme.fromSeed(
      seedColor: navy,
      surface: Colors.white,
      onSurface: ink,
      primary: navy,
      onPrimary: Colors.white,
    ),
  );

  static ThemeData _theme(ColorScheme colors) => ThemeData(
    colorScheme: colors,
    fontFamily: 'Nunito',
    scaffoldBackgroundColor: colors.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: colors.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: 'Poppins',
        fontWeight: FontWeight.w600,
        fontSize: 20,
        color: colors.onSurface,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colors.primary,
      foregroundColor: colors.onPrimary,
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

class NoteColor {
  const NoteColor(this.name, this.color);

  final String name;
  final Color color;
}
