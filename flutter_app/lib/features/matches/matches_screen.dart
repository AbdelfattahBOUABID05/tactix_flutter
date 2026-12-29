import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/state/app_state.dart';
import 'package:flutter_application_1/features/matches/match_form_screen.dart';
import 'package:flutter_application_1/models/match.dart';

class MatchesScreen extends StatelessWidget {
  const MatchesScreen({super.key});

  Future<void> _openForm(BuildContext context, {MatchRecord? match}) async {
    final appState = AppStateScope.of(context);
    final savedMatch = await Navigator.of(context).push<MatchRecord>(
      MaterialPageRoute<MatchRecord>(
        builder: (_) => MatchFormScreen(match: match),
      ),
    );
    if (savedMatch == null) return;

    if (match == null) {
      appState.addMatch(savedMatch);
    } else {
      appState.updateMatch(savedMatch);
    }
  }

  Future<void> _deleteMatch(BuildContext context, MatchRecord match) async {
    final appState = AppStateScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete match'),
        content: Text('Delete the match against ${match.opponent}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) appState.deleteMatch(match.id);
  }

  String _scorersLabel(TactixAppState appState, MatchRecord match) {
    if (match.scorerPlayerIds.isEmpty) return 'No scorers';
    final names = match.scorerPlayerIds.map((playerId) {
      final player = appState.matchPlayer(match, playerId);
      if (player == null) return 'Unknown player';
      return '${player.name} ${player.numberLabel}';
    });
    return names.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final matches = appState.matches;

    return Scaffold(
      appBar: AppBar(title: const Text('Matches')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [
                  Text(
                    'Matches',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  FilledButton.icon(
                    onPressed: () => _openForm(context),
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text('Add Match'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: matches.isEmpty
                    ? const Center(child: Text('No matches yet'))
                    : ListView.separated(
                        itemCount: matches.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final match = matches[index];
                          return Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              match.opponent,
                                              style: Theme.of(
                                                context,
                                              ).textTheme.titleMedium,
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '${match.dateLabel} • ${match.venue.label}',
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Edit match',
                                        onPressed: () =>
                                            _openForm(context, match: match),
                                        icon: const Icon(Icons.edit_outlined),
                                      ),
                                      IconButton(
                                        tooltip: 'Delete match',
                                        onPressed: () =>
                                            _deleteMatch(context, match),
                                        icon: const Icon(Icons.delete_outline),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text('Result: ${match.resultLabel}'),
                                  Text(
                                    'Formation: ${match.formationSnapshot.name}',
                                  ),
                                  Text(
                                    'Scorers: ${_scorersLabel(appState, match)}',
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
