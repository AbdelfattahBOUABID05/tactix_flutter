import 'dart:convert';

import 'package:flutter_application_1/core/l10n/app_language.dart';
import 'package:flutter_application_1/models/formation.dart';
import 'package:flutter_application_1/models/match.dart';
import 'package:flutter_application_1/models/opponent_player.dart';
import 'package:flutter_application_1/models/player.dart';
import 'package:flutter_application_1/models/player_position.dart';
import 'package:flutter_application_1/models/training.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The local, backend-free representation of everything Tactix saves.
class AppStateData {
  const AppStateData({
    required this.players,
    required this.formations,
    required this.activeFormationId,
    required this.opponentPlayers,
    required this.trainingSessions,
    this.matches = const <MatchRecord>[],
    required this.coachName,
    required this.coachEmail,
    this.profilePhoto,
    this.language = AppLanguage.french,
  });

  factory AppStateData.empty() => const AppStateData(
    players: <Player>[],
    formations: <Formation>[],
    activeFormationId: '',
    opponentPlayers: <OpponentPlayer>[],
    trainingSessions: <Training>[],
    matches: <MatchRecord>[],
    coachName: '',
    coachEmail: '',
  );

  final List<Player> players;
  final List<Formation> formations;
  final String activeFormationId;
  final List<OpponentPlayer> opponentPlayers;
  final List<Training> trainingSessions;
  final List<MatchRecord> matches;
  final String coachName;
  final String coachEmail;
  final String? profilePhoto;
  final AppLanguage language;

  factory AppStateData.fromJson(Map<String, dynamic> json) {
    try {
      return AppStateData(
        players: _list<Player>(json, 'players', _playerFromJson),
        formations: _list<Formation>(json, 'formations', _formationFromJson),
        activeFormationId: json['activeFormationId'] as String? ?? '',
        opponentPlayers: _list<OpponentPlayer>(
          json,
          'opponentPlayers',
          _opponentFromJson,
        ),
        trainingSessions: _list<Training>(
          json,
          'trainingSessions',
          _trainingFromJson,
        ),
        matches: _list<MatchRecord>(json, 'matches', _matchFromJson),
        coachName: json['coachName'] as String? ?? '',
        coachEmail: json['coachEmail'] as String? ?? '',
        profilePhoto: json['profilePhoto'] as String?,
        language: AppLanguage.fromCode(json['language'] as String?),
      );
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('The saved Tactix data is not valid.');
    }
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'players': players
        .map((player) => _playerToJson(player))
        .toList(growable: false),
    'formations': formations
        .map((formation) => _formationToJson(formation))
        .toList(growable: false),
    'activeFormationId': activeFormationId,
    // Keep the current board opponents as well as the opponents attached to
    // each setup. This also preserves opponents when no setup exists.
    'opponentPlayers': opponentPlayers
        .map(_opponentToJson)
        .toList(growable: false),
    'trainingSessions': trainingSessions
        .map((session) => _trainingToJson(session))
        .toList(growable: false),
    'matches': matches.map(_matchToJson).toList(growable: false),
    'coachName': coachName,
    'coachEmail': coachEmail,
    'profilePhoto': profilePhoto,
    'language': language.code,
  };

  static List<T> _list<T>(
    Map<String, dynamic> json,
    String key,
    T Function(Map<String, dynamic> value) fromJson,
  ) {
    final value = json[key];
    if (value == null) return <T>[];
    if (value is! List<dynamic>) {
      throw const FormatException('Invalid saved list.');
    }
    return value.map((item) => fromJson(_map(item))).toList(growable: false);
  }

  static Map<String, dynamic> _map(dynamic value) {
    if (value is! Map) throw const FormatException('Invalid saved object.');
    return Map<String, dynamic>.from(value);
  }

  static Player _playerFromJson(Map<String, dynamic> json) => Player(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? '',
    jerseyNumber: (json['jerseyNumber'] as num?)?.toInt() ?? 0,
    position: PlayerRole.values.firstWhere(
      (role) => role.name == json['position'],
      orElse: () => PlayerRole.cm,
    ),
  );

  static Map<String, dynamic> _playerToJson(Player player) => <String, dynamic>{
    'id': player.id,
    'name': player.name,
    'jerseyNumber': player.jerseyNumber,
    'position': player.position.name,
  };

  static Formation _formationFromJson(Map<String, dynamic> json) => Formation(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? '',
    schemeId: json['schemeId'] as String? ?? '4-3-3',
    isPreset: json['isPreset'] as bool? ?? true,
    positions: _list<PlayerPosition>(json, 'positions', _positionFromJson),
    opponentPlayers: _list<OpponentPlayer>(
      json,
      'opponentPlayers',
      _opponentFromJson,
    ),
  );

  static Map<String, dynamic> _formationToJson(Formation formation) =>
      <String, dynamic>{
        'id': formation.id,
        'name': formation.name,
        'schemeId': formation.schemeId,
        'isPreset': formation.isPreset,
        'positions': formation.positions
            .map(_positionToJson)
            .toList(growable: false),
        'opponentPlayers': formation.opponentPlayers
            .map(_opponentToJson)
            .toList(growable: false),
      };

