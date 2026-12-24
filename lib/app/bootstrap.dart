import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/services/temporary_files.dart';
import '../features/profile/profile_providers.dart';
import 'memora_app.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Only the type is printed: a message can hold the path of a photo.
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Uncaught ${error.runtimeType}\n$stack');
    return true;
  };
  LicenseRegistry.addLicense(_fontLicenses);
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final container = ProviderContainer();
  final language = await container
      .read(settingsRepositoryProvider)
      .loadLanguage();
  container.dispose();
  runApp(
    ProviderScope(
      overrides: [savedLanguageProvider.overrideWithValue(language)],
      child: const MemoraApp(),
    ),
  );
  unawaited(deleteOldTemporaryFiles());
}

const Map<String, String> _fontLicenseAssets = {
  'Google Sans Flex': 'assets/fonts/OFL.txt',
  'Google Sans': 'assets/fonts/OFL-GoogleSans.txt',
  'Playfair Display': 'assets/fonts/OFL-PlayfairDisplay.txt',
  'Lobster': 'assets/fonts/OFL-Lobster.txt',
  'Caveat': 'assets/fonts/OFL-Caveat.txt',
};

Stream<LicenseEntry> _fontLicenses() async* {
  for (final MapEntry(key: font, value: asset) in _fontLicenseAssets.entries) {
    yield LicenseEntryWithLineBreaks([
      font,
    ], await rootBundle.loadString(asset));
  }
}
