import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/core/state/app_state.dart';
import 'package:flutter_application_1/models/player.dart';
import 'package:flutter_application_1/models/player_validation.dart';

void main() {
  final existing = <Player>[
    const Player(
      id: 'p1',
      name: 'First Player',
      jerseyNumber: 7,
      position: PlayerRole.cm,
    ),
    const Player(
      id: 'p2',
      name: 'Second Player',
      jerseyNumber: 9,
      position: PlayerRole.st,
    ),
  ];

  group('player validation', () {
    test('rejects blank names and invalid jersey numbers', () {
      expect(PlayerValidation.nameError('   '), isNotNull);
      expect(PlayerValidation.nameError('Valid Name'), isNull);
      expect(PlayerValidation.jerseyNumberError(''), isNotNull);
      expect(PlayerValidation.jerseyNumberError('abc'), isNotNull);
      expect(PlayerValidation.jerseyNumberError('0'), isNotNull);
      expect(PlayerValidation.jerseyNumberError('-1'), isNotNull);
      expect(PlayerValidation.jerseyNumberError('100'), isNotNull);
      expect(PlayerValidation.jerseyNumberError('1.5'), isNotNull);
      expect(PlayerValidation.jerseyNumberError(' 10 '), isNull);
    });

    test(
      'rejects duplicate jersey numbers but allows the player being edited',
      () {
        expect(
          PlayerValidation.jerseyNumberError('7', existingPlayers: existing),
          isNotNull,
        );
        expect(
          PlayerValidation.jerseyNumberError(
            '7',
            existingPlayers: existing,
            editingPlayerId: 'p1',
          ),
          isNull,
        );
        expect(
          PlayerValidation.jerseyNumberError('9', existingPlayers: existing),
          isNotNull,
        );
      },
    );

    test('state does not add or update invalid players', () {
      final state = TactixAppState(seedSamples: false);
      expect(
        state.addPlayer(
          const Player(
            id: 'bad-name',
            name: ' ',
            jerseyNumber: 10,
            position: PlayerRole.cm,
          ),
        ),
        isFalse,
      );
      expect(
        state.addPlayer(
          const Player(
            id: 'bad-number',
            name: 'Valid Name',
            jerseyNumber: 0,
            position: PlayerRole.cm,
          ),
        ),
        isFalse,
      );
      expect(state.players, isEmpty);

      expect(state.addPlayer(existing.first), isTrue);
      expect(state.addPlayer(existing.last), isTrue);
      expect(
        state.updatePlayer(existing.first.copyWith(jerseyNumber: 9)),
        isFalse,
      );
      expect(state.playerById('p1')?.jerseyNumber, 7);
      expect(state.updatePlayer(existing.first.copyWith(name: '')), isFalse);
      expect(state.playerById('p1')?.name, 'First Player');
    });
  });
}
