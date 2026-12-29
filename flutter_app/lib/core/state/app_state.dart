import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/api/api_client.dart';
import 'package:flutter_application_1/core/l10n/app_language.dart';
import 'package:flutter_application_1/core/state/app_state_data.dart';
import 'package:flutter_application_1/models/formation.dart';
import 'package:flutter_application_1/models/match.dart';
import 'package:flutter_application_1/models/match_validation.dart';
import 'package:flutter_application_1/models/opponent_player.dart';
import 'package:flutter_application_1/models/player.dart';
import 'package:flutter_application_1/models/player_position.dart';
import 'package:flutter_application_1/models/player_validation.dart';
import 'package:flutter_application_1/models/training.dart';

class TactixAppState extends ChangeNotifier {
  static const double _pitchSnapStep = 0.02;
  static const Formation _emptyFormation = Formation(
    id: 'empty',
    name: 'Empty',
    schemeId: '4-3-3',
    positions: <PlayerPosition>[],
  );

  TactixAppState({
    AppStateStorage? storage,
    bool seedSamples = true,
    ApiClient? apiClient,
  }) : _storage = storage,
       _apiClient = apiClient {
    if (seedSamples) {
      final starterIds = _players
          .take(11)
          .map((player) => player.id)
          .toList(growable: false);
      _savedFormations.addAll(
        Formation.presetSamples(starterIds).map(
          (formation) => formation.copyWith(
            opponentPlayers: List<OpponentPlayer>.of(_opponentPlayers),
          ),
        ),
      );
      _formation = _savedFormations.first;
      _activeFormationId = _formation.id;
    } else {
      _players.clear();
      _savedFormations.clear();
      _opponentPlayers.clear();
      _trainingSessions.clear();
    }
  }

  factory TactixAppState.fromData(
    AppStateData data, {
    AppStateStorage? storage,
  }) {
    final state = TactixAppState(storage: storage, seedSamples: false);
    state._players.addAll(data.players);
    state._savedFormations.addAll(data.formations);
    state._trainingSessions.addAll(data.trainingSessions);
    state._matches.addAll(data.matches);
    state._coachName = data.coachName;
    state._coachEmail = data.coachEmail;
    state._profilePhoto = data.profilePhoto;
    state._language = data.language;

    if (data.formations.isEmpty) {
      state._formation = _emptyFormation;
      state._activeFormationId = '';
      state._opponentPlayers.addAll(data.opponentPlayers);
    } else {
      final active = state.formationById(data.activeFormationId);
      state._formation = active ?? data.formations.first;
      state._activeFormationId = state._formation.id;
      state._opponentPlayers.addAll(state._formation.opponentPlayers);
      // Older/local snapshots may only contain the current board opponents.
      if (state._opponentPlayers.isEmpty && data.opponentPlayers.isNotEmpty) {
        state._opponentPlayers.addAll(data.opponentPlayers);
        state._formation = state._formation.copyWith(
          opponentPlayers: List<OpponentPlayer>.of(data.opponentPlayers),
        );
        final index = state._savedFormations.indexWhere(
          (item) => item.id == state._activeFormationId,
        );
        if (index != -1) {
          state._savedFormations[index] = state._formation;
        }
      }
    }
    return state;
  }

  static Future<TactixAppState> load({AppStateStorage? storage}) async {
    final actualStorage = storage ?? SharedPreferencesAppStateStorage();
    AppStateData? data;
    var invalidSavedData = false;
    try {
      data = await actualStorage.read();
    } on FormatException {
      // Never resurrect first-run samples because of damaged local data.
      data = AppStateData.empty();
      invalidSavedData = true;
    }

    if (data == null) {
      final state = TactixAppState(storage: actualStorage);
      await state.save();
      return state;
    }

    final state = TactixAppState.fromData(data, storage: actualStorage);
    if (invalidSavedData) {
      await state.save();
    }
    return state;
  }

  final AppStateStorage? _storage;
  Future<void> _pendingSave = Future<void>.value();

  AppStateData get snapshot => AppStateData(
    players: List<Player>.of(_players),
    formations: List<Formation>.of(_savedFormations),
    activeFormationId: _activeFormationId,
    opponentPlayers: List<OpponentPlayer>.of(_opponentPlayers),
    trainingSessions: List<Training>.of(_trainingSessions),
    matches: List<MatchRecord>.of(_matches),
    coachName: _coachName,
    coachEmail: _coachEmail,
    profilePhoto: _profilePhoto,
    language: _language,
  );

