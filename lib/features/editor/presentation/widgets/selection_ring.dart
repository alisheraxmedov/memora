import 'package:material_ui/material_ui.dart';

/// A rounded box with a ring around it when it is the chosen one.
class SelectionRing extends StatelessWidget {
  const SelectionRing({
    super.key,
    required this.isSelected,
    required this.radius,
    required this.background,
    required this.child,
  });

  final bool isSelected;
  final double radius;

  /// The colour behind the box, shown between it and the ring.
  final Color background;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          if (isSelected) ...[
            BoxShadow(color: colors.primary, spreadRadius: 4),
            BoxShadow(color: background, spreadRadius: 2),
          ],
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: child,
      ),
    );
  }
}
