import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../home/home_repository.dart';
import '../rank/rank_standards.dart';

// ============================================================
//  Osobni rekordy (weight / volume / 1RM)
// ============================================================

/// ID prihlaseneho uzivatele.
///
/// Drzi se v provideru, aby se v testech dal prekryt bez inicializace
/// Supabase. Auth controller ho pri zmene uctu invaliduje.
final currentUserIdProvider = Provider<String?>(
  (ref) => Supabase.instance.client.auth.currentUser?.id,
);

/// Druh osobniho rekordu, ktery muze serie zalomit.
enum RecordType {
  weight('Weight'),
  volume('Volume'),
  oneRm('1RM');

  const RecordType(this.label);

  /// Popisek zobrazeny u medaile.
  final String label;
}

/// Jeden historicky set nacteny z DB (pro porovnani s aktualnim workoutem).
class HistoricalSet {
  const HistoricalSet({
    required this.workoutId,
    required this.workoutDate,
    required this.exerciseKey,
    required this.setNumber,
    required this.weightKg,
    required this.reps,
    required this.setType,
    required this.isCompleted,
  });

  final String workoutId;
  final DateTime workoutDate;

  /// Nazev cviku bez diakritiky a mezer – viz [exerciseRecordKey].
  final String exerciseKey;
  final int setNumber;
  final double weightKg;
  final int reps;
  final String setType;
  final bool isCompleted;

  /// Serie, ktera se vubec pocita do rekodu.
  ///
  /// Zahrati a prazdne serie rekordy nedelaji. U ulozeneho workoutu bereme
  /// i serie, u kterych uzivatel nezaskrtl "hotovo" – hodnoty v DB znamena,
  /// ze je skutecne odcvicil.
  bool get isEligible => setType != 'warmup' && weightKg > 0 && reps > 0;

  double get volumeKg => weightKg * reps;
  double get oneRmKg => epleyOneRm(weightKg, reps);
}

/// Nejlepsi hodnoty cviku z historie (jen serie, ktere se pocitaji).
class ExerciseBests {
  const ExerciseBests({this.weightKg = 0, this.volumeKg = 0, this.oneRmKg = 0});

  final double weightKg;
  final double volumeKg;
  final double oneRmKg;

  static const empty = ExerciseBests();
}

/// Rekordy jednoho workoutu pro detail historie.
class WorkoutRecords {
  const WorkoutRecords({
    required this.totalCount,
    required this.byExerciseIndex,
  });

  /// Soucet vsech udelenych rekodu (jedna serie muze mit az 3).
  final int totalCount;

  /// Index cviku v detailu -> cislo serie -> udelene rekordy.
  final Map<int, Map<int, List<RecordType>>> byExerciseIndex;

  static const empty = WorkoutRecords(totalCount: 0, byExerciseIndex: {});

  List<RecordType> forSet(int exerciseIndex, int setNumber) =>
      byExerciseIndex[exerciseIndex]?[setNumber] ?? const <RecordType>[];
}

/// Klic cviku pro seskupeni historie.
///
/// Seskupujeme podle nazvu, ne podle ID – v katalogu jsou duplicitni cviky
/// se stejnym jmenem a historie se tim nerozdeli.
String exerciseRecordKey(String name) => rankExerciseKey(name);

/// Odhad maxima na jeden opakovani (Epleyho vzorec).
double epleyOneRm(double weightKg, int reps) => weightKg * (1 + reps / 30);

