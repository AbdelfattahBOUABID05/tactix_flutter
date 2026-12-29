import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/l10n/app_localizations.dart';
import 'package:flutter_application_1/core/state/app_state.dart';
import 'package:flutter_application_1/features/matches/match_form_screen.dart';
import 'package:flutter_application_1/models/match.dart';
import 'package:flutter_application_1/widgets/language_switch_button.dart';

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
        title: Text('Delete match'.tr(dialogContext)),
        content: Text(
          'Delete the match against {opponent}?'.tr(
            dialogContext,
            <String, String>{'opponent': match.opponent},
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text('Cancel'.tr(dialogContext)),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text('Delete'.tr(dialogContext)),
          ),
        ],
      ),
    );
    if (confirmed ?? false) appState.deleteMatch(match.id);
  }

  String _scorersLabel(
    BuildContext context,
    TactixAppState appState,
    MatchRecord match,
  ) {
    if (match.scorerPlayerIds.isEmpty) return 'No scorers'.tr(context);
    final names = match.scorerPlayerIds.map((playerId) {
      final player = appState.matchPlayer(match, playerId);
      if (player == null) return 'Unknown player'.tr(context);
      return '${player.name} ${player.numberLabel}';
    });
    return names.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final matches = appState.matches;

    return Scaffold(
      appBar: AppBar(
        title: Text('Matches'.tr(context)),
        actions: const <Widget>[LanguageSwitchButton()],
      ),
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
                    'Matches'.tr(context),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  FilledButton.icon(
                    onPressed: () => _openForm(context),
                    icon: const Icon(Icons.add_circle_outline),
                    label: Text('Add Match'.tr(context)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: matches.isEmpty
                    ? Center(child: Text('No matches yet'.tr(context)))
                    : ListView.separated(
                        itemCount: matches.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 10),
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
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium,
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '${match.dateLabel} • ${match.venue.label.tr(context)}',
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Edit match'.tr(context),
                                        onPressed: () =>
                                            _openForm(context, match: match),
                                        icon: const Icon(Icons.edit_outlined),
                                      ),
                                      IconButton(
                                        tooltip: 'Delete match'.tr(context),
                                        onPressed: () =>
                                            _deleteMatch(context, match),
                                        icon: const Icon(Icons.delete_outline),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Result: {result}'.tr(
                                      context,
                                      <String, String>{
                                        'result': match.resultLabel,
                                      },
                                    ),
                                  ),
                                  Text(
                                    'Formation: {name}'.tr(
                                      context,
                                      <String, String>{
                                        'name':
                                            match.formationSnapshot.name.tr(
                                              context,
                                            ),
                                      },
                                    ),
                                  ),
                                  Text(
                                    'Scorers: {names}'.tr(
                                      context,
                                      <String, String>{
                                        'names': _scorersLabel(
                                          context,
                                          appState,
                                          match,
                                        ),
                                      },
                                    ),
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