  Future<void> save() async {
    final storage = _storage;
    if (storage != null) {
      await _pendingSave;
      await storage.write(snapshot);
    }
  }

  /// Wait for automatic saves scheduled by state changes (useful in tests).
  Future<void> flush() async {
    await _pendingSave;
    await save();
  }

  @override
  void notifyListeners() {
    super.notifyListeners();
    final storage = _storage;
    if (storage == null) return;
    _pendingSave = _pendingSave.then((_) async {
      try {
        await storage.write(snapshot);
      } catch (_) {
        // A storage failure must not break the in-memory UI.
        debugPrint('Could not save Tactix state locally.');
      }
    });
  }

  @override
  void dispose() {
    unawaited(_authSubscription?.cancel());
    super.dispose();
  }

  ApiClient? _apiClient;
  StreamSubscription<AuthUser?>? _authSubscription;
  bool _isAuthenticated = false;
  bool _isAuthLoading = false;
  String? _authError;
  AppLanguage _language = AppLanguage.french;
  String _coachName = '';
  String _coachEmail = '';
  String? _profilePhoto;

  final List<Player> _players = <Player>[
    Player(id: 'p1', name: 'Yassine Bounou', jerseyNumber: 1, position: PlayerRole.gk),
    Player(id: 'p2', name: 'Achraf Hakimi', jerseyNumber: 2, position: PlayerRole.rb),
    Player(id: 'p3', name: 'Romain Saiss', jerseyNumber: 6, position: PlayerRole.cb),
    Player(id: 'p4', name: 'Nayef Aguerd', jerseyNumber: 5, position: PlayerRole.cb),
    Player(id: 'p5', name: 'Noussair Mazraoui', jerseyNumber: 3, position: PlayerRole.lb),
    Player(id: 'p6', name: 'Sofyan Amrabat', jerseyNumber: 4, position: PlayerRole.cm),
    Player(id: 'p7', name: 'Azzedine Ounahi', jerseyNumber: 8, position: PlayerRole.cm),
    Player(id: 'p8', name: 'Selim Amallah', jerseyNumber: 15, position: PlayerRole.cm),
    Player(id: 'p9', name: 'Hakim Ziyech', jerseyNumber: 7, position: PlayerRole.rw),
    Player(id: 'p10', name: 'Youssef En-Nesyri', jerseyNumber: 19, position: PlayerRole.st),
    Player(id: 'p11', name: 'Sofiane Boufal', jerseyNumber: 17, position: PlayerRole.lw),
    Player(id: 'p12', name: 'Abde Ezzalzouli', jerseyNumber: 16, position: PlayerRole.lw),
    Player(id: 'p13', name: 'Bilal El Khannouss', jerseyNumber: 14, position: PlayerRole.am),
    Player(id: 'p14', name: 'Jawad El Yamiq', jerseyNumber: 18, position: PlayerRole.cb),
  ];

  Formation _formation = const Formation(
    id: 'empty',
    name: 'Empty',
    schemeId: '4-3-3',
    positions: <PlayerPosition>[],
  );
  String _activeFormationId = 'empty';
  final List<Formation> _savedFormations = <Formation>[];

  final List<OpponentPlayer> _opponentPlayers = <OpponentPlayer>[
    OpponentPlayer(id: 'o1', label: 'O1', x: 0.30, y: 0.22),
    OpponentPlayer(id: 'o2', label: 'O2', x: 0.50, y: 0.28),
    OpponentPlayer(id: 'o3', label: 'O3', x: 0.70, y: 0.22),
    OpponentPlayer(id: 'o4', label: 'O4', x: 0.25, y: 0.44),
    OpponentPlayer(id: 'o5', label: 'O5', x: 0.75, y: 0.44),
  ];

  final List<Training> _trainingSessions = <Training>[
    Training(
      id: 't1',
      title: 'High Press Drill',
      focusArea: 'Pressing',
      date: DateTime(2026, 3, 10),
      description: 'Compact block work with quick recovery runs.',
      durationMinutes: 90,
    ),
    Training(
      id: 't2',
      title: 'Transition Waves',
      focusArea: 'Transitions',
      date: DateTime(2026, 3, 12),
      description: 'Fast attacking transitions from midfield overloads.',
      durationMinutes: 75,
    ),
  ];

  final List<MatchRecord> _matches = <MatchRecord>[];

