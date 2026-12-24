import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/app_language.dart';
import '../../profile_providers.dart';

final languageViewModelProvider =
    NotifierProvider<LanguageViewModel, AppLanguage?>(LanguageViewModel.new);

/// The language of the app; null when it follows the phone.
class LanguageViewModel extends Notifier<AppLanguage?> {
  @override
  AppLanguage? build() => ref.watch(savedLanguageProvider);

  void select(AppLanguage? language) {
    state = language;
    unawaited(ref.read(settingsRepositoryProvider).saveLanguage(language));
  }
}
