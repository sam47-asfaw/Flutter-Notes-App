import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../data/note_repository.dart';
import '../models/note.dart';
import '../widgets/color_picker.dart';

/// Writes a new note, or edits [note]. Pops with the saved note.
class NoteEditScreen extends StatefulWidget {
  const NoteEditScreen({super.key, required this.repository, this.note});

  final NoteRepository repository;
  final Note? note;

  @override
  State<NoteEditScreen> createState() => _NoteEditScreenState();
}

class _NoteEditScreenState extends State<NoteEditScreen> {
  late final _title = TextEditingController(text: widget.note?.title);
  late final _content = TextEditingController(text: widget.note?.content);
  late final int _firstColorId =
      widget.note?.colorId ?? Random().nextInt(AppTheme.noteColors.length);
  late int _colorId = _firstColorId;
  bool _saving = false;

  bool get _isBlank =>
      _title.text.trim().isEmpty && _content.text.trim().isEmpty;

  bool get _hasChanges {
    final note = widget.note;
    if (note == null) return !_isBlank;
    return _title.text != note.title ||
        _content.text != note.content ||
        _colorId != _firstColorId;
  }

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    final content = _content.text.trim();
    final note =
        widget.note?.copyWith(
          title: title,
          content: content,
          colorId: _colorId,
          updatedAt: DateTime.now(),
        ) ??
        Note.create(title: title, content: content, colorId: _colorId);

    setState(() => _saving = true);
    try {
      await widget.repository.save(note);
      if (mounted) Navigator.of(context).pop(note);
    } catch (error) {
      debugPrint('Could not save the note: $error');
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save the note. Try again.')),
      );
    }
  }

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => Theme(
        data: AppTheme.note,
        child: AlertDialog(
          title: const Text('Discard your changes?'),
          content: const Text('What you wrote has not been saved.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Discard'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Keep writing'),
            ),
          ],
        ),
      ),
    );
    if (discard == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final canSave = !_saving && !_isBlank && _hasChanges;
    return PopScope<Note>(
      canPop: !_saving && !_hasChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_saving) _confirmDiscard();
      },
      child: Theme(
        data: AppTheme.note,
        child: Scaffold(
          backgroundColor: AppTheme.noteColor(_colorId),
          appBar: AppBar(
            title: Text(widget.note == null ? 'New note' : 'Edit note'),
            actions: [
              FilledButton(
                onPressed: canSave ? _save : null,
                child: const Text('Save'),
              ),
              const SizedBox(width: 16),
            ],
          ),
          body: SafeArea(
            child: Center(
              child: SizedBox(
                width: 720,
                child: Column(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                        child: Column(
                          children: [
                            TextField(
                              controller: _title,
                              onChanged: (_) => setState(() {}),
                              autofocus: widget.note == null,
                              readOnly: _saving,
                              textCapitalization: TextCapitalization.sentences,
                              textInputAction: TextInputAction.next,
                              style: AppTheme.title,
                              decoration: _decoration('Title'),
                            ),
                            Expanded(
                              child: TextField(
                                controller: _content,
                                onChanged: (_) => setState(() {}),
                                readOnly: _saving,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                keyboardType: TextInputType.multiline,
                                maxLines: null,
                                expands: true,
                                textAlignVertical: TextAlignVertical.top,
                                style: AppTheme.body,
                                decoration: _decoration('Write your note'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    ColorPicker(
                      selected: _colorId,
                      onSelected: (id) => setState(() => _colorId = id),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static InputDecoration _decoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: AppTheme.fadedInk),
    border: InputBorder.none,
  );
}
