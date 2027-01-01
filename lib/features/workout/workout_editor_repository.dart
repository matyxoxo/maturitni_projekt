import '../../core/errors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'active_workout_provider.dart';

/// Ulozi upraveny ulozeny workout.
///
/// Aktualizuje radek v `workouts`, smaze puvodni cviky (serie se smazou
/// kaskadove) a vlozi cviky i serie znovu. Vraci null pri uspechu, jinak
/// chybovou hlasku.
Future<String?> saveWorkoutEdits({
  required String workoutId,
  required String title,
  required int durationSeconds,
  required DateTime startedAt,
  required List<WorkoutExercise> exercises,
}) async {
  final client = Supabase.instance.client;
  if (client.auth.currentUser?.id == null) return 'Not signed in.';
  if (exercises.isEmpty) return 'Add at least one exercise.';

  final createdIds = <String>[];
  try {
    // Stare cviky si jen zapamatujeme – smazou se az po uspesnem vlozeni
    // novych, aby chyba uprostred nezanechala prazdny workout.
    final oldRows = await client
        .from('workout_exercises')
        .select('workout_exercise_id')
        .eq('workout_id', workoutId);
    final oldIds = [
      for (final row in oldRows) row['workout_exercise_id'] as String,
    ];

    // Vsechny cviky se vlozi jednim dotazem, vsechny serie dalsim.
    final insertedRows = await client
        .from('workout_exercises')
        .insert([
          for (var i = 0; i < exercises.length; i++)
            {
              'workout_id': workoutId,
              'exercise_id': exercises[i].exercise.id,
              'order_index': i,
            },
        ])
        .select('workout_exercise_id, order_index');
    final idByIndex = <int, String>{
      for (final row in insertedRows)
        row['order_index'] as int: row['workout_exercise_id'] as String,
    };
    createdIds.addAll(idByIndex.values);

    final setRows = <Map<String, Object?>>[];
    for (var i = 0; i < exercises.length; i++) {
      final sets = exercises[i].sets.where((set) => !set.isBlank).toList();
      for (var s = 0; s < sets.length; s++) {
        final set = sets[s];
        setRows.add({
          'workout_exercise_id': idByIndex[i],
          'set_number': s + 1,
          'weight_kg': set.weightKg,
          'reps_count': set.reps > 0 ? set.reps : null,
          'duration_seconds': set.durationSeconds,
          'distance_meters': set.distanceMeters,
          'set_type': set.setType,
          'is_completed': set.isCompleted,
        });
      }
    }
    if (setRows.isNotEmpty) {
      await client.from('workout_sets').insert(setRows);
    }

    if (oldIds.isNotEmpty) {
      await client
          .from('workout_exercises')
          .delete()
          .inFilter('workout_exercise_id', oldIds);
    }

    await client
        .from('workouts')
        .update({
          'workout_title': title,
          'duration_seconds': durationSeconds,
          // Datum a cas, kdy workout zacal.
          'created_at': startedAt.toUtc().toIso8601String(),
        })
        .eq('workout_id', workoutId);
    return null;
  } on PostgrestException catch (e) {
    await _removeCreated(client, createdIds);
    return failureMessage(e, 'Could not save the workout.');
  } catch (e) {
    await _removeCreated(client, createdIds);
    return failureMessage(e, 'Could not save the workout.');
  }
}

/// Pri selhani smaze nove vlozene cviky; puvodni data zustavaji nedotcena.
Future<void> _removeCreated(SupabaseClient client, List<String> ids) async {
  if (ids.isEmpty) return;
  try {
    await client
        .from('workout_exercises')
        .delete()
        .inFilter('workout_exercise_id', ids);
  } catch (_) {
    // Puvodni chyba je dulezitejsi.
  }
}