  bool get isAuthenticated => _isAuthenticated;
  bool get isAuthLoading => _isAuthLoading;
  String? get authError => _authError;
  AppLanguage get language => _language;
  String get coachName => _coachName;
  String get coachEmail => _coachEmail;
  String? get profilePhoto => _profilePhoto;
  List<Player> get players => List<Player>.unmodifiable(_players);
  Formation get formation => _formation;
  String get activeFormationId => _activeFormationId;
  List<Formation> get savedFormations => List<Formation>.unmodifiable(_savedFormations);
  List<OpponentPlayer> get opponentPlayers => List<OpponentPlayer>.unmodifiable(_opponentPlayers);
  List<Training> get trainingSessions => List<Training>.unmodifiable(_trainingSessions);
  List<MatchRecord> get matches => List<MatchRecord>.unmodifiable(_matches);

  MatchRecord? matchById(String matchId) {
    for (final match in _matches) {
      if (match.id == matchId) return match;
    }
    return null;
  }

  Training? trainingById(String trainingId) {
    for (final session in _trainingSessions) {
      if (session.id == trainingId) return session;
    }
    return null;
  }

  void addTraining(Training session) {
    _trainingSessions.add(session);
    notifyListeners();
  }

  void updateTraining(Training updatedSession) {
    final index = _trainingSessions.indexWhere((session) => session.id == updatedSession.id);
    if (index == -1) return;
    _trainingSessions[index] = updatedSession;
    notifyListeners();
  }

  void deleteTraining(String trainingId) {
    _trainingSessions.removeWhere((session) => session.id == trainingId);
    notifyListeners();
  }

  bool addMatch(MatchRecord match) {
    if (!MatchValidation.isValid(match)) return false;
    _matches.add(match.deepCopy());
    notifyListeners();
    return true;
  }

  bool updateMatch(MatchRecord updatedMatch) {
    final index = _matches.indexWhere((match) => match.id == updatedMatch.id);
    if (index == -1 || !MatchValidation.isValid(updatedMatch)) return false;
    _matches[index] = updatedMatch.deepCopy();
    notifyListeners();
    return true;
  }

  void deleteMatch(String matchId) {
    _matches.removeWhere((match) => match.id == matchId);
    notifyListeners();
  }

  Player? matchPlayer(MatchRecord match, String? playerId) {
    return match.playerById(playerId) ?? playerById(playerId);
  }

  List<Player> get benchPlayers {
    final startingIds = _formation.positions.map((position) => position.playerId).whereType<String>().toSet();
    return _players.where((player) => !startingIds.contains(player.id)).toList(growable: false);
  }

  Player? playerById(String? id) {
    for (final player in _players) {
      if (player.id == id) return player;
    }
    return null;
  }

  double _clampCoordinate(double value) => value.clamp(0.0, 1.0).toDouble();

  double _snapCoordinate(double value) {
    final snapped = (_clampCoordinate(value) / _pitchSnapStep).round() * _pitchSnapStep;
    return double.parse(_clampCoordinate(snapped).toStringAsFixed(2));
  }

  void _storeActiveFormation(Formation updatedFormation) {
    final formationWithOpponents = updatedFormation.copyWith(
      opponentPlayers: List<OpponentPlayer>.of(_opponentPlayers),
    );
    final index = _savedFormations.indexWhere((formation) => formation.id == _activeFormationId);
    if (index != -1) {
      _savedFormations[index] = formationWithOpponents;
    }
    _formation = formationWithOpponents;
  }

  Formation? formationById(String formationId) {
    for (final formation in _savedFormations) {
      if (formation.id == formationId) return formation;
    }
    return null;
  }

  void setLanguage(AppLanguage language) {
    if (_language == language) return;
    _language = language;
    notifyListeners();
  }

  void toggleLanguage() {
    setLanguage(_language.opposite);
  }

  /// Attaches the backend session without persisting credentials or tokens in
  /// the local Matches/formation storage.
  Future<void> attachAuth(ApiClient client) async {
    _apiClient = client;
    await _authSubscription?.cancel();
    _authSubscription = client.authStateChanges.listen(_applyAuthUser);
    _isAuthLoading = true;
    _authError = null;
    notifyListeners();

    try {
      _applyAuthUser(await client.me());
    } catch (error) {
      _isAuthenticated = false;
      _authError = authErrorMessage(error);
    } finally {
      _isAuthLoading = false;
      notifyListeners();
    }
  }

