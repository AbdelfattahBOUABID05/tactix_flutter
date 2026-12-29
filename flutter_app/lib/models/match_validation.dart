import 'package:flutter_application_1/models/match.dart';

class MatchValidation {
  const MatchValidation._();

  static String? opponentError(String value) {
    return value.trim().isEmpty ? 'Opponent name cannot be blank.' : null;
  }

  static String? scoreError(int? value) {
    return value == null || value < 0 ? 'Score cannot be negative.' : null;
  }

  static bool isValid(MatchRecord match) {
    if (opponentError(match.opponent) != null) return false;
    if (scoreError(match.teamGoals) != null) return false;
    if (scoreError(match.opponentGoals) != null) return false;
    return match.scorerPlayerIds.toSet().length == match.scorerPlayerIds.length;
  }
}
