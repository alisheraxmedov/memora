import 'slideshow_moment.dart';

/// The timing shared by the preview and the exported video.
///
/// Every photo owns one [slot]. The change from the photo before it plays at
/// the start of that slot, so a video always lasts exactly one slot for each
/// photo.
class SlideshowTimeline {
  const SlideshowTimeline(this.changes);

  static const Duration slot = Duration(seconds: 3);

  /// How much a photo grows in the zoom animation while it is on screen.
  static const double zoomGrowth = 0.18;

  /// How long that growth takes.
  static const Duration _zoom = Duration(milliseconds: 3900);

  /// How long a photo rests before the change that the person wants to see.
  static const Duration _lead = Duration(milliseconds: 400);

  /// How long the change that brings in each photo takes. The first photo is
  /// there from the start.
  final List<Duration> changes;

  static Duration lengthOf(int count) => slot * count;

  /// When photo [index] has fully come in after a [change] of this length.
  static Duration settledAt(int index, Duration change) =>
      index == 0 ? Duration.zero : slot * index + change;

  /// Where to start to see photo [index] come in.
  static Duration beforeChange(int index) =>
      index == 0 ? Duration.zero : slot * index - _lead;

  Duration get total => lengthOf(changes.length);

  Duration startOf(int index) => slot * index;

  /// When photo [index] has fully come in.
  Duration settled(int index) => settledAt(index, changes[index]);

  SlideshowMoment at(Duration position) {
    final slotUs = slot.inMicroseconds;
    final us = position.inMicroseconds.clamp(0, total.inMicroseconds - 1);
    final index = us ~/ slotUs;
    final since = us - index * slotUs;
    final time = index == 0
        ? 1.0
        : (since / changes[index].inMicroseconds).clamp(0.0, 1.0);
    return SlideshowMoment(
      index: index,
      time: time,
      progress: ease(time),
      sinceStart: Duration(microseconds: since),
    );
  }

  /// Cubic ease in and out, the same formula as the encoder's easeInOutCubic.
  static double ease(double x) {
    if (x <= 0) return 0;
    if (x >= 1) return 1;
    if (x < 0.5) return 4 * x * x * x;
    final rest = 2 - 2 * x;
    return 1 - rest * rest * rest / 2;
  }

  static double zoomAt(Duration sinceStart) =>
      1 + zoomGrowth * sinceStart.inMicroseconds / _zoom.inMicroseconds;
}
