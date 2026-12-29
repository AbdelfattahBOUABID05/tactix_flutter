import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/api/api_client.dart';
import 'package:flutter_application_1/core/state/app_state.dart';
import 'package:flutter_application_1/features/formation/formation_screen.dart';
import 'package:flutter_application_1/main.dart';

TactixApp authenticatedApp() {
  final state = TactixAppState();
  state.applyAuthenticatedUser(
    const AuthUser(
      id: 'test-user',
      email: 'coach@example.test',
      name: 'Coach Test',
    ),
  );
  return TactixApp(appState: state);
}

void main() {
  testWidgets('boots into the French home shell with all five main sections', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(authenticatedApp());

    expect(find.text('Vue d’ensemble de l’équipe'), findsOneWidget);
    expect(find.text('Accueil'), findsWidgets);
    expect(find.text('Formation'), findsWidgets);
    expect(find.text('Joueurs'), findsWidgets);
    expect(find.text('Entraînement'), findsWidgets);
    expect(find.text('Profil'), findsWidgets);
  });

  testWidgets('language button switches the interface to English', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(authenticatedApp());
    expect(find.text('Vue d’ensemble de l’équipe'), findsOneWidget);

    await tester.tap(find.byKey(const Key('language-switch-button')));
    await tester.pumpAndSettle();

    expect(find.text('Team overview'), findsOneWidget);
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Players'), findsWidgets);
  });

  testWidgets('opens formation board from home quick action', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(authenticatedApp());
    await tester.pumpAndSettle();

    expect(find.text('Vue d’ensemble de l’équipe'), findsOneWidget);

    final quickNavigationCard = find.ancestor(
      of: find.text('Navigation rapide'),
      matching: find.byType(Card),
    );
    final formationQuickAction = find.ancestor(
      of: find.descendant(
        of: quickNavigationCard,
        matching: find.text('Formation'),
      ),
      matching: find.byWidgetPredicate((widget) => widget is ButtonStyleButton),
    );

    await tester.ensureVisible(formationQuickAction);
    await tester.tap(formationQuickAction);
    await tester.pumpAndSettle();

    expect(find.byType(FormationBoard), findsOneWidget);
    expect(find.text('Tableau tactique interactif'), findsOneWidget);
    expect(find.text('Formations enregistrées'), findsOneWidget);
  });

  testWidgets('ignores repeated taps while opening formation board', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(authenticatedApp());
    await tester.pumpAndSettle();

    final quickNavigationCard = find.ancestor(
      of: find.text('Navigation rapide'),
      matching: find.byType(Card),
    );
    final formationQuickAction = find.ancestor(
      of: find.descendant(
        of: quickNavigationCard,
        matching: find.text('Formation'),
      ),
      matching: find.byWidgetPredicate((widget) => widget is ButtonStyleButton),
    );

    await tester.ensureVisible(formationQuickAction);
    await tester.tap(formationQuickAction);
    await tester.tap(formationQuickAction, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byType(FormationBoard), findsOneWidget);
  });
}