  /// Applies a verified backend user to the UI. Kept public so widget tests can
  /// construct an authenticated shell without a network connection.
  void applyAuthenticatedUser(AuthUser user) {
    _applyAuthUser(user);
  }

  void _applyAuthUser(AuthUser? user) {
    _isAuthenticated = user != null;
    _authError = null;
    if (user != null) {
      _coachName = user.name;
      _coachEmail = user.email;
    }
    notifyListeners();
  }

  ApiClient get _requiredApiClient {
    final client = _apiClient;
    if (client == null) {
      throw const AuthApiException(
        'Authentication is not configured. Add SUPABASE_URL and SUPABASE_ANON_KEY.',
      );
    }
    return client;
  }

  Future<void> login(String email, String password) async {
    final user = await _requiredApiClient.login(
      email: email,
      password: password,
    );
    _applyAuthUser(user);
  }

  Future<AuthRegistrationResult> register({
    required String name,
    required String email,
    required String password,
    required String role,
    String? teamId,
  }) async {
    final result = await _requiredApiClient.register(
      name: name,
      email: email,
      password: password,
      role: role,
      teamId: teamId,
    );
    final user = result.user;
    if (user != null) _applyAuthUser(user);
    return result;
  }

  Future<void> logout() async {
    await _requiredApiClient.logout();
    _applyAuthUser(null);
  }

  void updateCoachProfile({required String name, required String email, String? profilePhoto}) {
    _coachName = name;
    _coachEmail = email;
    _profilePhoto = profilePhoto ?? _profilePhoto;
    notifyListeners();
  }

  bool addPlayer(Player player) {
    if (!PlayerValidation.isValid(player, existingPlayers: _players)) {
      return false;
    }
    _players.add(player);
    notifyListeners();
    return true;
  }

  bool updatePlayer(Player updatedPlayer) {
    final index = _players.indexWhere((player) => player.id == updatedPlayer.id);
    if (index == -1 ||
        !PlayerValidation.isValid(
          updatedPlayer,
          existingPlayers: _players,
          editingPlayerId: updatedPlayer.id,
        )) {
      return false;
    }
    _players[index] = updatedPlayer;
    notifyListeners();
    return true;
  }

  void deletePlayer(String playerId) {
    _players.removeWhere((player) => player.id == playerId);
    for (var index = 0; index < _savedFormations.length; index++) {
      _savedFormations[index] = _savedFormations[index].copyWith(
        positions: _savedFormations[index].positions
            .map(
              (position) => position.playerId == playerId ? position.copyWith(playerId: null) : position,
            )
            .toList(growable: false),
      );
    }
    _formation = formationById(_activeFormationId) ?? _formation;
    notifyListeners();
  }

  void activateFormation(String formationId) {
    final selectedFormation = formationById(formationId);
    if (selectedFormation == null || formationId == _activeFormationId) return;

    _activeFormationId = formationId;
    _formation = selectedFormation;
    _opponentPlayers
      ..clear()
      ..addAll(selectedFormation.opponentPlayers);
    notifyListeners();
  }

  void saveCurrentFormationAs(String name) {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) return;

