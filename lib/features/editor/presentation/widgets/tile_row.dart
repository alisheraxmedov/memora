import 'package:material_ui/material_ui.dart';

/// Tiles of one width that scroll sideways.
class TileRow extends StatelessWidget {
  const TileRow({super.key, required this.tileWidth, required this.children});

  /// Room for the ring around the chosen tile.
  static const double _ringSpace = 4;

  final double tileWidth;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListView.separated(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: _ringSpace),
    itemCount: children.length,
    separatorBuilder: (_, _) => const SizedBox(width: 10),
    itemBuilder: (_, index) =>
        SizedBox(width: tileWidth, child: children[index]),
  );
}
