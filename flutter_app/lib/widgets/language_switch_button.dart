import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/l10n/app_language.dart';
import 'package:flutter_application_1/core/l10n/app_localizations.dart';
import 'package:flutter_application_1/core/state/app_state.dart';

class LanguageSwitchButton extends StatelessWidget {
  const LanguageSwitchButton({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isFrench = state.language == AppLanguage.french;

    return IconButton(
      key: const Key('language-switch-button'),
      tooltip: isFrench
          ? 'Switch to English'.tr(context)
          : 'Switch to French'.tr(context),
      onPressed: state.toggleLanguage,
      icon: const Icon(Icons.language),
    );
  }
}
