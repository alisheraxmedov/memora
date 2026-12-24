import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Removes what the pickers and the exports of earlier days left behind.
///
/// Only what is older than a day: Android may still hand back photos that were
/// picked just before the phone closed the app.
Future<void> deleteOldTemporaryFiles({Directory? folder, DateTime? now}) async {
  try {
    // The iOS pickers write into tmp, while path_provider gives Library/Caches
    // there. On Android systemTemp is the engine's own code cache.
    final root =
        folder ??
        (Platform.isIOS ? Directory.systemTemp : await getTemporaryDirectory());
    final limit = (now ?? DateTime.now()).subtract(const Duration(days: 1));
    await for (final entry in root.list(followLinks: false)) {
      try {
        if ((await entry.stat()).modified.isBefore(limit)) {
          await entry.delete(recursive: true);
        }
      } on FileSystemException {
        // In use or already gone; the others still go.
      }
    }
  } on Exception {
    // Only tidying up: the app works without it.
  }
}
