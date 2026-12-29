enum AppLanguage {
  french('fr'),
  english('en');

  const AppLanguage(this.code);

  final String code;

  AppLanguage get opposite => this == AppLanguage.french
      ? AppLanguage.english
      : AppLanguage.french;

  /// Older saved states did not contain a language and use the new French default.
  static AppLanguage fromCode(String? code) {
    for (final language in AppLanguage.values) {
      if (language.code == code) return language;
    }
    return AppLanguage.french;
  }
}
