import 'package:material_ui/material_ui.dart';

import '../data/note_repository.dart';
import '../models/note.dart';
import '../widgets/message_view.dart';
import '../widgets/note_card.dart';
import 'note_edit_screen.dart';
import 'note_reader_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.repository});

  final NoteRepository repository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();
  late Stream<List<Note>> _notes = widget.repository.watchNotes();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _addNote() {
    Navigator.of(context).push(
      MaterialPageRoute<Note>(
        builder: (_) => NoteEditScreen(repository: widget.repository),
      ),
    );
  }

  Future<void> _openNote(Note note) async {
    final deleted = await Navigator.of(context).push(
      MaterialPageRoute<Note>(
        builder: (_) =>
            NoteReaderScreen(repository: widget.repository, note: note),
      ),
    );
    if (deleted == null || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: const Text('Note deleted'),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              try {
                await widget.repository.save(deleted);
              } catch (error) {
                debugPrint('Could not restore the note: $error');
                messenger.showSnackBar(
                  const SnackBar(content: Text('Could not restore the note')),
                );
              }
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Memento'), centerTitle: true),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNote,
        tooltip: 'New note',
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: StreamBuilder(
              stream: _notes,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  debugPrint('Could not load the notes: ${snapshot.error}');
                  return MessageView(
                    title: 'Could not load your notes',
                    detail: 'Check your connection, then try again.',
                    action: FilledButton(
                      onPressed: () => setState(
                        () => _notes = widget.repository.watchNotes(),
                      ),
                      child: const Text('Try again'),
                    ),
                  );
                }
                final notes = snapshot.data;
                if (notes == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (notes.isEmpty) {
                  return MessageView(
                    title: 'No notes yet',
                    detail: 'Notes you write will show up here.',
                    action: FilledButton(
                      onPressed: _addNote,
                      child: const Text('Write a note'),
                    ),
                  );
                }
                return _buildNotes(notes);
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotes(List<Note> notes) {
    final query = _search.text.trim();
    final shown = notes.where((note) => note.matches(query)).toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search notes',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () => setState(_search.clear),
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close),
                    ),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.1),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Expanded(
          child: shown.isEmpty
              ? MessageView(
                  title: 'No matching notes',
                  detail: 'Nothing contains “$query”.',
                )
              : GridView.builder(
                  // The space at the end keeps the add button off the last note.
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 260,
                    mainAxisExtent: MediaQuery.textScalerOf(context).scale(190),
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                  ),
                  itemCount: shown.length,
                  itemBuilder: (context, index) {
                    final note = shown[index];
                    return NoteCard(
                      key: ValueKey(note.id),
                      note: note,
                      onTap: () => _openNote(note),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
