import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/photo_filter.dart';

extension FilterText on PhotoFilter {
  String label(AppLocalizations l10n) => switch (this) {
    PhotoFilter.original => l10n.filterOriginal,
    PhotoFilter.bright => l10n.filterBright,
    PhotoFilter.dark => l10n.filterDark,
    PhotoFilter.warm => l10n.filterWarm,
    PhotoFilter.cool => l10n.filterCool,
    PhotoFilter.vivid => l10n.filterVivid,
    PhotoFilter.soft => l10n.filterSoft,
    PhotoFilter.retro => l10n.filterRetro,
    PhotoFilter.mono => l10n.filterMono,
    PhotoFilter.noir => l10n.filterNoir,
    PhotoFilter.sepia => l10n.filterSepia,
  };
}
