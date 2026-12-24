/// What is on screen at one moment of the video.
class SlideshowMoment {
  const SlideshowMoment({
    required this.index,
    required this.time,
    required this.progress,
    required this.sinceStart,
  });

  /// The photo on screen, or the one coming in during a transition.
  final int index;

  /// How much of the change from the photo before [index] has passed, from 0
  /// to 1.
  final double time;

  /// The same as [time], but eased.
  final double progress;

  /// Time since photo [index] started to come in.
  final Duration sinceStart;

  bool get isTransition => progress < 1;
}
