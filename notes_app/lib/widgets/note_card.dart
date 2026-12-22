import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../models/note.dart';
import 'note_date.dart';

class NoteCard extends StatelessWidget {
  const NoteCard({super.key, required this.note, required this.onTap});

  final Note note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.noteColor(note.colorId),
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        splashColor: AppTheme.navy.withValues(alpha: 0.08),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (note.title.isNotEmpty)
                Text(
                  note.title,
                  style: AppTheme.cardTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              Text(
                formatNoteDate(note.updatedAt),
                style: AppTheme.date,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              // Shows as many whole lines as fit in what is left of the card.
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const style = AppTheme.cardBody;
                    final lineHeight = MediaQuery.textScalerOf(
                      context,
                    ).scale(style.fontSize! * style.height!);
                    final lines = constraints.maxHeight ~/ lineHeight;
                    if (lines < 1) return const SizedBox.shrink();
                    return Text(
                      note.content,
                      style: style,
                      maxLines: lines,
                      overflow: TextOverflow.ellipsis,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
