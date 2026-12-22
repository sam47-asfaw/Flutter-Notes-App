import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';

class ColorPicker extends StatelessWidget {
  const ColorPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          for (final (id, option) in AppTheme.noteColors.indexed)
            IconButton(
              onPressed: () => onSelected(id),
              tooltip: option.name,
              isSelected: id == selected,
              icon: _Swatch(option.color),
              selectedIcon: _Swatch(
                option.color,
                child: const Icon(Icons.check, size: 20, color: AppTheme.ink),
              ),
            ),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.color, {this.child});

  final Color color;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: AppTheme.ink.withValues(alpha: child == null ? 0.25 : 1),
          width: child == null ? 1 : 2,
        ),
      ),
      child: child,
    );
  }
}
