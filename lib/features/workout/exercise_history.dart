import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'records_repository.dart';

// ============================================================
//  Historie jednoho cviku (minule hodnoty + data pro graf)
// ============================================================

/// Hodnoty serie z posledniho treninku daneho cviku.
///
/// Zobrazuji se ve sloupci "previous" a po klepnuti se prenesou do radku.
class PreviousSet {
  const PreviousSet({
    this.weightKg = 0,
    this.reps = 0,
    this.durationSeconds,
    this.distanceMeters,
    this.setType = 'normal',
  });

  factory PreviousSet.fromHistorical(HistoricalSet set) => PreviousSet(
    weightKg: set.rawWeightKg,
    reps: set.reps,
    durationSeconds: set.durationSeconds,
    distanceMeters: set.distanceMeters,
    setType: set.setType,
  );

  final double weightKg;
  final int reps;
  final int? durationSeconds;
  final double? distanceMeters;
  final String setType;

  /// Popisek typu "20kg x10" nebo "45s".
  String get label {
    final parts = <String>[
      if (weightKg > 0) '${_trim(weightKg)}kg',
      if (reps > 0) 'x$reps',
      if ((durationSeconds ?? 0) > 0) '${durationSeconds}s',
      if ((distanceMeters ?? 0) > 0) '${_trim(distanceMeters!)}km',
    ];
    return parts.join(' ');
  }

  static String _trim(double value) =>
      value == value.truncateToDouble() ? '${value.toInt()}' : '$value';
}

/// Metrika, kterou graf pokroku zobrazuje.
enum ProgressMetric {
  weight('Heaviest weight', 'kg'),
  oneRm('One rep max', 'kg'),
  setVolume('Best set volume', 'kg'),
  volume('Session volume', 'kg'),
  reps('Best reps', 'reps');

  const ProgressMetric(this.label, this.unit);

  final String label;
  final String unit;
}

/// Jeden trenink, ve kterem uzivatel cvik delal.
class ExerciseSession {
  const ExerciseSession({
    required this.workoutId,
    required this.date,
    required this.sets,
  });

  final String workoutId;
  final DateTime date;

  /// Vsechny vyplnene serie v poradi, v jakem se cvicily.
  final List<HistoricalSet> sets;

  Iterable<HistoricalSet> get _eligible => sets.where((s) => s.isEligible);

  /// Nejtezsi serie (bez rozcvicky).
  double get maxWeightKg =>
      _eligible.fold(0.0, (best, s) => s.weightKg > best ? s.weightKg : best);

  /// Soucet vaha x opakovani pres pracovni serie.
  double get volumeKg => _eligible.fold(0.0, (sum, s) => sum + s.volumeKg);

  /// Nejvetsi objem jedne serie (vaha x opakovani).
  double get bestSetVolumeKg =>
      _eligible.fold(0.0, (best, s) => s.volumeKg > best ? s.volumeKg : best);

  /// Nejlepsi odhad maxima na jedno opakovani (jen serie s vahou).
  double get bestOneRmKg => _eligible
      .where((s) => s.weightKg > 0)
      .fold(0.0, (best, s) => s.oneRmKg > best ? s.oneRmKg : best);

  /// Nejvic opakovani v jedne serii.
  int get bestReps =>
      _eligible.fold(0, (best, s) => s.reps > best ? s.reps : best);

  bool get hasWeight => _eligible.any((s) => s.weightKg > 0);

  /// Hodnota pro graf; `null`, kdyz ji trenink nema (napr. 1RM u kliku).
  double? valueFor(ProgressMetric metric) {
    final value = switch (metric) {
      ProgressMetric.oneRm => bestOneRmKg,
      ProgressMetric.weight => maxWeightKg,
      ProgressMetric.setVolume => bestSetVolumeKg,
      ProgressMetric.volume => volumeKg,
      ProgressMetric.reps => bestReps.toDouble(),
    };
    return value > 0 ? value : null;
  }
}

/// Seskupi historii po cvicich a treninkach, od nejstarsiho po nejnovejsi.
///
/// Stejny cvik pridany do treninku vickrat se slouci do jedne session.
/// Treninky bez jedine vyplnene hodnoty se vynechaji.
Map<String, List<ExerciseSession>> groupExerciseSessions(
  Iterable<HistoricalSet> history,
) {
  final byKey = <String, Map<String, List<HistoricalSet>>>{};
  final dates = <String, DateTime>{};

  for (final set in history) {
    if (!set.hasValues) continue;
    byKey
        .putIfAbsent(set.exerciseKey, () => {})
        .putIfAbsent(set.workoutId, () => [])
        .add(set);
    dates[set.workoutId] = set.workoutDate;
  }

  return {
    for (final entry in byKey.entries)
      entry.key:
          [
            for (final workout in entry.value.entries)
              ExerciseSession(
                workoutId: workout.key,
                date: dates[workout.key]!,
                sets: [...workout.value]
                  ..sort((a, b) {
                    final byCard = a.cardIndex.compareTo(b.cardIndex);
                    return byCard != 0
                        ? byCard
                        : a.setNumber.compareTo(b.setNumber);
                  }),
              ),
          ]..sort((a, b) {
            final byDate = a.date.compareTo(b.date);
            return byDate != 0 ? byDate : a.workoutId.compareTo(b.workoutId);
          }),
  };
}

