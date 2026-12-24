import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/photo_frame.dart';

extension FrameText on PhotoFrame {
  String label(AppLocalizations l10n) => switch (this) {
    PhotoFrame.none => l10n.frameNone,
    PhotoFrame.player => l10n.framePlayer,
    PhotoFrame.hearts => l10n.frameHearts,
    PhotoFrame.wood => l10n.frameWood,
    PhotoFrame.gold => l10n.frameGold,
    PhotoFrame.white => l10n.frameWhite,
    PhotoFrame.flowers => l10n.frameFlowers,
    PhotoFrame.confetti => l10n.frameConfetti,
    PhotoFrame.film => l10n.frameFilm,
    PhotoFrame.neon => l10n.frameNeon,
  };
}
