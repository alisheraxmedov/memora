import 'animation_mood.dart';

/// How one photo turns into the next, in the order they are offered.
enum PhotoAnimation {
  dissolve(AnimationMood.calm),
  zoom(AnimationMood.calm),
  blur(AnimationMood.calm),
  light(AnimationMood.calm),
  circle(AnimationMood.calm),
  heart(AnimationMood.calm),
  star(AnimationMood.calm),
  polaroid(AnimationMood.calm),

  /// Swings three times, so it needs longer than the others.
  pendulum(AnimationMood.lively, change: Duration(milliseconds: 2400)),
  cube(AnimationMood.lively),
  flip(AnimationMood.lively),
  push(AnimationMood.lively),
  clock(AnimationMood.lively),
  spin(AnimationMood.lively),
  whip(AnimationMood.lively),
  glitch(AnimationMood.lively);

  const PhotoAnimation(
    this.mood, {
    this.change = const Duration(milliseconds: 900),
  });

  final AnimationMood mood;

  /// How long the change from the photo before takes.
  final Duration change;

  /// Whether the new photo is uncovered over the old one by a moving edge that
  /// the app draws itself, instead of by the encoder's own transitions.
  bool get isReveal => switch (this) {
    pendulum || heart || star => true,
    _ => false,
  };
}
