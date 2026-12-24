/// A language the app speaks. [title] is its name in itself, so that it can be
/// found by someone who cannot read the current one.
enum AppLanguage {
  uzbek('uz', 'Oʻzbekcha'),
  russian('ru', 'Русский'),
  english('en', 'English');

  const AppLanguage(this.code, this.title);

  final String code;
  final String title;

  /// Null when [code] is not one of the three.
  static AppLanguage? fromCode(String? code) {
    for (final language in values) {
      if (language.code == code) return language;
    }
    return null;
  }
}
