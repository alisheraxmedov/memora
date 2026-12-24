import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/overlay_font.dart';

extension FontText on OverlayFont {
  String label(AppLocalizations l10n) => switch (this) {
    OverlayFont.plain => l10n.fontPlain,
    OverlayFont.classic => l10n.fontClassic,
    OverlayFont.festive => l10n.fontFestive,
    OverlayFont.handwriting => l10n.fontHandwriting,
  };
}
