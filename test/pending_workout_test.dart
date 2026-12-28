import 'dart:async';
import 'dart:io';

import 'package:alphalift/features/exercises/exercise_repository.dart';
import 'package:alphalift/features/workout/active_workout_provider.dart';
import 'package:alphalift/features/workout/pending_workout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _bench = Exercise(
  id: 'ex-1',
  name: 'Bench Press',
  exerciseType: 'weight_reps',
  equipment: 'Barbell',
  gifUrl: null,
  muscleGroup: 'Chest',
  subMuscleGroup: 'Middle Chest',
);

PendingWorkout _workout({String id = 'w1', String userId = 'u1'}) {
  final entry = WorkoutExercise(_bench)
    ..sets.addAll([
      WorkoutSet(weightKg: 60, reps: 8, isCompleted: true),
      WorkoutSet(), // prazdna serie se neuklada
      WorkoutSet(weightKg: 62.5, reps: 6, setType: 'failure'),
    ]);
  final pending = PendingWorkout.fromActive(
    userId: userId,
    workout: ActiveWorkout(
      startedAt: DateTime.utc(2026, 1, 5, 10),
      exercises: [entry],
    ),
    title: 'Push',
    durationSeconds: 3600,
    startedAt: DateTime.utc(2026, 1, 5, 10),
  );
  return PendingWorkout(
    id: id,
    userId: pending.userId,
    title: pending.title,
    durationSeconds: pending.durationSeconds,
    startedAt: pending.startedAt,
    exercises: pending.exercises,
  );
}

void main() {
  test('newUuid creates unique RFC 4122 v4 ids', () {
    final pattern = RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
    );
    final ids = {for (var i = 0; i < 200; i++) newUuid()};
    expect(ids, hasLength(200));
    expect(ids.every(pattern.hasMatch), isTrue);
  });

  test('fromActive drops blank sets and renumbers the rest', () {
    final sets = _workout().exercises.single.sets;
    expect(sets.map((s) => s.setNumber), [1, 2]);
    expect(sets.map((s) => s.weightKg), [60, 62.5]);
    expect(sets.last.setType, 'failure');
    expect(sets.map((s) => s.id).toSet(), hasLength(2));
  });

  test('survives a JSON round trip', () {
    final original = _workout();
    final copy = PendingWorkout.fromJson(original.toJson());

    expect(copy.id, original.id);
    expect(copy.title, 'Push');
    expect(copy.startedAt, original.startedAt);
    expect(copy.exercises.single.exerciseId, 'ex-1');
    expect(copy.exercises.single.id, original.exercises.single.id);
    expect(
      copy.exercises.single.sets.map((s) => s.id),
      original.exercises.single.sets.map((s) => s.id),
    );
  });

  group('isConnectionError', () {
    test('network failures are retried later', () {
      expect(isConnectionError(const SocketException('no route')), isTrue);
      expect(isConnectionError(TimeoutException('slow')), isTrue);
      expect(
        isConnectionError(const PostgrestException(message: 'x', code: '503')),
        isTrue,
      );
    });

    test('server rejections are not', () {
      expect(
        isConnectionError(
          const PostgrestException(message: 'violates', code: '23503'),
        ),
        isFalse,
      );
      expect(isConnectionError(StateError('bug')), isFalse);
    });
  });

  group('PendingWorkoutStorage', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('keeps each user queue separate', () async {
      await PendingWorkoutStorage.add(_workout(id: 'a', userId: 'u1'));
      await PendingWorkoutStorage.add(_workout(id: 'b', userId: 'u2'));

      expect((await PendingWorkoutStorage.load('u1')).map((w) => w.id), ['a']);
      expect((await PendingWorkoutStorage.load('u2')).map((w) => w.id), ['b']);
    });

    test('adding the same workout twice does not duplicate it', () async {
      final workout = _workout();
      await PendingWorkoutStorage.add(workout);
      await PendingWorkoutStorage.add(workout);
      expect(await PendingWorkoutStorage.load('u1'), hasLength(1));
    });

    test('remove deletes only the uploaded workout', () async {
      await PendingWorkoutStorage.add(_workout(id: 'a'));
      await PendingWorkoutStorage.add(_workout(id: 'b'));
      await PendingWorkoutStorage.remove('a');
      expect((await PendingWorkoutStorage.load('u1')).map((w) => w.id), ['b']);
    });

    test('corrupted data is discarded instead of crashing', () async {
      SharedPreferences.setMockInitialValues({
        'pending_workouts_v1': 'not json',
      });
      expect(await PendingWorkoutStorage.load('u1'), isEmpty);
    });
  });
}
