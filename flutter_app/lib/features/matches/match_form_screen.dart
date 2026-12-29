import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/state/app_state.dart';
import 'package:flutter_application_1/models/formation.dart';
import 'package:flutter_application_1/models/match.dart';
import 'package:flutter_application_1/models/match_validation.dart';
import 'package:flutter_application_1/models/player.dart';
import 'package:flutter_application_1/widgets/custom_button.dart';

class MatchFormScreen extends StatefulWidget {
  const MatchFormScreen({super.key, this.match});

  final MatchRecord? match;

  @override
  State<MatchFormScreen> createState() => _MatchFormScreenState();
}

class _MatchFormScreenState extends State<MatchFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _opponentController;
  late final TextEditingController _teamGoalsController;
  late final TextEditingController _opponentGoalsController;
  late final TextEditingController _dateController;
  late DateTime _selectedDate;
  late MatchVenue _venue;
  late String _selectedFormationId;
  late Set<String> _selectedScorerIds;
  var _formationInitialized = false;

  @override
  void initState() {
    super.initState();
    final match = widget.match;
    _selectedDate = match?.date ?? DateTime.now();
    _venue = match?.venue ?? MatchVenue.home;
    _opponentController = TextEditingController(text: match?.opponent);
    _teamGoalsController = TextEditingController(
      text: '${match?.teamGoals ?? 0}',
    );
    _opponentGoalsController = TextEditingController(
      text: '${match?.opponentGoals ?? 0}',
    );
    _dateController = TextEditingController(text: _formatDate(_selectedDate));
    _selectedScorerIds = Set<String>.of(
      match?.scorerPlayerIds ?? const <String>[],
    );
    _selectedFormationId = match?.formationSnapshot.id ?? '';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_formationInitialized) return;
    final appState = AppStateScope.of(context);
    if (widget.match == null && appState.savedFormations.isNotEmpty) {
      _selectedFormationId = appState.savedFormations.first.id;
    }
    _formationInitialized = true;
  }

  @override
  void dispose() {
    _opponentController.dispose();
    _teamGoalsController.dispose();
    _opponentGoalsController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  static String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  static String? _scoreValidator(String? value) {
    return MatchValidation.scoreError(int.tryParse(value?.trim() ?? ''));
  }

  Future<void> _pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (!mounted || pickedDate == null) return;
    setState(() {
      _selectedDate = pickedDate;
      _dateController.text = _formatDate(pickedDate);
    });
  }

  Formation? _selectedSavedFormation(TactixAppState appState) {
    for (final formation in appState.savedFormations) {
      if (formation.id == _selectedFormationId) return formation;
    }
    return null;
  }

  List<DropdownMenuItem<String>> _formationItems(TactixAppState appState) {
    final items = <DropdownMenuItem<String>>[];
    final ids = <String>{};
    for (final formation in appState.savedFormations) {
      if (!ids.add(formation.id)) continue;
      items.add(
        DropdownMenuItem<String>(
          value: formation.id,
          child: Text(formation.name),
        ),
      );
    }

    final snapshot = widget.match?.formationSnapshot;
    if (snapshot != null && ids.add(snapshot.id)) {
      items.add(
        DropdownMenuItem<String>(
          value: snapshot.id,
          child: Text('${snapshot.name} (match copy)'),
        ),
      );
    }
    if (!ids.contains(_selectedFormationId)) {
      items.add(
        DropdownMenuItem<String>(
          value: _selectedFormationId,
          child: Text(
            _selectedFormationId.isEmpty
                ? 'No saved formation'
                : 'Selected formation',
          ),
        ),
      );
    }
    if (items.isEmpty) {
      items.add(
        const DropdownMenuItem<String>(
          value: '',
          child: Text('No saved formation'),
        ),
      );
    }
    return items;
  }

  List<Player> _availablePlayers(TactixAppState appState) {
    final playersById = <String, Player>{};
    final existing = widget.match;
    if (existing != null) {
      for (final player in existing.squadSnapshot) {
        playersById[player.id] = player;
      }
    }
    for (final player in appState.players) {
      playersById.putIfAbsent(player.id, () => player);
    }
    return playersById.values.toList(growable: false);
  }

  Formation _formationForSave(TactixAppState appState) {
    final existing = widget.match;
    if (existing != null &&
        _selectedFormationId == existing.formationSnapshot.id) {
      return existing.formationSnapshot.deepCopy();
    }
    final selected = _selectedSavedFormation(appState);
    return selected?.deepCopy() ?? emptyMatchFormation.deepCopy();
  }

  List<Player> _squadForSave(TactixAppState appState) {
    final existing = widget.match;
    if (existing != null &&
        _selectedFormationId == existing.formationSnapshot.id) {
      return existing.squadSnapshot
          .map((player) => player.copyWith())
          .toList(growable: false);
    }

    final playersById = <String, Player>{};
    if (existing != null) {
      for (final player in existing.squadSnapshot) {
        playersById[player.id] = player;
      }
    }
    for (final player in appState.players) {
      playersById[player.id] = player;
    }
    return playersById.values
        .map((player) => player.copyWith())
        .toList(growable: false);
  }

  void _save() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final appState = AppStateScope.of(context);
    final match = MatchRecord(
      id: widget.match?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      opponent: _opponentController.text.trim(),
      date: _selectedDate,
      venue: _venue,
      teamGoals: int.parse(_teamGoalsController.text.trim()),
      opponentGoals: int.parse(_opponentGoalsController.text.trim()),
      scorerPlayerIds: _selectedScorerIds.toList(growable: false),
      formationSnapshot: _formationForSave(appState),
      squadSnapshot: _squadForSave(appState),
    );
    if (!MatchValidation.isValid(match)) return;
    Navigator.of(context).pop(match);
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final isEditing = widget.match != null;
    final availablePlayers = _availablePlayers(appState);

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Match' : 'Add Match')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _opponentController,
                      decoration: const InputDecoration(labelText: 'Opponent'),
                      validator: (value) =>
                          MatchValidation.opponentError(value ?? ''),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _dateController,
                      readOnly: true,
                      onTap: _pickDate,
                      decoration: const InputDecoration(
                        labelText: 'Date',
                        suffixIcon: Icon(Icons.calendar_today_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<MatchVenue>(
                      initialValue: _venue,
                      decoration: const InputDecoration(labelText: 'Venue'),
                      items: MatchVenue.values
                          .map(
                            (venue) => DropdownMenuItem<MatchVenue>(
                              value: venue,
                              child: Text(venue.label),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (value) =>
                          setState(() => _venue = value ?? MatchVenue.home),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedFormationId,
                      decoration: const InputDecoration(
                        labelText: 'Saved formation',
                      ),
                      items: _formationItems(appState),
                      onChanged: (value) =>
                          setState(() => _selectedFormationId = value ?? ''),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'The selected formation is copied into this match.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Result (after match)',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _teamGoalsController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Tactix goals',
                            ),
                            validator: _scoreValidator,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _opponentGoalsController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Opponent goals',
                            ),
                            validator: _scoreValidator,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Scorers (your players)',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    if (availablePlayers.isEmpty)
                      const Text('No players available'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final player in availablePlayers)
                          FilterChip(
                            label: Text('${player.name} ${player.numberLabel}'),
                            selected: _selectedScorerIds.contains(player.id),
                            onSelected: (selected) {
                              setState(() {
                                if (selected) {
                                  _selectedScorerIds.add(player.id);
                                } else {
                                  _selectedScorerIds.remove(player.id);
                                }
                              });
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    CustomButton(
                      label: isEditing ? 'Update Match' : 'Save Match',
                      icon: isEditing ? Icons.save_outlined : Icons.add_task,
                      onPressed: _save,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
