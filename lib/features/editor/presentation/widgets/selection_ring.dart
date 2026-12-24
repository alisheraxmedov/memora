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

  /// How far the ring reaches out of the box: rows of them leave this room.
  static const double space = 4;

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
            BoxShadow(color: colors.primary, spreadRadius: space),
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
