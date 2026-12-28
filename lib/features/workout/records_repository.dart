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
  oneRm('1RM'),
  reps('Reps');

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
    this.cardIndex = 0,
    double? rawWeightKg,
    this.durationSeconds,
    this.distanceMeters,
  }) : rawWeightKg = rawWeightKg ?? weightKg;

  final String workoutId;
  final DateTime workoutDate;

  /// Nazev cviku bez diakritiky a mezer – viz [exerciseRecordKey].
  final String exerciseKey;
  final int setNumber;
  final double weightKg;
  final int reps;
  final String setType;
  final bool isCompleted;

  /// Poradi karty cviku ve workoutu (kdyz je stejny cvik pridany vickrat).
  final int cardIndex;

  /// Vaha tak, jak byla zadana. U asistovanych cviku se [weightKg] pro
  /// rekordy nuluje, ale pro zobrazeni minule hodnoty je potreba puvodni cislo.
  final double rawWeightKg;

  final int? durationSeconds;
  final double? distanceMeters;

  /// Serie, ve ktere je vyplnena aspon jedna hodnota.
  bool get hasValues =>
      rawWeightKg > 0 ||
      reps > 0 ||
      (durationSeconds ?? 0) > 0 ||
      (distanceMeters ?? 0) > 0;

  /// Serie, ktera se vubec pocita do rekodu.
  ///
  /// Zahrati a prazdne serie rekordy nedelaji. Serie bez vahy (kliky, shyby)
  /// se pocitaji jako rekord v opakovanich. U ulozeneho workoutu bereme
  /// i serie, u kterych uzivatel nezaskrtl "hotovo" – hodnoty v DB znamena,
  /// ze je skutecne odcvicil.
  bool get isEligible => setType != 'warmup' && reps > 0;

  double get volumeKg => weightKg * reps;
  double get oneRmKg => epleyOneRm(weightKg, reps);
}

/// Nejlepsi hodnoty cviku z historie (jen serie, ktere se pocitaji).
///
/// Serie s vahou plni [weightKg], [volumeKg] a [oneRmKg], serie bez vahy
/// plni [reps].
class ExerciseBests {
  const ExerciseBests({
    this.weightKg = 0,
    this.volumeKg = 0,
    this.oneRmKg = 0,
    this.reps = 0,
  });

  final double weightKg;
  final double volumeKg;
  final double oneRmKg;
  final int reps;

  static const empty = ExerciseBests();

  /// Nejlepsi hodnoty po zapocteni dalsi serie.
  ExerciseBests including({required double weightKg, required int reps}) {
    if (weightKg > 0) {
      return ExerciseBests(
        weightKg: math.max(this.weightKg, weightKg),
        volumeKg: math.max(volumeKg, weightKg * reps),
        oneRmKg: math.max(oneRmKg, epleyOneRm(weightKg, reps)),
        reps: this.reps,
      );
    }
    return ExerciseBests(
      weightKg: this.weightKg,
      volumeKg: volumeKg,
      oneRmKg: oneRmKg,
      reps: math.max(this.reps, reps),
    );
  }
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

/// Vaha, ktera se pocita do rekordu.
///
/// U asistovanych cviku (pas, stroj) je zadana vaha pomoc, ne zatez – vetsi
/// cislo je snazsi. Proto se vaha ignoruje a cvik soutezi jen v opakovanich.
double recordWeightFor(String exerciseType, double weightKg) =>
    exerciseType == 'assisted_bodyweight' ? 0 : weightKg;

/// Odhad maxima na jeden opakovani (Epleyho vzorec).
double epleyOneRm(double weightKg, int reps) => weightKg * (1 + reps / 30);

/// Jedna serie pro vypocet rekordu.
class RecordCandidate {
  const RecordCandidate({
    required this.weightKg,
    required this.reps,
    required this.setType,
    this.counts = true,
  });

  final double weightKg;
  final int reps;
  final String setType;

  /// `false` u serie, ktera jeste neni hotova (v aktivnim workoutu).
  final bool counts;

