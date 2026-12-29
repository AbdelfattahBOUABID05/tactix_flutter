import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/l10n/app_localizations.dart';
import 'package:flutter_application_1/core/state/app_state.dart';
import 'package:flutter_application_1/features/training/training_form_screen.dart';
import 'package:flutter_application_1/models/training.dart';

class TrainingScreen extends StatelessWidget {
  const TrainingScreen({super.key});

  Future<void> _createSession(BuildContext context) async {
    final state = AppStateScope.of(context);
    final session = await Navigator.of(context).push<Training>(
      MaterialPageRoute<Training>(
        builder: (context) => const TrainingFormScreen(),
      ),
    );
    if (session != null) state.addTraining(session);
  }

  Future<void> _editSession(BuildContext context, Training session) async {
    final state = AppStateScope.of(context);
    final updatedSession = await Navigator.of(context).push<Training>(
      MaterialPageRoute<Training>(
        builder: (context) => TrainingFormScreen(session: session),
      ),
    );
    if (updatedSession != null) state.updateTraining(updatedSession);
  }

  Future<void> _deleteSession(BuildContext context, Training session) async {
    final state = AppStateScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete training session'.tr(dialogContext)),
        content: Text(
          'Delete “{title}”? This action cannot be undone.'.tr(
            dialogContext,
            <String, String>{'title': session.title.tr(dialogContext)},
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
    if (confirmed ?? false) state.deleteTraining(session.id);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final sessions = state.trainingSessions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            Text(
              'Training sessions'.tr(context),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            FilledButton.icon(
              onPressed: () => _createSession(context),
              icon: const Icon(Icons.add_task),
              label: Text('Create Session'.tr(context)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: sessions.isEmpty
              ? Center(child: Text('No training sessions yet'.tr(context)))
              : ListView.separated(
                  itemCount: sessions.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final session = sessions[index];
                    final details = '{focus} • {date} • {duration} min'.tr(
                      context,
                      <String, String>{
                        'focus': session.focusArea.tr(context),
                        'date': session.scheduleLabel,
                        'duration': '${session.durationMinutes}',
                      },
                    );
                    return Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.fitness_center_outlined),
                        ),
                        title: Text(session.title.tr(context)),
                        subtitle: Text(
                          session.description.isEmpty
                              ? details
                              : '$details\n${session.description.tr(context)}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Edit session'.tr(context),
                              onPressed: () => _editSession(context, session),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                            IconButton(
                              tooltip: 'Delete session'.tr(context),
                              onPressed: () => _deleteSession(context, session),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
