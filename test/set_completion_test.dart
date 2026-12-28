import 'package:alphalift/features/workout/active_workout_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('missingSetFields', () {
    test('weight x reps needs both', () {
      expect(missingSetFields('weight_reps', WorkoutSet()), ['weight', 'reps']);
      expect(missingSetFields('weight_reps', WorkoutSet(weightKg: 50)), [
        'reps',
      ]);
      expect(missingSetFields('weight_reps', WorkoutSet(reps: 5)), ['weight']);
      expect(
        missingSetFields('weight_reps', WorkoutSet(weightKg: 50, reps: 5)),
        isEmpty,
      );
    });

    test('bodyweight, weighted and assisted need only reps', () {
      for (final type in [
        'bodyweight_reps',
        'weighted_bodyweight',
        'assisted_bodyweight',
      ]) {
        expect(missingSetFields(type, WorkoutSet()), ['reps']);
        expect(missingSetFields(type, WorkoutSet(reps: 10)), isEmpty);
      }
    });

    test('duration and distance exercises', () {
      expect(missingSetFields('duration', WorkoutSet()), ['time']);
      expect(
        missingSetFields('duration', WorkoutSet(durationSeconds: 30)),
        isEmpty,
      );
      expect(
        missingSetFields('distance_duration', WorkoutSet(durationSeconds: 30)),
        ['distance'],
      );
      expect(
        missingSetFields(
          'distance_duration',
          WorkoutSet(durationSeconds: 30, distanceMeters: 1),
        ),
        isEmpty,
      );
    });
  });
}
