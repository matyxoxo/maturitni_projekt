import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../exercises/exercise_repository.dart';
import 'active_workout_provider.dart';

/// Ukladani rozpracovaneho workoutu do telefonu, aby preziil zavreni
/// aplikace (i kdyz ji system zabije).
///
/// Uklada se jen jeden workout a patri konkretnimu uzivateli – po
/// prihlaseni jineho uctu se nenacte.
class ActiveWorkoutStorage {
  const ActiveWorkoutStorage._();

  static const _key = 'active_workout_v1';

  static Future<void> save(String userId, ActiveWorkout workout) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(encode(userId, workout)));
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  /// Vrati ulozeny workout daneho uzivatele, jinak `null`.
  static Future<ActiveWorkout?> load(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    try {
      return decode(userId, jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      // Poskozena nebo stara data – radsi zahodit nez spadnout.
      await prefs.remove(_key);
      return null;
    }
  }

  static Map<String, dynamic> encode(String userId, ActiveWorkout workout) => {
    'userId': userId,
    'startedAt': workout.startedAt.toUtc().toIso8601String(),
    'exercises': [
      for (final entry in workout.exercises)
        {
          'exercise': {
            'id': entry.exercise.id,
            'name': entry.exercise.name,
            'exerciseType': entry.exercise.exerciseType,
            'equipment': entry.exercise.equipment,
            'gifUrl': entry.exercise.gifUrl,
            'muscleGroup': entry.exercise.muscleGroup,
            'subMuscleGroup': entry.exercise.subMuscleGroup,
          },
          'restSeconds': entry.restSeconds,
          'sets': [
            for (final set in entry.sets)
              {
                'weightKg': set.weightKg,
                'reps': set.reps,
                'durationSeconds': set.durationSeconds,
                'distanceMeters': set.distanceMeters,
                'setType': set.setType,
                'isCompleted': set.isCompleted,
              },
          ],
        },
    ],
  };

  /// Vrati `null`, pokud workout patri jinemu uzivateli nebo je prazdny.
  static ActiveWorkout? decode(String userId, Map<String, dynamic> json) {
    if (json['userId'] != userId) return null;
    final exercises = <WorkoutExercise>[];
    for (final item in json['exercises'] as List<dynamic>) {
      final map = item as Map<String, dynamic>;
      final ex = map['exercise'] as Map<String, dynamic>;
      final entry = WorkoutExercise(
        Exercise(
          id: ex['id'] as String,
          name: ex['name'] as String,
          exerciseType: ex['exerciseType'] as String,
          equipment: ex['equipment'] as String?,
          gifUrl: ex['gifUrl'] as String?,
          muscleGroup: ex['muscleGroup'] as String,
          subMuscleGroup: ex['subMuscleGroup'] as String,
        ),
        restSeconds: map['restSeconds'] as int,
      );
      for (final s in map['sets'] as List<dynamic>) {
        final set = s as Map<String, dynamic>;
        entry.sets.add(
          WorkoutSet(
            weightKg: (set['weightKg'] as num?)?.toDouble(),
            reps: set['reps'] as int,
            durationSeconds: set['durationSeconds'] as int?,
            distanceMeters: (set['distanceMeters'] as num?)?.toDouble(),
            setType: set['setType'] as String,
            isCompleted: set['isCompleted'] as bool,
          ),
        );
      }
      exercises.add(entry);
    }
    if (exercises.isEmpty) return null;
    return ActiveWorkout(
      startedAt: DateTime.parse(json['startedAt'] as String).toLocal(),
      exercises: exercises,
    );
  }
}
