import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/animation_mood.dart';
import '../../domain/entities/photo_animation.dart';

extension AnimationText on PhotoAnimation {
  String label(AppLocalizations l10n) => switch (this) {
    PhotoAnimation.dissolve => l10n.animationDissolve,
    PhotoAnimation.zoom => l10n.animationZoom,
    PhotoAnimation.push => l10n.animationPush,
    PhotoAnimation.flip => l10n.animationFlip,
    PhotoAnimation.circle => l10n.animationCircle,
    PhotoAnimation.polaroid => l10n.animationPolaroid,
    PhotoAnimation.blur => l10n.animationBlur,
    PhotoAnimation.light => l10n.animationLight,
    PhotoAnimation.heart => l10n.animationHeart,
    PhotoAnimation.star => l10n.animationStar,
    PhotoAnimation.pendulum => l10n.animationPendulum,
    PhotoAnimation.cube => l10n.animationCube,
    PhotoAnimation.clock => l10n.animationClock,
    PhotoAnimation.spin => l10n.animationSpin,
    PhotoAnimation.whip => l10n.animationWhip,
    PhotoAnimation.glitch => l10n.animationGlitch,
  };
}

extension MoodText on AnimationMood {
  String label(AppLocalizations l10n) => switch (this) {
    AnimationMood.lively => l10n.animationLively,
    AnimationMood.calm => l10n.animationCalm,
  };
}