/// Vrati rekordy, ktere serie [weightKg] x [reps] zalomila oproti [bests].
///
/// Prvni absolvovani cviku (zadna historie) nic nevrati. Porovnava se
/// vyhradne s historii, nikdy se seriemi ve stejnem workoutu.
List<RecordType> recordsForSet({
  required double weightKg,
  required int reps,
  required String setType,
  required bool isCompleted,
  ExerciseBests? bests,
  bool requireCompleted = true,
}) {
  if (requireCompleted && !isCompleted) {
    return const <RecordType>[];
  }
  if (setType == 'warmup' || weightKg <= 0 || reps <= 0) {
    return const <RecordType>[];
  }
  if (bests == null) return const <RecordType>[];

  final volume = weightKg * reps;
  final oneRm = epleyOneRm(weightKg, reps);

  return <RecordType>[
    if (weightKg > bests.weightKg) RecordType.weight,
    if (volume > bests.volumeKg) RecordType.volume,
    if (oneRm > bests.oneRmKg) RecordType.oneRm,
  ];
}

/// Spocita nejlepsi hodnoty pro kazdy cvik z historickych serii.
Map<String, ExerciseBests> buildExerciseBests(Iterable<HistoricalSet> history) {
  final bests = <String, ExerciseBests>{};
  for (final set in history) {
    if (!set.isEligible) continue;
    final current = bests[set.exerciseKey] ?? ExerciseBests.empty;
    bests[set.exerciseKey] = ExerciseBests(
      weightKg: math.max(current.weightKg, set.weightKg),
      volumeKg: math.max(current.volumeKg, set.volumeKg),
      oneRmKg: math.max(current.oneRmKg, set.oneRmKg),
    );
  }
  return bests;
}

/// Vypocita rekordy pro jeden ulozeny workout.
///
/// Zakladem je historie pouze z drivejsich workoutu – aktualni workout
/// a pozdejsi workouty se ignoruji, aby se serie neporovnavaly samy se sebou.
WorkoutRecords computeWorkoutRecords({
  required WorkoutDetail detail,
  required List<HistoricalSet> history,
}) {
  final bests = buildExerciseBests(
    history.where(
      (set) =>
          set.workoutId != detail.workoutId &&
          set.workoutDate.isBefore(detail.createdAt),
    ),
  );

  var total = 0;
  final byExercise = <int, Map<int, List<RecordType>>>{};

  for (var i = 0; i < detail.exercises.length; i++) {
    final exercise = detail.exercises[i];
    final exerciseBests = bests[exerciseRecordKey(exercise.name)];
    final bySet = <int, List<RecordType>>{};

    for (final set in exercise.sets) {
      final records = recordsForSet(
        weightKg: set.weightKg ?? 0,
        reps: set.repsCount ?? 0,
        setType: set.setType,
        isCompleted: set.isCompleted,
        bests: exerciseBests,
        requireCompleted: false,
      );
      if (records.isEmpty) continue;
      bySet[set.setNumber] = records;
      total += records.length;
    }

    if (bySet.isNotEmpty) byExercise[i] = bySet;
  }

  return WorkoutRecords(totalCount: total, byExerciseIndex: byExercise);
}

/// Spocita pocet rekodu pro kazdy workout v historii.
///
/// Workouty se zpracovavaji chronologicky, takze kazdy dalsi vidi pouze
/// vysledky tech predchozich. Vraci mapu workoutId -> pocet rekodu.
Map<String, int> computeRecordCounts(List<HistoricalSet> history) {
  final byWorkout = <String, List<HistoricalSet>>{};
  for (final set in history) {
    byWorkout.putIfAbsent(set.workoutId, () => []).add(set);
  }

  final workoutIds = byWorkout.keys.toList()
    ..sort((a, b) {
      final firstA = byWorkout[a]!.first;
      final firstB = byWorkout[b]!.first;
      final byDate = firstA.workoutDate.compareTo(firstB.workoutDate);
      return byDate != 0 ? byDate : a.compareTo(b);
    });

  final bests = <String, ExerciseBests>{};
  final counts = <String, int>{};

  for (final workoutId in workoutIds) {
    final sets = byWorkout[workoutId]!;
    var count = 0;

    for (final set in sets) {
      if (!set.isEligible) continue;
      final records = recordsForSet(
        weightKg: set.weightKg,
        reps: set.reps,
        setType: set.setType,
        isCompleted: set.isCompleted,
        bests: bests[set.exerciseKey],
        requireCompleted: false,
      );
      count += records.length;
    }
    counts[workoutId] = count;

    // Az po zpracovani celeho workoutu – serie ve stejnem workoutu se
    // navzajem neporovnavaji.
    for (final set in sets) {
      if (!set.isEligible) continue;
      final current = bests[set.exerciseKey] ?? ExerciseBests.empty;
      bests[set.exerciseKey] = ExerciseBests(
        weightKg: math.max(current.weightKg, set.weightKg),
        volumeKg: math.max(current.volumeKg, set.volumeKg),
        oneRmKg: math.max(current.oneRmKg, set.oneRmKg),
      );
    }
  }

  return counts;
}