/// Minule serie kazdeho cviku: klic cviku -> cislo serie (od 1) -> hodnoty.
Map<String, Map<int, PreviousSet>> lastSessionSets(
  Map<String, List<ExerciseSession>> sessions,
) {
  return {
    for (final entry in sessions.entries)
      if (entry.value.isNotEmpty)
        entry.key: {
          for (var i = 0; i < entry.value.last.sets.length; i++)
            i + 1: PreviousSet.fromHistorical(entry.value.last.sets[i]),
        },
  };
}

/// Metriky, ktere dava smysl u cviku vykreslit.
List<ProgressMetric> availableMetrics(List<ExerciseSession> sessions) {
  if (sessions.any((s) => s.hasWeight)) {
    return const [
      ProgressMetric.weight,
      ProgressMetric.oneRm,
      ProgressMetric.setVolume,
      ProgressMetric.volume,
    ];
  }
  if (sessions.any((s) => s.bestReps > 0)) return const [ProgressMetric.reps];
  return const [];
}

/// Body grafu: jen treninky, ktere maji hodnotu dane metriky.
List<ProgressPoint> progressPoints(
  List<ExerciseSession> sessions,
  ProgressMetric metric,
) {
  return [
    for (final session in sessions)
      if (session.valueFor(metric) case final value?)
        ProgressPoint(date: session.date, value: value),
  ];
}

/// Osobni rekord: hodnota a den, kdy padl.
class PersonalRecord {
  const PersonalRecord({required this.value, required this.date});

  final double value;
  final DateTime date;
}

/// Osobni rekordy cviku pres celou historii. `null` = rekord nema smysl
/// (napr. vaha u kliku).
class PersonalRecords {
  const PersonalRecords({
    this.heaviestWeight,
    this.bestOneRm,
    this.bestSetVolume,
    this.bestSessionVolume,
    this.bestReps,
  });

  factory PersonalRecords.from(List<ExerciseSession> sessions) {
    PersonalRecord? best(ProgressMetric metric) {
      PersonalRecord? result;
      for (final session in sessions) {
        final value = session.valueFor(metric);
        // `>` (ne `>=`): pri shode zustava den, kdy rekord padl poprve.
        if (value != null && (result == null || value > result.value)) {
          result = PersonalRecord(value: value, date: session.date);
        }
      }
      return result;
    }

    return PersonalRecords(
      heaviestWeight: best(ProgressMetric.weight),
      bestOneRm: best(ProgressMetric.oneRm),
      bestSetVolume: best(ProgressMetric.setVolume),
      bestSessionVolume: best(ProgressMetric.volume),
      bestReps: best(ProgressMetric.reps),
    );
  }

  final PersonalRecord? heaviestWeight;
  final PersonalRecord? bestOneRm;
  final PersonalRecord? bestSetVolume;
  final PersonalRecord? bestSessionVolume;
  final PersonalRecord? bestReps;
}

class ProgressPoint {
  const ProgressPoint({required this.date, required this.value});

  final DateTime date;
  final double value;
}

// ============================================================
//  Providery
// ============================================================

/// Historie vsech cviku prihlaseneho uzivatele po treninkach.
///
/// Odvozeno od [userRecordSetsProvider], takze se obnovi spolu s nim
/// po ulozeni, uprave nebo smazani treninku.
final exerciseSessionsProvider =
    FutureProvider<Map<String, List<ExerciseSession>>>((ref) async {
      final userId = ref.watch(currentUserIdProvider);
      if (userId == null) return const <String, List<ExerciseSession>>{};
      final history = await ref.watch(userRecordSetsProvider(userId).future);
      return groupExerciseSessions(history);
    });

/// Hodnoty z posledniho treninku kazdeho cviku (sloupec "previous").
final previousSetsProvider = FutureProvider<Map<String, Map<int, PreviousSet>>>(
  (ref) async {
    final sessions = await ref.watch(exerciseSessionsProvider.future);
    return lastSessionSets(sessions);
  },
);
