import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/l10n/app_localizations.dart';
import 'package:flutter_application_1/core/state/app_state.dart';
import 'package:flutter_application_1/features/players/add_player_screen.dart';
import 'package:flutter_application_1/features/players/edit_player_screen.dart';
import 'package:flutter_application_1/features/players/player_card.dart';
import 'package:flutter_application_1/models/player.dart';

class PlayersScreen extends StatelessWidget {
  const PlayersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Squad management'.tr(context),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: () async {
                final player = await Navigator.of(context).push<Player>(
                  MaterialPageRoute(
                    builder: (_) => AddPlayerScreen(
                      existingPlayers: state.players,
                    ),
                  ),
                );
                if (player != null) state.addPlayer(player);
              },
              icon: const Icon(Icons.person_add_alt_1),
              label: Text('Add Player'.tr(context)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView.separated(
            itemCount: state.players.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final player = state.players[index];
              return PlayerCard(
                player: player,
                onEdit: () async {
                  final updated = await Navigator.of(context).push<Player>(
                    MaterialPageRoute(
                      builder: (_) => EditPlayerScreen(
                        player: player,
                        existingPlayers: state.players,
                      ),
                    ),
                  );
                  if (updated != null) state.updatePlayer(updated);
                },
                onDelete: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: Text('Delete player'.tr(dialogContext)),
                      content: Text(
                        'Remove {name} from the squad?'.tr(
                          dialogContext,
                          <String, String>{'name': player.name},
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(dialogContext, false),
                          child: Text('Cancel'.tr(dialogContext)),
                        ),
                        FilledButton(
                          onPressed: () =>
                              Navigator.pop(dialogContext, true),
                          child: Text('Delete'.tr(dialogContext)),
                        ),
                      ],
                    ),
                  );
                  if (confirmed ?? false) state.deletePlayer(player.id);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
