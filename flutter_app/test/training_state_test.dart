import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/core/state/app_state.dart';
import 'package:flutter_application_1/models/training.dart';

void main() {
  group('Tactix training state', () {
    test('adds, updates and deletes a training session', () {
      final state = TactixAppState();
      final initialCount = state.trainingSessions.length;
      final session = Training(
        id: 't3',
        title: 'Possession Game',
        focusArea: 'Possession',
        date: DateTime(2026, 4, 1),
        description: 'Maintain possession under pressure.',
        durationMinutes: 60,
      );

      state.addTraining(session);

      expect(state.trainingSessions, hasLength(initialCount + 1));
      expect(state.trainingById('t3')?.title, 'Possession Game');

      state.updateTraining(
        session.copyWith(title: 'Possession Game Plus', durationMinutes: 75),
      );

      expect(state.trainingById('t3')?.title, 'Possession Game Plus');
      expect(state.trainingById('t3')?.durationMinutes, 75);

      state.deleteTraining('t3');

      expect(state.trainingSessions, hasLength(initialCount));
      expect(state.trainingById('t3'), isNull);
    });

    test('ignores updates and deletions for unknown sessions', () {
      final state = TactixAppState();
      final initialCount = state.trainingSessions.length;
      final unknownSession = state.trainingSessions.first.copyWith(
        id: 'unknown',
        title: 'Unknown session',
      );

      state.updateTraining(unknownSession);
      state.deleteTraining('unknown');

      expect(state.trainingSessions, hasLength(initialCount));
      expect(state.trainingById('unknown'), isNull);
    });
  });
}
