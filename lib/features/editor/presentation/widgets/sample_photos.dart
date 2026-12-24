import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Three drawn photos in a pile that show what the app is about.
class SamplePhotos extends StatelessWidget {
  const SamplePhotos({super.key});

  static const Size _size = Size(342, 320);

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox.fromSize(
        size: _size,
        child: const Stack(
          children: [
            Positioned(
              left: 14,
              top: 24,
              child: _SamplePhoto(name: 'lola', width: 158, degrees: -11),
            ),
            Positioned(
              right: 14,
              top: 8,
              child: _SamplePhoto(name: 'dengiz', width: 158, degrees: 10),
            ),
            Positioned(
              left: 78,
              top: 54,
              child: _SamplePhoto(name: 'gumbaz', width: 186, degrees: -2),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SamplePhoto extends StatelessWidget {
  const _SamplePhoto({
    required this.name,
    required this.width,
    required this.degrees,
  });

  final String name;
  final double width;
  final double degrees;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: degrees * math.pi / 180,
    child: Container(
      width: width,
      height: width * 1.35,
      padding: const EdgeInsets.fromLTRB(9, 9, 9, 36),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        boxShadow: const [
          BoxShadow(
            color: Color(0x73000000),
            blurRadius: 28,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Image.asset('assets/images/$name.png', fit: BoxFit.cover),
    ),
  );
}
