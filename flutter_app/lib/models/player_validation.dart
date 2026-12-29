import 'package:flutter_application_1/models/player.dart';

class PlayerValidation {
  const PlayerValidation._();

  static const int minimumJerseyNumber = 1;
  static const int maximumJerseyNumber = 99;

  static String? nameError(String name) {
    return name.trim().isEmpty ? 'Player name cannot be blank.' : null;
  }

  static String? jerseyNumberError(
    String value, {
    List<Player> existingPlayers = const <Player>[],
    String? editingPlayerId,
  }) {
    final number = int.tryParse(value.trim());
    if (number == null ||
        number < minimumJerseyNumber ||
        number > maximumJerseyNumber) {
      return 'Enter a jersey number from 1 to 99.';
    }

    final duplicate = existingPlayers.any(
      (player) => player.id != editingPlayerId && player.jerseyNumber == number,
    );
    return duplicate ? 'This jersey number is already in use.' : null;
  }

  static bool isValid(
    Player player, {
    List<Player> existingPlayers = const <Player>[],
    String? editingPlayerId,
  }) {
    final validName = nameError(player.name) == null;
    final validNumber = jerseyNumberError(
      player.jerseyNumber.toString(),
      existingPlayers: existingPlayers,
      editingPlayerId: editingPlayerId,
    ) == null;
    return validName && validNumber;
  }
}
