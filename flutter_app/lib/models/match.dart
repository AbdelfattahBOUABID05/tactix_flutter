import 'package:flutter_application_1/models/formation.dart';
import 'package:flutter_application_1/models/player.dart';
import 'package:flutter_application_1/models/player_position.dart';

const emptyMatchFormation = Formation(
  id: 'empty',
  name: 'No formation',
  schemeId: '4-3-3',
  positions: <PlayerPosition>[],
);

enum MatchVenue {
  home('Dar (Home)'),
  away('Barra (Away)');

  const MatchVenue(this.label);

  final String label;
}

/// A historical match record. The formation and squad are snapshots so later
/// edits or deletions in the squad do not rewrite match history.
class MatchRecord {
  const MatchRecord({
    required this.id,
    required this.opponent,
    required this.date,
    required this.venue,
    this.teamGoals = 0,
    this.opponentGoals = 0,
    this.scorerPlayerIds = const <String>[],
    this.formationSnapshot = emptyMatchFormation,
    this.squadSnapshot = const <Player>[],
  });

  final String id;
  final String opponent;
  final DateTime date;
  final MatchVenue venue;
  final int teamGoals;
  final int opponentGoals;
  final List<String> scorerPlayerIds;
  final Formation formationSnapshot;
  final List<Player> squadSnapshot;

  String get dateLabel {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  String get resultLabel => '$teamGoals - $opponentGoals';

  Player? playerById(String? playerId) {
    if (playerId == null) return null;
    for (final player in squadSnapshot) {
      if (player.id == playerId) return player;
    }
    return null;
  }

  MatchRecord copyWith({
    String? id,
    String? opponent,
    DateTime? date,
    MatchVenue? venue,
    int? teamGoals,
    int? opponentGoals,
    List<String>? scorerPlayerIds,
    Formation? formationSnapshot,
    List<Player>? squadSnapshot,
  }) {
    return MatchRecord(
      id: id ?? this.id,
      opponent: opponent ?? this.opponent,
      date: date ?? this.date,
      venue: venue ?? this.venue,
      teamGoals: teamGoals ?? this.teamGoals,
      opponentGoals: opponentGoals ?? this.opponentGoals,
      scorerPlayerIds: scorerPlayerIds ?? this.scorerPlayerIds,
      formationSnapshot: formationSnapshot ?? this.formationSnapshot,
      squadSnapshot: squadSnapshot ?? this.squadSnapshot,
    );
  }

  MatchRecord deepCopy() {
    return MatchRecord(
      id: id,
      opponent: opponent,
      date: date,
      venue: venue,
      teamGoals: teamGoals,
      opponentGoals: opponentGoals,
      scorerPlayerIds: List<String>.of(scorerPlayerIds),
      formationSnapshot: formationSnapshot.deepCopy(),
      squadSnapshot: squadSnapshot
          .map((player) => player.copyWith())
          .toList(growable: false),
    );
  }
}