  static PlayerPosition _positionFromJson(Map<String, dynamic> json) =>
      PlayerPosition(
        id: json['id'] as String? ?? '',
        label: json['label'] as String? ?? '',
        x: (json['x'] as num?)?.toDouble() ?? 0,
        y: (json['y'] as num?)?.toDouble() ?? 0,
        playerId: json['playerId'] as String?,
        instructions: json['instructions'] as String? ?? '',
      );

  static Map<String, dynamic> _positionToJson(PlayerPosition position) =>
      <String, dynamic>{
        'id': position.id,
        'label': position.label,
        'x': position.x,
        'y': position.y,
        'playerId': position.playerId,
        'instructions': position.instructions,
      };

  static OpponentPlayer _opponentFromJson(Map<String, dynamic> json) =>
      OpponentPlayer(
        id: json['id'] as String? ?? '',
        label: json['label'] as String? ?? '',
        x: (json['x'] as num?)?.toDouble() ?? 0,
        y: (json['y'] as num?)?.toDouble() ?? 0,
      );

  static Map<String, dynamic> _opponentToJson(OpponentPlayer opponent) =>
      <String, dynamic>{
        'id': opponent.id,
        'label': opponent.label,
        'x': opponent.x,
        'y': opponent.y,
      };

  static Training _trainingFromJson(Map<String, dynamic> json) => Training(
    id: json['id'] as String? ?? '',
    title: json['title'] as String? ?? '',
    focusArea: json['focusArea'] as String? ?? '',
    date: DateTime.parse(
      json['date'] as String? ?? DateTime.now().toIso8601String(),
    ),
    description: json['description'] as String? ?? '',
    durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 0,
  );

  static Map<String, dynamic> _trainingToJson(Training session) =>
      <String, dynamic>{
        'id': session.id,
        'title': session.title,
        'focusArea': session.focusArea,
        'date': session.date.toIso8601String(),
        'description': session.description,
        'durationMinutes': session.durationMinutes,
      };

  static List<String> _stringList(dynamic value) {
    if (value == null) return <String>[];
    if (value is! List<dynamic>) {
      throw const FormatException('Invalid saved scorer list.');
    }
    return value
        .map((item) {
          if (item is! String) {
            throw const FormatException('Invalid saved scorer.');
          }
          return item;
        })
        .toList(growable: false);
  }

  static MatchRecord _matchFromJson(Map<String, dynamic> json) {
    final formation = json['formationSnapshot'];
    return MatchRecord(
      id: json['id'] as String? ?? '',
      opponent: json['opponent'] as String? ?? '',
      date: DateTime.parse(
        json['date'] as String? ?? DateTime.now().toIso8601String(),
      ),
      venue: MatchVenue.values.firstWhere(
        (venue) => venue.name == json['venue'],
        orElse: () => MatchVenue.home,
      ),
      teamGoals: (json['teamGoals'] as num?)?.toInt() ?? 0,
      opponentGoals: (json['opponentGoals'] as num?)?.toInt() ?? 0,
      scorerPlayerIds: _stringList(json['scorerPlayerIds']),
      formationSnapshot: formation == null
          ? emptyMatchFormation
          : _formationFromJson(_map(formation)),
      squadSnapshot: _list<Player>(json, 'squadSnapshot', _playerFromJson),
    );
  }

  static Map<String, dynamic> _matchToJson(MatchRecord match) =>
      <String, dynamic>{
        'id': match.id,
        'opponent': match.opponent,
        'date': match.date.toIso8601String(),
        'venue': match.venue.name,
        'teamGoals': match.teamGoals,
        'opponentGoals': match.opponentGoals,
        'scorerPlayerIds': List<String>.of(match.scorerPlayerIds),
        'formationSnapshot': _formationToJson(match.formationSnapshot),
        'squadSnapshot': match.squadSnapshot
            .map(_playerToJson)
            .toList(growable: false),
      };
}

abstract class AppStateStorage {
  /// Returns null only when this is the first run. An empty saved state is data,
  /// not a reason to recreate the sample squad or formations.
  Future<AppStateData?> read();

  Future<void> write(AppStateData data);
}

class SharedPreferencesAppStateStorage implements AppStateStorage {
  SharedPreferencesAppStateStorage({SharedPreferences? preferences})
    : _preferences = preferences;

  static const String _stateKey = 'tactix.app_state.v1';
  final SharedPreferences? _preferences;

  Future<SharedPreferences> _getPreferences() {
    final preferences = _preferences;
    if (preferences != null) {
      return Future<SharedPreferences>.value(preferences);
    }
    return SharedPreferences.getInstance();
  }

  @override
  Future<AppStateData?> read() async {
    final prefs = await _getPreferences();
    final encoded = prefs.getString(_stateKey);
    if (encoded == null) return null;

    try {
      final decoded = jsonDecode(encoded);
      if (decoded is! Map) {
        throw const FormatException('Invalid saved Tactix data.');
      }
      return AppStateData.fromJson(Map<String, dynamic>.from(decoded));
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('The saved Tactix data is not valid JSON.');
    }
  }

  @override
  Future<void> write(AppStateData data) async {
    final prefs = await _getPreferences();
    await prefs.setString(_stateKey, jsonEncode(data.toJson()));
  }
}