  bool get isEligible => counts && setType != 'warmup' && reps > 0;
}

/// Rekordy serii jednoho cviku v poradi, v jakem se cvicily.
///
/// Prvni absolvovani cviku ([bests] == null) nema zadne rekordy. Jinak se
/// kazda serie porovna s historii **a se vsemi predchozimi seriemi stejneho
/// workoutu** – druha serie musi prekonat i tu prvni, nejen minuly trenink.
/// Vraci rekordy pro kazdou serii ([records]) a nejlepsi hodnoty po poslednim
/// setu ([bests]), aby sel vysledek prenest na dalsi karty stejneho cviku.
({List<List<RecordType>> records, ExerciseBests? bests}) recordsForExerciseSets(
  List<RecordCandidate> sets,
  ExerciseBests? bests,
) {
  if (bests == null) {
    return (records: [for (final _ in sets) const <RecordType>[]], bests: null);
  }

  var running = bests;
  final records = <List<RecordType>>[];

  for (final set in sets) {
    if (!set.isEligible) {
      records.add(const <RecordType>[]);
      continue;
    }

    if (set.weightKg > 0) {
      records.add(<RecordType>[
        if (set.weightKg > running.weightKg) RecordType.weight,
        if (set.weightKg * set.reps > running.volumeKg) RecordType.volume,
        if (epleyOneRm(set.weightKg, set.reps) > running.oneRmKg)
          RecordType.oneRm,
      ]);
    } else {
      records.add(<RecordType>[if (set.reps > running.reps) RecordType.reps]);
    }
    running = running.including(weightKg: set.weightKg, reps: set.reps);
  }

  return (records: records, bests: running);
}

/// Spocita nejlepsi hodnoty pro kazdy cvik z historickych serii.
Map<String, ExerciseBests> buildExerciseBests(Iterable<HistoricalSet> history) {
  final bests = <String, ExerciseBests>{};
  for (final set in history) {
    if (!set.isEligible) continue;
    final current = bests[set.exerciseKey] ?? ExerciseBests.empty;
    bests[set.exerciseKey] = current.including(
      weightKg: set.weightKg,
      reps: set.reps,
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
          (set.workoutDate.isBefore(detail.createdAt) ||
              // Stejny cas jako zobrazeny workout: stejne razeni jako v
              // computeRecordCounts (podle id), aby se pocty shodovaly.
              (set.workoutDate.isAtSameMomentAs(detail.createdAt) &&
                  set.workoutId.compareTo(detail.workoutId) < 0)),
    ),
  );

  var total = 0;
  final byExercise = <int, Map<int, List<RecordType>>>{};

  for (var i = 0; i < detail.exercises.length; i++) {
    final exercise = detail.exercises[i];
    final key = exerciseRecordKey(exercise.name);

    final run = recordsForExerciseSets([
      for (final set in exercise.sets)
        RecordCandidate(
          weightKg: recordWeightFor(exercise.exerciseType, set.weightKg ?? 0),
          reps: set.repsCount ?? 0,
          setType: set.setType,
        ),
    ], bests[key]);

    // Pokud je stejny cvik ve workoutu vickrat, dalsi karta navazuje.
    final finalBests = run.bests;
    if (finalBests != null) bests[key] = finalBests;

    final bySet = <int, List<RecordType>>{};
    for (var s = 0; s < exercise.sets.length; s++) {
      final records = run.records[s];
      if (records.isEmpty) continue;
      bySet[exercise.sets[s].setNumber] = records;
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
    final byExercise = <String, List<HistoricalSet>>{};
    for (final set in byWorkout[workoutId]!) {
      byExercise.putIfAbsent(set.exerciseKey, () => []).add(set);
    }

    var count = 0;
    for (final entry in byExercise.entries) {
      final sets = [...entry.value]
        ..sort((a, b) {
          final byCard = a.cardIndex.compareTo(b.cardIndex);
          return byCard != 0 ? byCard : a.setNumber.compareTo(b.setNumber);
        });
      final run = recordsForExerciseSets([
        for (final set in sets)
          RecordCandidate(
            weightKg: set.weightKg,
            reps: set.reps,
            setType: set.setType,
          ),
      ], bests[entry.key]);
      for (final records in run.records) {
        count += records.length;
      }

      // Cvik, ktery uzivatel dela poprve, jeste nema co porovnavat – ale od
      // ted uz ma historii.
      var updated = bests[entry.key];
      for (final set in sets) {
        if (!set.isEligible) continue;
        updated = (updated ?? ExerciseBests.empty).including(
          weightKg: set.weightKg,
          reps: set.reps,
        );
      }
      if (updated != null) bests[entry.key] = updated;
    }
    counts[workoutId] = count;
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
                exercises (exercise_name, exercise_type),
                workout_sets (
                  set_number, weight_kg, reps_count, set_type, is_completed,
                  duration_seconds, distance_meters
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

          var cardIndex = -1;
          for (final exerciseRow
              in (workout['workout_exercises'] as List<dynamic>? ?? [])
                  .cast<Map<String, dynamic>>()) {
            cardIndex++;
            final exercise = exerciseRow['exercises'] as Map<String, dynamic>?;
            final name = exercise?['exercise_name'] as String?;
            if (name == null || name.isEmpty) continue;
            final exerciseKey = exerciseRecordKey(name);
            final exerciseType =
                exercise?['exercise_type'] as String? ?? 'weight_reps';

            for (final set
                in (exerciseRow['workout_sets'] as List<dynamic>? ?? [])
                    .cast<Map<String, dynamic>>()) {
              sets.add(
                HistoricalSet(
                  workoutId: workoutId,
                  workoutDate: workoutDate,
                  exerciseKey: exerciseKey,
                  setNumber: set['set_number'] as int? ?? 1,
                  weightKg: recordWeightFor(
                    exerciseType,
                    (set['weight_kg'] as num?)?.toDouble() ?? 0,
                  ),
                  rawWeightKg: (set['weight_kg'] as num?)?.toDouble() ?? 0,
                  durationSeconds: set['duration_seconds'] as int?,
                  distanceMeters: (set['distance_meters'] as num?)?.toDouble(),
                  reps: set['reps_count'] as int? ?? 0,
                  setType: set['set_type'] as String? ?? 'normal',
                  isCompleted: set['is_completed'] as bool? ?? false,
                  cardIndex: cardIndex,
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
