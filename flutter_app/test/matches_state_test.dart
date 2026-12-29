import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/core/state/app_state.dart';
import 'package:flutter_application_1/core/state/app_state_data.dart';
import 'package:flutter_application_1/models/formation.dart';
import 'package:flutter_application_1/models/match.dart';
import 'package:flutter_application_1/models/match_validation.dart';
import 'package:flutter_application_1/models/player.dart';
import 'package:flutter_application_1/models/training.dart';

class MatchMemoryStorage implements AppStateStorage {
  MatchMemoryStorage({this.data});

  AppStateData? data;
  String? _encoded;
  int writeCount = 0;

  @override
  Future<AppStateData?> read() async {
    final encoded = _encoded;
    if (encoded == null) return data;
    return AppStateData.fromJson(
      Map<String, dynamic>.from(jsonDecode(encoded) as Map),
    );
  }

  @override
  Future<void> write(AppStateData value) async {
    data = value;
    _encoded = jsonEncode(value.toJson());
    writeCount++;
  }
}

MatchRecord makeMatch({
  String id = 'm1',
  String opponent = 'Rival FC',
  int teamGoals = 2,
  int opponentGoals = 1,
  List<String> scorers = const <String>[],
  Formation? formation,
  List<Player> players = const <Player>[],
}) {
  return MatchRecord(
    id: id,
    opponent: opponent,
    date: DateTime(2026, 5, 20, 18, 30),
    venue: MatchVenue.home,
    teamGoals: teamGoals,
    opponentGoals: opponentGoals,
    scorerPlayerIds: scorers,
    formationSnapshot: formation?.deepCopy() ?? emptyMatchFormation,
    squadSnapshot: players,
  );
}

void main() {
  group('Tactix matches', () {
    test('adds, updates and deletes a match', () {
      final state = TactixAppState();
      final match = makeMatch(
        formation: state.savedFormations.first,
        players: state.players,
        scorers: const <String>['p9'],
      );

      expect(state.addMatch(match), isTrue);
      expect(state.matches, hasLength(1));
      expect(state.matchById('m1')?.opponent, 'Rival FC');

      expect(
        state.updateMatch(
          match.copyWith(
            opponent: 'Updated FC',
            teamGoals: 3,
            scorerPlayerIds: const <String>['p9', 'p10'],
          ),
        ),
        isTrue,
      );
      expect(state.matchById('m1')?.opponent, 'Updated FC');
      expect(state.matchById('m1')?.teamGoals, 3);
      expect(state.matchById('m1')?.scorerPlayerIds, hasLength(2));

      state.deleteMatch('m1');
      expect(state.matches, isEmpty);
    });

    test('rejects invalid matches without changing saved matches', () {
      final state = TactixAppState(seedSamples: false);

      expect(state.addMatch(makeMatch(opponent: ' ')), isFalse);
      expect(state.addMatch(makeMatch(teamGoals: -1)), isFalse);
      expect(
        state.addMatch(makeMatch(scorers: const <String>['p1', 'p1'])),
        isFalse,
      );
      expect(MatchValidation.scoreError(null), isNotNull);
      expect(state.matches, isEmpty);
    });

    test('keeps formation and player snapshots when later data changes', () {
      final state = TactixAppState();
      final formation = state.savedFormations.first;
      final originalX = formation.findPosition('st')?.x;
      final match = makeMatch(
        formation: formation,
        players: state.players,
        scorers: const <String>['p1'],
      );
      state.addMatch(match);

      state.movePosition('st', x: 0.91, y: 0.11);
      state.deletePlayer('p1');

      final savedMatch = state.matchById('m1')!;
      expect(
        savedMatch.formationSnapshot.findPosition('st')?.x,
        closeTo(originalX!, 0.001),
      );
      expect(
        savedMatch.squadSnapshot.any((player) => player.id == 'p1'),
        isTrue,
      );
      expect(state.matchPlayer(savedMatch, 'p1')?.name, 'Yassine Bounou');
      expect(state.matches, hasLength(1));
    });

    test(
      'save and load preserves match result, scorers and snapshots',
      () async {
        final storage = MatchMemoryStorage();
        final state = await TactixAppState.load(storage: storage);
        state.updateCoachProfile(
          name: 'Match Coach',
          email: 'match@example.test',
          profilePhoto: 'match-photo',
        );
        state.addMatch(
          makeMatch(
            formation: state.savedFormations.first,
            players: state.players,
            scorers: const <String>['p9', 'p10'],
          ),
        );
        await state.flush();

        final restored = await TactixAppState.load(storage: storage);
        final savedMatch = restored.matches.single;
        expect(savedMatch.opponent, 'Rival FC');
        expect(savedMatch.resultLabel, '2 - 1');
        expect(savedMatch.venue, MatchVenue.home);
        expect(savedMatch.scorerPlayerIds, <String>['p9', 'p10']);
        expect(
          savedMatch.formationSnapshot.positions,
          hasLength(state.formation.positions.length),
        );
        expect(savedMatch.squadSnapshot, hasLength(state.players.length));
        expect(restored.players, hasLength(state.players.length));
        expect(
          restored.savedFormations,
          hasLength(state.savedFormations.length),
        );
        expect(
          restored.trainingSessions,
          hasLength(state.trainingSessions.length),
        );
        expect(restored.coachName, 'Match Coach');
        expect(restored.coachEmail, 'match@example.test');
        expect(restored.profilePhoto, 'match-photo');
      },
    );

    test(
      'loads old saved data without matches and keeps existing data',
      () async {
        final oldData = AppStateData(
          players: const <Player>[
            Player(
              id: 'old-p1',
              name: 'Old Player',
              jerseyNumber: 7,
              position: PlayerRole.cm,
            ),
          ],
          formations: const <Formation>[],
          activeFormationId: '',
          opponentPlayers: const [],
          trainingSessions: const <Training>[],
          coachName: 'Old Coach',
          coachEmail: 'old@example.test',
        );
        final oldJson = oldData.toJson()..remove('matches');
        final decoded = AppStateData.fromJson(oldJson);
        expect(decoded.matches, isEmpty);

        final storage = MatchMemoryStorage(data: decoded);
        final restored = await TactixAppState.load(storage: storage);
        expect(restored.matches, isEmpty);
        expect(restored.players.single.name, 'Old Player');
        expect(restored.coachName, 'Old Coach');
        expect(restored.coachEmail, 'old@example.test');
      },
    );
  });
}
