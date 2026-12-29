import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/l10n/app_language.dart';
import 'package:flutter_application_1/core/state/app_state.dart';
import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('public registration has no role or team controls and requires 8 characters', (
    WidgetTester tester,
  ) async {
    final state = TactixAppState(seedSamples: false);
    state.setLanguage(AppLanguage.english);

    // TactixApp owns and disposes the supplied state.
    await tester.pumpWidget(TactixApp(appState: state));
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    expect(find.text('Create Tactix account'), findsOneWidget);
    expect(find.text('Role'), findsNothing);
    expect(find.text('Team ID'), findsNothing);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'New Coach');
    await tester.enterText(fields.at(1), 'new@example.test');
    await tester.enterText(fields.at(2), 'short');
    await tester.tap(find.text('Register'));
    await tester.pump();

    expect(
      find.text('Password must be at least 8 characters'),
      findsOneWidget,
    );
  });
}
