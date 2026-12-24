import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/entities/polaroid_layout.dart';
import '../../domain/entities/slideshow.dart';
import 'polaroid_card.dart';
import 'slide_picture.dart';

/// The table with the Polaroid cards from [first] to [last] on it.
class PolaroidPile extends StatelessWidget {
  const PolaroidPile({
    super.key,
    required this.slideshow,
    required this.first,
    required this.last,
    required this.fall,
    required this.decodeHeight,
  });

  final Slideshow slideshow;
  final int first;
  final int last;

  /// How far the last card has fallen, from 0 to 1.
  final double fall;
  final int decodeHeight;

  /// The table comes in under the first card, unless the video starts so.
  double get _tableOpacity => first == last && first > 0 ? fall : 1;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Opacity(
        opacity: _tableOpacity,
        child: const ColoredBox(color: Color(PolaroidLayout.tableColor)),
      ),
      // Two more cards are seen under a falling one; they hide the rest.
      for (var i = math.max(first, last - 2); i <= last; i++)
        PolaroidCard(
          key: ValueKey(i),
          index: i,
          progress: i == last ? fall : 1,
          child: SlidePicture(
            slide: slideshow.slides[i],
            decodeHeight: decodeHeight,
          ),
        ),
    ],
  );
}
