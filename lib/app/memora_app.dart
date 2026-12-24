import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../features/connection/presentation/widgets/connection_watcher.dart';
import '../features/editor/presentation/pages/editor_page.dart';
import '../features/profile/presentation/viewmodels/language_view_model.dart';
import '../l10n/l10n.dart';

class MemoraApp extends ConsumerWidget {
  const MemoraApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageViewModelProvider);
    return MaterialApp(
      title: 'Memora',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      locale: language == null ? null : Locale(language.code),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        // The panel has fixed heights, so very large text is capped.
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: ConnectionWatcher(child: child!),
        ),
      ),
      home: const EditorPage(),
    );
  }
}
