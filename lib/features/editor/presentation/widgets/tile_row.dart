import 'package:material_ui/material_ui.dart';

import 'selection_ring.dart';

/// Tiles that scroll sideways.
class TileRow extends StatelessWidget {
  const TileRow({super.key, this.tileWidth, required this.children});

  /// Null when every tile has its own width.
  final double? tileWidth;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListView.separated(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(
      horizontal: 20,
      vertical: SelectionRing.space,
    ),
    itemCount: children.length,
    separatorBuilder: (_, _) => const SizedBox(width: 10),
    itemBuilder: (_, index) => tileWidth == null
        ? children[index]
        : SizedBox(width: tileWidth, child: children[index]),
  );
}
