import 'package:material_ui/material_ui.dart';

/// A colour to choose. The place to tap is larger than the dot.
class ColorDot extends StatelessWidget {
  const ColorDot({
    super.key,
    required this.color,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  static const double size = 44;

  final Color color;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: size,
          child: Center(
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: colors.onSurfaceVariant.withValues(alpha: 0.4),
                ),
                boxShadow: [
                  if (isSelected) ...[
                    BoxShadow(color: colors.primary, spreadRadius: 5),
                    BoxShadow(color: colors.surfaceContainer, spreadRadius: 3),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