    final savedFormation = _formation.copyWith(
      id: 'saved_${DateTime.now().microsecondsSinceEpoch}',
      name: trimmedName,
      isPreset: false,
      opponentPlayers: List<OpponentPlayer>.of(_opponentPlayers),
    );
    _savedFormations.add(savedFormation);
    _activeFormationId = savedFormation.id;
    _formation = savedFormation;
    notifyListeners();
  }

  void deleteSavedFormation(String formationId) {
    final formation = formationById(formationId);
    if (formation == null) return;

    _savedFormations.removeWhere((item) => item.id == formationId);
    if (_activeFormationId == formationId) {
      if (_savedFormations.isEmpty) {
        _activeFormationId = '';
        _formation = _emptyFormation;
        _opponentPlayers.clear();
      } else {
        _activeFormationId = _savedFormations.first.id;
        _formation = _savedFormations.first;
        _opponentPlayers
          ..clear()
          ..addAll(_formation.opponentPlayers);
      }
    }
    notifyListeners();
  }

  void assignPlayerToPosition({required String playerId, required String positionId}) {
    _storeActiveFormation(_formation.copyWith(
      positions: _formation.positions
          .map((position) {
            if (position.id == positionId) {
              return position.copyWith(playerId: playerId);
            }
            if (position.playerId == playerId && position.id != positionId) {
              return position.copyWith(playerId: null);
            }
            return position;
          })
          .toList(growable: false),
    ));
    notifyListeners();
  }

  void clearPositionAssignment(String positionId) {
    _storeActiveFormation(_formation.copyWith(
      positions: _formation.positions
          .map(
            (position) => position.id == positionId ? position.copyWith(playerId: null) : position,
          )
          .toList(growable: false),
    ));
    notifyListeners();
  }

  void movePosition(String positionId, {required double x, required double y}) {
    _storeActiveFormation(_formation.copyWith(
      positions: _formation.positions
          .map(
            (position) => position.id == positionId
                ? position.copyWith(x: _clampCoordinate(x), y: _clampCoordinate(y))
                : position,
          )
          .toList(growable: false),
    ));
    notifyListeners();
  }

  void snapPosition(String positionId) {
    _storeActiveFormation(_formation.copyWith(
      positions: _formation.positions
          .map(
            (position) => position.id == positionId
                ? position.copyWith(
                    x: _snapCoordinate(position.x),
                    y: _snapCoordinate(position.y),
                  )
                : position,
          )
          .toList(growable: false),
    ));
    notifyListeners();
  }

  void swapPositionAssignments({required String fromPositionId, required String toPositionId}) {
    if (fromPositionId == toPositionId) return;

    final fromPosition = _formation.findPosition(fromPositionId);
    final toPosition = _formation.findPosition(toPositionId);
    if (fromPosition == null || toPosition == null) return;

    _storeActiveFormation(_formation.copyWith(
      positions: _formation.positions
          .map((position) {
            if (position.id == fromPositionId) {
              return position.copyWith(playerId: toPosition.playerId);
            }
            if (position.id == toPositionId) {
              return position.copyWith(playerId: fromPosition.playerId);
            }
            return position;
          })
          .toList(growable: false),
    ));
    notifyListeners();
  }

  void resetFormationLayout() {
    final currentById = <String, PlayerPosition>{
      for (final position in _formation.positions) position.id: position,
    };

    _storeActiveFormation(_formation.copyWith(
      positions: Formation.defaultPositionsForScheme(_formation.schemeId)
          .map((defaultPosition) {
            final current = currentById[defaultPosition.id];
            return defaultPosition.copyWith(
              playerId: current?.playerId,
              instructions: current?.instructions ?? '',
            );
          })
          .toList(growable: false),
    ));
    notifyListeners();
  }

  String addOpponentPlayer() {
    var nextNumber = 1;
    for (final opponent in _opponentPlayers) {
      final value = int.tryParse(opponent.label.replaceFirst('O', ''));
      if (value != null && value >= nextNumber) nextNumber = value + 1;
    }

    final id = 'o${DateTime.now().microsecondsSinceEpoch}';
    final slot = _opponentPlayers.length % 4;
    _opponentPlayers.add(
      OpponentPlayer(
        id: id,
        label: 'O$nextNumber',
        x: 0.22 + (slot * 0.18),
        y: 0.10 + ((_opponentPlayers.length % 3) * 0.10),
      ),
    );
    _storeActiveFormation(_formation);
    notifyListeners();
    return id;
  }

  void moveOpponentPlayer(String opponentId, {required double x, required double y}) {
    final index = _opponentPlayers.indexWhere((opponent) => opponent.id == opponentId);
    if (index == -1) return;
    _opponentPlayers[index] = _opponentPlayers[index].copyWith(
      x: x.clamp(0.0, 1.0).toDouble(),
      y: y.clamp(0.0, 1.0).toDouble(),
    );
    _storeActiveFormation(_formation);
    notifyListeners();
  }

  void removeOpponentPlayer(String opponentId) {
    _opponentPlayers.removeWhere((opponent) => opponent.id == opponentId);
    _storeActiveFormation(_formation);
    notifyListeners();
  }

  void updateInstructions(String positionId, String instructions) {
    _storeActiveFormation(_formation.copyWith(
      positions: _formation.positions
          .map(
            (position) => position.id == positionId
                ? position.copyWith(instructions: instructions)
                : position,
          )
          .toList(growable: false),
    ));
    notifyListeners();
  }
}

class AppStateScope extends InheritedNotifier<TactixAppState> {
  const AppStateScope({super.key, required super.notifier, required super.child});

  static TactixAppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope was not found in the widget tree.');
    return scope!.notifier!;
  }
}