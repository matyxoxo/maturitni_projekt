import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/exercise_types.dart';
import '../../core/theme.dart';
import '../../core/widgets/exercise_thumbnail.dart';
import '../exercises/exercise_repository.dart';
import 'active_workout_provider.dart';
import 'records_repository.dart';
import 'records_widgets.dart';
import 'rest_timer_widgets.dart';
import 'set_input_row.dart';
import 'set_table_header.dart';

/// Karta jednoho cviku v aktivnim workoutu.
///
/// Obsahuje nazev cviku, gif, tabulku serii a tlacitko "Add set".
class ExerciseCard extends ConsumerWidget {
  const ExerciseCard({super.key, required this.exerciseIndex});

  final int exerciseIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workout = ref.watch(activeWorkoutProvider);
    final entry = workout.exercises[exerciseIndex];
    final previous = ref.watch(previousWorkoutSetsProvider).value;
    final bests =
        ref.watch(exerciseBestsProvider).value ??
        const <String, ExerciseBests>{};
    final controller = ref.read(activeWorkoutProvider.notifier);

    // Rekordy se pocitaji jen pro dokoncene serie. Kazda se porovna s ulozenou
    // historii i s drivejsimi seriemi tohoto workoutu.
    final exerciseBests = bests[exerciseRecordKey(entry.exercise.name)];
    List<List<RecordType>> recordsFor({int? completeIndex}) {
      return recordsForExerciseSets([
        for (var i = 0; i < entry.sets.length; i++)
          RecordCandidate(
            weightKg: recordWeightFor(
              entry.exercise.exerciseType,
              entry.sets[i].weightKg ?? 0,
            ),
            reps: entry.sets[i].reps,
            setType: entry.sets[i].setType,
            counts: entry.sets[i].isCompleted || i == completeIndex,
          ),
      ], exerciseBests).records;
    }

    final allRecords = recordsFor();
    final recordsBySet = <int, List<RecordType>>{
      for (var i = 0; i < allRecords.length; i++)
        if (allRecords[i].isNotEmpty) i: allRecords[i],
    };

    return WorkoutExerciseCard(
      exercise: entry.exercise,
      sets: entry.sets,
      recordsBySet: recordsBySet,
      previousLabels: previous?[entry.exercise.id] ?? const {},
      onAddSet: () => controller.addSet(exerciseIndex),
      onRemoveExercise: () => controller.removeExercise(exerciseIndex),
      onSetChanged: (setIndex, set) => controller.updateSet(
        exerciseIndex,
        setIndex,
        weightKg: set.weightKg,
        reps: set.reps,
        durationSeconds: set.durationSeconds,
        distanceMeters: set.distanceMeters,
      ),
      onSetTypeChanged: (setIndex, setType) =>
          controller.setSetType(exerciseIndex, setIndex, setType),
      onRemoveSet: (setIndex) => controller.removeSet(exerciseIndex, setIndex),
      onToggleComplete: (setIndex) {
        // Oznameni jen pri dokonceni serie, ne pri odskrtnuti zpet.
        final wasCompleted = entry.sets[setIndex].isCompleted;
        final newRecords = wasCompleted
            ? const <RecordType>[]
            : recordsFor(completeIndex: setIndex)[setIndex];
        controller.toggleSetComplete(exerciseIndex, setIndex);
        if (newRecords.isNotEmpty) {
          showRecordBanner(
            context,
            exerciseName: entry.exercise.name,
            records: newRecords,
          );
        }
      },
      restTimer: ExerciseRestTimer(
        exerciseIndex: exerciseIndex,
        restSeconds: entry.restSeconds,
        onChanged: (seconds) =>
            controller.setExerciseRestSeconds(exerciseIndex, seconds),
      ),
    );
  }
}

/// Karta cviku nezavisla na provideru – pouziva ji aktivni workout
/// i editace ulozeneho workoutu.
class WorkoutExerciseCard extends StatelessWidget {
  const WorkoutExerciseCard({
    super.key,
    required this.exercise,
    required this.sets,
    required this.onAddSet,
    required this.onRemoveExercise,
    required this.onSetChanged,
    required this.onSetTypeChanged,
    required this.onRemoveSet,
    required this.onToggleComplete,
    this.restTimer,
    this.previousLabels = const {},
    this.recordsBySet = const {},
    this.showPrevious = true,
    this.margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  });

  final Exercise exercise;
  final List<WorkoutSet> sets;
  final VoidCallback onAddSet;
  final VoidCallback onRemoveExercise;
  final void Function(int setIndex, WorkoutSet set) onSetChanged;
  final void Function(int setIndex, String setType) onSetTypeChanged;
  final void Function(int setIndex) onRemoveSet;
  final void Function(int setIndex) onToggleComplete;

  /// Volitelny radek s odpocinkovym casovacem pod hlavickou cviku.
  ///
  /// V aktivnim workoutu sem patri [ExerciseRestTimer], pri editaci
  /// ulozeneho workoutu zustava `null`.
  final Widget? restTimer;

  /// setNumber -> popisek minule hodnoty (napr. "20kg x 10").
  final Map<int, String> previousLabels;

  /// Index serie -> rekordy, ktere serie zalomila.
  final Map<int, List<RecordType>> recordsBySet;

  final bool showPrevious;
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    final config = configForExerciseType(exercise.exerciseType);

    return Card(
      margin: margin,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ExerciseThumbnail(gifUrl: exercise.gifUrl, size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        exercise.muscleGroup,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: onRemoveExercise,
                ),
              ],
            ),
            if (restTimer != null) ...[const SizedBox(height: 8), restTimer!],
            const Divider(),
            SetTableHeader(config: config, showPrevious: showPrevious),
            for (var s = 0; s < sets.length; s++)
              SetInputRow(
                key: ObjectKey(sets[s]),
                set: sets[s],
                setNumber: s + 1,
                config: config,
                previousLabel: previousLabels[s + 1] ?? '',
                showPrevious: showPrevious,
                records: recordsBySet[s] ?? const <RecordType>[],
                onChanged: () => onSetChanged(s, sets[s]),
                onSetTypeChanged: (setType) => onSetTypeChanged(s, setType),
                onRemoveSet: () => onRemoveSet(s),
                onToggleComplete: () => onToggleComplete(s),
              ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onAddSet,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add set'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
