import 'dart:math' as math;

/// How the pendulum of a clock swings over the frame. The new photo is on its
/// left and the old one on its right. Shared by the preview and the export.
///
/// Angles are in radians: 0 hangs straight down and a positive one leans to
/// the right.
abstract final class PendulumLayout {
  /// Where it hangs from: the middle of the width, this part of the height
  /// above the frame.
  static const double pivotAbove = 0.35;

  /// From the pivot to the middle of the bob, as a part of the height.
  static const double length = 0.95;

  /// As a part of the frame's width.
  static const double bobRadius = 0.12;

  /// To the right, back to the left, and to the right for good.
  static const int swings = 3;

  static const double _spareAngle = 0.03;

  /// The lean at which the whole frame is on one side. [aspect] is the width
  /// of the frame divided by its height.
  static double maxAngle(double aspect) =>
      math.atan(aspect / 2 / pivotAbove) + _spareAngle;

  /// Where it is at the end of a [swing]; swing 0 is where it starts.
  static double angleAfter(int swing, double aspect) =>
      swing.isEven ? -maxAngle(aspect) : maxAngle(aspect);

  /// Where it is when [time], from 0 to 1, of the change has passed.
  static double angleAt(double time, double aspect) {
    if (time >= 1) return angleAfter(swings, aspect);
    final swung = math.max(0.0, time) * swings;
    final swing = swung.floor();
    final from = angleAfter(swing, aspect);
    final to = angleAfter(swing + 1, aspect);
    return from + (to - from) * _ease(swung - swing);
  }

  /// The same formula as the encoder's easeInOut.
  static double _ease(double x) => x < 0.5 ? 2 * x * x : -1 + (4 - 2 * x) * x;
}
