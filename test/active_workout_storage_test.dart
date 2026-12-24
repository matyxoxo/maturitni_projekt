import 'package:flutter_test/flutter_test.dart';

import 'package:alphalift/features/exercises/exercise_repository.dart';
import 'package:alphalift/features/workout/active_workout_provider.dart';
import 'package:alphalift/features/workout/active_workout_storage.dart';

const _bench = Exercise(
  id: 'ex-1',
  name: 'Bench Press',
  exerciseType: 'weight_reps',
  equipment: 'barbell',
  gifUrl: null,
  muscleGroup: 'Chest',
  subMuscleGroup: 'Pectoralis',
);

ActiveWorkout _sample() {
  final entry = WorkoutExercise(_bench, restSeconds: 90)
    ..sets.addAll([
      WorkoutSet(weightKg: 82.5, reps: 8, isCompleted: true),
      WorkoutSet(weightKg: 80, reps: 10, setType: 'warmup'),
    ]);
  return ActiveWorkout(
    startedAt: DateTime.utc(2026, 5, 1, 10, 30),
    exercises: [entry],
  );
}

void main() {
  test('workout survives encode and decode', () {
    final json = ActiveWorkoutStorage.encode('user-1', _sample());
    final restored = ActiveWorkoutStorage.decode('user-1', json)!;

    expect(restored.startedAt.toUtc(), DateTime.utc(2026, 5, 1, 10, 30));
    final entry = restored.exercises.single;
    expect(entry.exercise.name, 'Bench Press');
    expect(entry.restSeconds, 90);
    expect(entry.sets, hasLength(2));
    expect(entry.sets[0].weightKg, 82.5);
    expect(entry.sets[0].reps, 8);
    expect(entry.sets[0].isCompleted, isTrue);
    expect(entry.sets[1].setType, 'warmup');
  });

  test('workout of another user is not restored', () {
    final json = ActiveWorkoutStorage.encode('user-1', _sample());
    expect(ActiveWorkoutStorage.decode('user-2', json), isNull);
  });

  test('workout without exercises is not restored', () {
    final json = ActiveWorkoutStorage.encode(
      'user-1',
      ActiveWorkout(startedAt: DateTime.utc(2026), exercises: []),
    );
    expect(ActiveWorkoutStorage.decode('user-1', json), isNull);
  });
}
