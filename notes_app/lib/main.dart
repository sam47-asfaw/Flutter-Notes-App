import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'data/note_repository.dart';
import 'data/open_repository.dart';
import 'screens/home_screen.dart';
import 'widgets/message_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MementoApp(open: openRepository));
}

class MementoApp extends StatefulWidget {
  const MementoApp({super.key, required this.open});

  final Future<NoteRepository> Function() open;

  @override
  State<MementoApp> createState() => _MementoAppState();
}

class _MementoAppState extends State<MementoApp> {
  late Future<NoteRepository> _repository = widget.open();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Memento',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.home,
      home: FutureBuilder(
        future: _repository,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasError) {
            debugPrint('Could not open the notes: ${snapshot.error}');
            return Scaffold(
              body: MessageView(
                title: 'Could not connect to your notes',
                detail: 'Check your connection, then try again.',
                action: FilledButton(
                  onPressed: () {
                    final repository = widget.open();
                    setState(() => _repository = repository);
                  },
                  child: const Text('Try again'),
                ),
              ),
            );
          }
          return HomeScreen(repository: snapshot.requireData);
        },
      ),
    );
  }
}
