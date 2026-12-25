import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../rank/rank_engine.dart';

/// Osy pavučiny ve směru hodinových ručiček od vrcholu nahoře.
const List<String> kMuscleChartGroups = [
  'Chest',
  'Shoulders',
  'Arms',
  'Abs',
  'Legs',
  'Back',
];

/// Období, které graf porovnává s předchozím stejně dlouhým obdobím.
enum MuscleChartPeriod {
  month('Last month', 30),
  threeMonths('Last 3 months', 90),
  year('Last year', 365);

  const MuscleChartPeriod(this.label, this.days);

  final String label;
  final int days;
}

/// Souhrn jednoho období.
class PeriodStats {
  const PeriodStats({
    this.workouts = 0,
    this.durationSeconds = 0,
    this.volumeKg = 0,
    this.sets = 0,
    this.setsByGroup = const {},
  });

  final int workouts;
  final int durationSeconds;
  final double volumeKg;
  final int sets;

  /// Počet sérií podle svalové skupiny (jen skupiny z [kMuscleChartGroups]).
  final Map<String, int> setsByGroup;

  int setsFor(String group) => setsByGroup[group] ?? 0;
}

class MuscleChartData {
  const MuscleChartData({required this.current, required this.previous});

  final PeriodStats current;
  final PeriodStats previous;

  bool get isEmpty => current.sets == 0 && previous.sets == 0;
}

/// Jedna série v tréninku (zjednodušeně pro graf).
class ChartSet {
  const ChartSet({required this.group, required this.volumeKg});

  /// Zobrazovaná skupina (např. `Arms`), `null` u cviků bez skupiny.
  final String? group;
  final double volumeKg;
}

class ChartWorkout {
  const ChartWorkout({
    required this.date,
    required this.durationSeconds,
    required this.sets,
  });

  final DateTime date;
  final int durationSeconds;
  final List<ChartSet> sets;
}

/// Spočítá souhrn aktuálního a předchozího období.
///
/// Aktuální období jsou posledních `period.days` dní, předchozí je stejně
/// dlouhý úsek těsně před ním. Čistá funkce – bez Supabase a UI.
MuscleChartData buildMuscleChart({
  required List<ChartWorkout> workouts,
  required MuscleChartPeriod period,
  required DateTime now,
}) {
  final length = Duration(days: period.days);
  final currentStart = now.subtract(length);
  final previousStart = currentStart.subtract(length);

  final current = _Accumulator();
  final previous = _Accumulator();

  for (final workout in workouts) {
    if (workout.date.isAfter(now)) continue;
    if (workout.date.isAfter(currentStart)) {
      current.add(workout);
    } else if (workout.date.isAfter(previousStart)) {
      previous.add(workout);
    }
  }
  return MuscleChartData(
    current: current.toStats(),
    previous: previous.toStats(),
  );
}

class _Accumulator {
  int workouts = 0;
  int durationSeconds = 0;
  double volumeKg = 0;
  int sets = 0;
  final setsByGroup = <String, int>{};

  void add(ChartWorkout workout) {
    workouts++;
    durationSeconds += workout.durationSeconds;
    for (final set in workout.sets) {
      sets++;
      volumeKg += set.volumeKg;
      final group = set.group;
      if (group != null && kMuscleChartGroups.contains(group)) {
        setsByGroup[group] = (setsByGroup[group] ?? 0) + 1;
      }
    }
  }

  PeriodStats toStats() => PeriodStats(
    workouts: workouts,
    durationSeconds: durationSeconds,
    volumeKg: volumeKg,
    sets: sets,
    setsByGroup: Map.unmodifiable(setsByGroup),
  );
}

/// Načte tréninky přihlášeného uživatele za dvě období a spočítá graf.
final muscleChartProvider = FutureProvider.autoDispose
    .family<MuscleChartData, MuscleChartPeriod>((ref, period) async {
      final client = Supabase.instance.client;
      final userId = client.auth.currentUser?.id;
      if (userId == null) {
        return const MuscleChartData(
          current: PeriodStats(),
          previous: PeriodStats(),
        );
      }

      final now = DateTime.now();
      final since = now.subtract(Duration(days: period.days * 2));

      final rows = <Map<String, dynamic>>[];
      const pageSize = 200;
      var from = 0;
      while (true) {
        final batch = await client
            .from('workouts')
            .select('''
              workout_id, created_at, duration_seconds,
              workout_exercises (
                exercises (
                  sub_muscle_groups (muscle_groups (muscle_group_name))
                ),
                workout_sets (weight_kg, reps_count, set_type)
              )
            ''')
            .eq('user_id', userId)
            .gte('created_at', since.toUtc().toIso8601String())
            .order('created_at', ascending: false)
            .order('workout_id')
            .range(from, from + pageSize - 1);
        rows.addAll(batch);
        if (batch.length < pageSize) break;
        from += pageSize;
      }

      return buildMuscleChart(
        workouts: rows.map(parseChartWorkout).toList(),
        period: period,
        now: now,
      );
    });

/// Převede řádek z databáze na [ChartWorkout]. Zahřívací série se do grafu
/// ani do objemu nepočítají.
ChartWorkout parseChartWorkout(Map<String, dynamic> row) {
  final sets = <ChartSet>[];
  for (final exerciseRow
      in (row['workout_exercises'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>()) {
    final exercise = exerciseRow['exercises'] as Map<String, dynamic>?;
    final sub = exercise?['sub_muscle_groups'] as Map<String, dynamic>?;
    final dbGroup =
        (sub?['muscle_groups'] as Map<String, dynamic>?)?['muscle_group_name']
            as String?;
    final group = dbGroup == null ? null : rankDisplayGroup(dbGroup);

    for (final set
        in (exerciseRow['workout_sets'] as List<dynamic>? ?? [])
            .cast<Map<String, dynamic>>()) {
      if (set['set_type'] == 'warmup') continue;
      final reps = set['reps_count'] as int? ?? 0;
      final weight = (set['weight_kg'] as num?)?.toDouble() ?? 0;
      sets.add(ChartSet(group: group, volumeKg: weight * reps));
    }
  }
  return ChartWorkout(
    date: DateTime.parse(row['created_at'] as String).toLocal(),
    durationSeconds: row['duration_seconds'] as int? ?? 0,
    sets: sets,
  );
}
