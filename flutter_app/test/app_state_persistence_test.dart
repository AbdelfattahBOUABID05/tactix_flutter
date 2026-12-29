import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/core/state/app_state.dart';
import 'package:flutter_application_1/core/state/app_state_data.dart';
import 'package:flutter_application_1/models/player.dart';
import 'package:flutter_application_1/models/training.dart';

class MemoryAppStateStorage implements AppStateStorage {
  AppStateData? data;
  int writeCount = 0;

  @override
  Future<AppStateData?> read() async => data;

  @override
  Future<void> write(AppStateData value) async {
    data = value;
    writeCount++;
  }
}

void main() {
  group('Tactix local persistence', () {
    test('first run saves samples and reloads all editable data', () async {
      final storage = MemoryAppStateStorage();
      final firstRun = await TactixAppState.load(storage: storage);

      expect(firstRun.players, isNotEmpty);
      expect(firstRun.savedFormations, isNotEmpty);
      expect(storage.writeCount, greaterThan(0));

      firstRun.updateCoachProfile(
        name: 'Coach Test',
        email: 'coach@test.local',
        profilePhoto: 'local-photo',
      );
      expect(
        firstRun.addPlayer(
          const Player(
            id: 'p15',
            name: 'New Player',
            jerseyNumber: 20,
            position: PlayerRole.st,
          ),
        ),
        isTrue,
      );
      final opponentId = firstRun.addOpponentPlayer();
      firstRun.moveOpponentPlayer(opponentId, x: 0.81, y: 0.72);
      firstRun.saveCurrentFormationAs('My Setup');
      firstRun.addTraining(
        Training(
          id: 't3',
          title: 'Saved Session',
          focusArea: 'Possession',
          date: DateTime(2026, 4, 1, 10, 30),
          description: 'Persist me',
          durationMinutes: 60,
        ),
      );
      await firstRun.flush();

      final restored = await TactixAppState.load(storage: storage);
      expect(restored.coachName, 'Coach Test');
      expect(restored.coachEmail, 'coach@test.local');
      expect(restored.profilePhoto, 'local-photo');
      expect(restored.playerById('p15')?.name, 'New Player');
      expect(restored.trainingById('t3')?.title, 'Saved Session');
      expect(restored.trainingById('t3')?.date, DateTime(2026, 4, 1, 10, 30));
      expect(restored.activeFormationId, isNot('4-3-3'));
      expect(restored.formation.name, 'My Setup');
      expect(
        restored.opponentPlayers,
        hasLength(firstRun.opponentPlayers.length),
      );
      expect(restored.opponentPlayers.last.x, closeTo(0.81, 0.001));
      expect(restored.opponentPlayers.last.y, closeTo(0.72, 0.001));

      final savedSetup = restored.savedFormations.singleWhere(
        (formation) => formation.name == 'My Setup',
      );
      expect(
        savedSetup.opponentPlayers,
        hasLength(firstRun.opponentPlayers.length),
      );
    });

    test(
      'deleted data stays deleted instead of restoring first-run samples',
      () async {
        final storage = MemoryAppStateStorage();
        final state = await TactixAppState.load(storage: storage);

        for (final player in state.players) {
          state.deletePlayer(player.id);
        }
        for (final session in state.trainingSessions) {
          state.deleteTraining(session.id);
        }
        for (final formation in state.savedFormations) {
          state.deleteSavedFormation(formation.id);
        }
        for (final opponent in state.opponentPlayers) {
          state.removeOpponentPlayer(opponent.id);
        }
        state.updateCoachProfile(name: '', email: '');
        await state.flush();

        expect(state.players, isEmpty);
        expect(state.savedFormations, isEmpty);
        expect(state.trainingSessions, isEmpty);
        expect(state.opponentPlayers, isEmpty);

        final restored = await TactixAppState.load(storage: storage);
        expect(restored.players, isEmpty);
        expect(restored.savedFormations, isEmpty);
        expect(restored.trainingSessions, isEmpty);
        expect(restored.opponentPlayers, isEmpty);
        expect(restored.coachName, isEmpty);
        expect(restored.coachEmail, isEmpty);
      },
    );

    test('Save Setup stores opponents with the saved formation', () async {
      final storage = MemoryAppStateStorage();
      final state = await TactixAppState.load(storage: storage);
      final opponentId = state.addOpponentPlayer();
      state.saveCurrentFormationAs('Opponents Setup');
      await state.flush();

      final restored = await TactixAppState.load(storage: storage);
      final setup = restored.savedFormations.singleWhere(
        (formation) => formation.name == 'Opponents Setup',
      );
      expect(
        setup.opponentPlayers.map((opponent) => opponent.id),
        contains(opponentId),
      );
      expect(setup.opponentPlayers, hasLength(restored.opponentPlayers.length));
    });
  });
}