// ============================================================
//  Nacitani historie
// ============================================================

/// Vsechny serie uzivatele se jmeny cviku (razeno od nejstarsiho).
///
/// Nacita se po strankach stejne jako ranky, aby se dala porovnat i dlouha
/// historie. Provider se po ulozeni/uprave/smazani workoutu invaliduje.
final userRecordSetsProvider =
    FutureProvider.family<List<HistoricalSet>, String>((ref, userId) async {
      final client = Supabase.instance.client;
      final sets = <HistoricalSet>[];
      const pageSize = 200;
      var from = 0;

      while (true) {
        final batch = await client
            .from('workouts')
            .select('''
              workout_id, created_at,
              workout_exercises (
                exercises (exercise_name),
                workout_sets (
                  set_number, weight_kg, reps_count, set_type, is_completed
                )
              )
            ''')
            .eq('user_id', userId)
            .order('created_at', ascending: true)
            .order('workout_id')
            .range(from, from + pageSize - 1);

        for (final workout in batch) {
          final workoutId = workout['workout_id'] as String;
          final workoutDate = DateTime.parse(workout['created_at'] as String);

          for (final exerciseRow
              in (workout['workout_exercises'] as List<dynamic>? ?? [])
                  .cast<Map<String, dynamic>>()) {
            final exercise = exerciseRow['exercises'] as Map<String, dynamic>?;
            final name = exercise?['exercise_name'] as String?;
            if (name == null || name.isEmpty) continue;
            final exerciseKey = exerciseRecordKey(name);

            for (final set
                in (exerciseRow['workout_sets'] as List<dynamic>? ?? [])
                    .cast<Map<String, dynamic>>()) {
              sets.add(
                HistoricalSet(
                  workoutId: workoutId,
                  workoutDate: workoutDate,
                  exerciseKey: exerciseKey,
                  setNumber: set['set_number'] as int? ?? 1,
                  weightKg: (set['weight_kg'] as num?)?.toDouble() ?? 0,
                  reps: set['reps_count'] as int? ?? 0,
                  setType: set['set_type'] as String? ?? 'normal',
                  isCompleted: set['is_completed'] as bool? ?? false,
                ),
              );
            }
          }
        }

        if (batch.length < pageSize) break;
        from += pageSize;
      }

      return sets;
    });

/// Nejlepsi hodnoty cviku z cele ulozene historie prihlaseneho uzivatele.
///
/// Pouziva se v probihajicim workoutu: kazda dokoncena serie se porovna
/// s tim, co uzivatel kdy predtim zvedl.
final exerciseBestsProvider = FutureProvider<Map<String, ExerciseBests>>((
  ref,
) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return const <String, ExerciseBests>{};
  final history = await ref.watch(userRecordSetsProvider(userId).future);
  return buildExerciseBests(history);
});

/// Pocet osobních rekordu pro kazdy vlastni workout.
///
/// Pouziva se na kartach v historii/feedu vedle casu a objemu.
final myWorkoutRecordCountsProvider = FutureProvider<Map<String, int>>((
  ref,
) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return const <String, int>{};
  final history = await ref.watch(userRecordSetsProvider(userId).future);
  return computeRecordCounts(history);
});
