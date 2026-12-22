import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../data/note_repository.dart';
import '../models/note.dart';
import '../widgets/note_date.dart';
import 'note_edit_screen.dart';

/// Shows one note. Pops with the note if it was deleted, so the caller can
/// offer to bring it back.
class NoteReaderScreen extends StatefulWidget {
  const NoteReaderScreen({
    super.key,
    required this.repository,
    required this.note,
  });

  final NoteRepository repository;
  final Note note;

  @override
  State<NoteReaderScreen> createState() => _NoteReaderScreenState();
}

class _NoteReaderScreenState extends State<NoteReaderScreen> {
  late Note _note = widget.note;
  bool _deleting = false;

  Future<void> _edit() async {
    final edited = await Navigator.of(context).push(
      MaterialPageRoute<Note>(
        builder: (_) =>
            NoteEditScreen(repository: widget.repository, note: _note),
      ),
    );
    if (edited != null && mounted) setState(() => _note = edited);
  }

  Future<void> _delete() async {
    setState(() => _deleting = true);
    try {
      await widget.repository.delete(_note.id);
      if (mounted) Navigator.of(context).pop(_note);
    } catch (error) {
      debugPrint('Could not delete the note: $error');
      if (!mounted) return;
      setState(() => _deleting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not delete the note. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.note,
      child: Scaffold(
        backgroundColor: AppTheme.noteColor(_note.colorId),
        appBar: AppBar(
          actions: [
            IconButton(
              onPressed: _deleting ? null : _delete,
              tooltip: 'Delete note',
              icon: const Icon(Icons.delete_outline),
            ),
            const SizedBox(width: 8),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _deleting ? null : _edit,
          tooltip: 'Edit note',
          child: const Icon(Icons.edit_outlined),
        ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
              child: SizedBox(
                width: 680,
                child: SelectionArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_note.title.isNotEmpty)
                        Text(_note.title, style: AppTheme.title),
                      const SizedBox(height: 4),
                      Text(
                        formatNoteDate(_note.updatedAt),
                        style: AppTheme.date,
                      ),
                      const SizedBox(height: 20),
                      Text(_note.content, style: AppTheme.body),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
