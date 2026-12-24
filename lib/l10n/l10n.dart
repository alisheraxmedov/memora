import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

extension L10nContext on BuildContext {
  /// The texts of the app in the chosen language.
  AppLocalizations get l10n => AppLocalizations.of(this);
}
