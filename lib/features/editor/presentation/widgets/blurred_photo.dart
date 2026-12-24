import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// A photo out of focus in the middle of a change, all around or only
/// sideways.
class BlurredPhoto extends StatelessWidget {
  const BlurredPhoto({
    super.key,
    required this.progress,
    required this.child,
    this.isSideways = false,
  });

  /// The strongest blur, as a part of the width.
  static const double _strength = 0.05;

  final double progress;
  final bool isSideways;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final sigma =
          constraints.maxWidth * _strength * math.sin(math.pi * progress);
      return ImageFiltered(
        enabled: sigma > 0.01,
        imageFilter: ui.ImageFilter.blur(
          sigmaX: sigma,
          sigmaY: isSideways ? 0 : sigma,
          tileMode: TileMode.clamp,
        ),
        child: child,
      );
    },
  );
}
