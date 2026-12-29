import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/core/l10n/app_language.dart';
import 'package:flutter_application_1/core/l10n/app_localizations.dart';
import 'package:flutter_application_1/core/state/app_state.dart';
import 'package:flutter_application_1/core/state/app_state_data.dart';

class MemoryLocalizationStorage implements AppStateStorage {
  AppStateData? data;

  @override
  Future<AppStateData?> read() async => data;

  @override
  Future<void> write(AppStateData value) async {
    data = value;
  }
}

void main() {
  test('French translations and interpolation are available', () {
    final strings = const AppStrings(AppLanguage.french);

    expect(strings.translate('Team overview'), 'Vue d’ensemble de l’équipe');
    expect(
      strings.translate('Welcome back, {name}. Your tactical board is ready for the next session.', <String, String>{'name': 'Karim'}),
      'Bon retour, Karim. Votre tableau tactique est prêt pour la prochaine séance.',
    );
    expect(strings.translate('Custom user value'), 'Custom user value');
  });

  test('English keeps the source strings', () {
    const strings = AppStrings(AppLanguage.english);
    expect(strings.translate('Team overview'), 'Team overview');
    expect(AppLanguage.fromCode('en'), AppLanguage.english);
    expect(AppLanguage.fromCode(null), AppLanguage.french);
  });

  test('language choice survives local save and reload', () async {
    final storage = MemoryLocalizationStorage();
    final state = await TactixAppState.load(storage: storage);
    expect(state.language, AppLanguage.french);

    state.toggleLanguage();
    expect(state.language, AppLanguage.english);
    expect(state.snapshot.toJson()['language'], 'en');
    await state.flush();

    final restored = await TactixAppState.load(storage: storage);
    expect(restored.language, AppLanguage.english);
  });

  test('legacy saved data without a language defaults to French', () {
    final json = AppStateData.empty().toJson()..remove('language');
    final data = AppStateData.fromJson(json);

    expect(data.language, AppLanguage.french);
    expect(TactixAppState.fromData(data).language, AppLanguage.french);
  });
}
