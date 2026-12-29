import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_1/core/l10n/app_language.dart';
import 'package:flutter_application_1/core/state/app_state.dart';
import 'package:flutter_application_1/core/state/app_state_data.dart';

void main() {
  test('shared preferences round-trips saved state and preserves empty data', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final storage = SharedPreferencesAppStateStorage();

    expect(await storage.read(), isNull);

    final state = TactixAppState();
    await storage.write(state.snapshot);
    final restored = await storage.read();
    expect(restored, isNotNull);
    final restoredData = restored!;
    expect(restoredData.players, hasLength(state.players.length));
    expect(restoredData.players.first.name, state.players.first.name);
    expect(restoredData.formations, hasLength(state.savedFormations.length));
    expect(
      restoredData.formations.first.positions,
      hasLength(state.formation.positions.length),
    );
    expect(
      restoredData.formations.first.opponentPlayers,
      hasLength(state.opponentPlayers.length),
    );
    expect(
      restoredData.formations.first.opponentPlayers.first.x,
      state.opponentPlayers.first.x,
    );
    expect(
      restoredData.trainingSessions.first.date,
      state.trainingSessions.first.date,
    );
    expect(restoredData.language, AppLanguage.french);

    state.setLanguage(AppLanguage.english);
    await storage.write(state.snapshot);
    expect((await storage.read())!.language, AppLanguage.english);

    await storage.write(AppStateData.empty());
    final empty = await storage.read();
    expect(empty, isNotNull);
    final emptyData = empty!;
    expect(emptyData.players, isEmpty);
    expect(emptyData.formations, isEmpty);
    expect(emptyData.opponentPlayers, isEmpty);
  });
}
