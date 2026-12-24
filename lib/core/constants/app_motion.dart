import 'package:material_ui/material_ui.dart';

/// Timing of the interface. The timing of videos is in SlideshowTimeline.
abstract final class AppMotion {
  static const Duration morph = Duration(milliseconds: 500);
  static const Duration fade = Duration(milliseconds: 300);
  static const Curve morphCurve = Cubic(0.2, 0, 0, 1);

  /// [duration], or none when the phone asks for less motion.
  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}
