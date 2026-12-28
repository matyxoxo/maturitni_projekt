import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../exercises/exercise_repository.dart';
import '../rank/rank_repository.dart';
import '../routines/routines_repository.dart';
import 'active_workout_storage.dart';
import 'exercise_history.dart';
import 'pending_workout.dart';
import 'pending_workouts_provider.dart';
import 'records_repository.dart';
import 'rest_timer_provider.dart';

// ============================================================
//  Modely dat
// ============================================================

/// Jedna serie u cviku (vaha, opakovani, typ, atd.).
class WorkoutSet {
  WorkoutSet({
    this.weightKg,
    this.reps = 0,
    this.durationSeconds,
    this.distanceMeters,
    this.setType = 'normal',
    this.isCompleted = false,
  });

  double? weightKg;
  int reps;
  int? durationSeconds;
  double? distanceMeters;
  String setType;
  bool isCompleted;

  /// Serie bez jedine hodnoty, kterou uzivatel nezaskrtl – zbytek po
  /// predvyplnenem radku, ktery nepouzil.
  bool get isBlank =>
      !isCompleted &&
      (weightKg ?? 0) <= 0 &&
      reps <= 0 &&
      (durationSeconds ?? 0) <= 0 &&
      (distanceMeters ?? 0) <= 0;
}

/// Co jeste chybi k tomu, aby sla serie oznacit jako hotova.
///
/// Vraci nazvy chybejicich poli ("weight", "reps"...) nebo prazdny seznam.
/// Pri asistovanem cviku a cviku s pridanou zatezi vaha chybet muze (nulova
/// pomoc / jen vlastni vaha), proto se u nich vyzaduji jen opakovani.
List<String> missingSetFields(String exerciseType, WorkoutSet set) {
  final hasWeight = (set.weightKg ?? 0) > 0;
  final hasReps = set.reps > 0;
  final hasDuration = (set.durationSeconds ?? 0) > 0;
  final hasDistance = (set.distanceMeters ?? 0) > 0;

  switch (exerciseType) {
    case 'bodyweight_reps':
    case 'weighted_bodyweight':
    case 'assisted_bodyweight':
      return [if (!hasReps) 'reps'];
    case 'duration':
      return [if (!hasDuration) 'time'];
    case 'distance_duration':
      return [if (!hasDistance) 'distance', if (!hasDuration) 'time'];
    default:
      return [if (!hasWeight) 'weight', if (!hasReps) 'reps'];
  }
}

/// Cvik v probihajicim workoutu + jeho serie.
class WorkoutExercise {
  WorkoutExercise(this.exercise, {int restSeconds = kDefaultRestSeconds})
    : restSeconds = restSeconds < 0
          ? 0
          : (restSeconds > kMaxRestSeconds ? kMaxRestSeconds : restSeconds);

  final Exercise exercise;
  final List<WorkoutSet> sets = [];

  /// Delka odpocinku po kazde serii tohoto cviku; 0 = casovac vypnuty.
  int restSeconds;
}

/// Celkovy stav probihajiciho workoutu.
class ActiveWorkout {
  ActiveWorkout({
    required this.startedAt,
    required this.exercises,
    this.isMinimized = false,
  });

  final DateTime startedAt;
  final List<WorkoutExercise> exercises;
  final bool isMinimized;

  bool get isEmpty => exercises.isEmpty;

  int get totalSets {
    var count = 0;
    for (final exercise in exercises) {
      count += exercise.sets.length;
    }
    return count;
  }

  /// Celkovy objem workoutu v kg: zadana vaha * pocet opakovani.
  ///
  /// Vaha tela se do objemu nepocita (cviky bez zadane vahy maji objem 0),
  /// stejne jako v historii, na profilu a ve feedu.
  double get totalVolume {
    var volume = 0.0;
    for (final exercise in exercises) {
      for (final set in exercise.sets) {
        volume += (set.weightKg ?? 0) * set.reps;
      }
    }
    return volume;
  }
}

// ============================================================
//  Provider aktivniho workoutu
// ============================================================

/// Stav probihajiciho workoutu. Jeden globalni instance – preziva celej session.
final activeWorkoutProvider =
    NotifierProvider<ActiveWorkoutController, ActiveWorkout>(
      ActiveWorkoutController.new,
    );

/// Kazdou vterinu vydaji aktualni cas (pro odectenou dobu workoutu).
final workoutClockProvider = StreamProvider<DateTime>((ref) {
  final controller = StreamController<DateTime>();
  controller.add(DateTime.now());
  final timer = Timer.periodic(const Duration(seconds: 1), (_) {
    controller.add(DateTime.now());
  });
  ref.onDispose(() {
    timer.cancel();
    controller.close();
  });
  return controller.stream;
});

/// Ovladac stavu workoutu – pridava/maze cviky a serie, uklada do DB.
/// Jak dopadlo ulozeni workoutu.
class FinishOutcome {
  const FinishOutcome.saved() : error = null, savedOffline = false;
  const FinishOutcome.savedOffline() : error = null, savedOffline = true;
  const FinishOutcome.failed(String this.error) : savedOffline = false;

  /// Chybova hlaska; `null` = workout je ulozeny (na serveru nebo ve fronte).
  final String? error;

  /// Workout je v telefonu a nahraje se, az bude pripojeni.
  final bool savedOffline;
}

/// Jak dlouho se ceka na server, nez se workout ulozi do fronty.
const _saveTimeout = Duration(seconds: 20);

/// Nejvic prazdnych serii, ktere se pri pridani cviku vytvori podle minula.
const _maxPrefilledSets = 8;

class ActiveWorkoutController extends Notifier<ActiveWorkout> {
  @override
  ActiveWorkout build() {
    unawaited(_restoreSaved());
    return ActiveWorkout(startedAt: DateTime.now(), exercises: []);
  }

  /// Id prihlaseneho uzivatele; `null`, kdyz nikdo neni prihlaseny nebo
  /// Supabase neni pripraveny (napr. v testech).
  String? _currentUserId() {
    try {
      return Supabase.instance.client.auth.currentUser?.id;
    } catch (_) {
      return null;
    }
  }

  /// Po spusteni aplikace nacte rozpracovany workout ulozeny v telefonu.
  /// Zobrazi se jako minimalizovany pasek, odkud se da pokracovat.
  Future<void> _restoreSaved() async {
    final userId = _currentUserId();
    if (userId == null) return;
    final ActiveWorkout? saved;
    try {
      saved = await ActiveWorkoutStorage.load(userId);
    } catch (_) {
      return;
    }
    // Mezitim mohl uzivatel zacit novy workout – ten ma prednost.
    if (saved == null || !ref.mounted || !state.isEmpty) return;
    state = ActiveWorkout(
      startedAt: saved.startedAt,
      exercises: saved.exercises,
      isMinimized: true,
    );
  }

  /// Ulozi workout do telefonu (prazdny smaze). Chyba ukladani nesmi
  /// rozbit cviceni, proto se potichu ignoruje.
  void _persist() {
    final userId = _currentUserId();
    if (userId == null) return;
    final saving = state.isEmpty
        ? ActiveWorkoutStorage.clear()
        : ActiveWorkoutStorage.save(userId, state);
    unawaited(saving.catchError((_) {}));
  }

  // ---------- Cviky ----------

  void addExercise(Exercise exercise) {
    final entry = WorkoutExercise(exercise);
    // Stejne serii jako minule (prazdnych – hodnoty se ukazuji jako napoveda
    // a doplni se klepnutim), aby se do nich nic nezapsalo samo.
    final previous = ref
        .read(previousSetsProvider)
        .value?[exerciseRecordKey(exercise.name)];
    if (previous == null || previous.isEmpty) {
      entry.sets.add(WorkoutSet(weightKg: 0, reps: 0));
    } else {
      for (var i = 1; i <= previous.length && i <= _maxPrefilledSets; i++) {
        entry.sets.add(
          WorkoutSet(weightKg: 0, reps: 0, setType: previous[i]!.setType),
        );
      }
    }
    _updateState((exercises) => exercises.add(entry));
  }

  void removeExercise(int exerciseIndex) {
    final timer = ref.read(restTimerProvider);
    if (timer.isRunning) {
      final running = timer.exerciseIndex;
      if (running == exerciseIndex) {
        // Mazany cvik prave odpocival – casovac uz nema co odmerovat.
        ref.read(restTimerProvider.notifier).cancel();
      } else if (running != null && running > exerciseIndex) {
        // Smazani cviku pred bezicim posune jeho index o jedna dolu.
        ref.read(restTimerProvider.notifier).retarget(running - 1);
      }
    }
    _updateState((exercises) => exercises.removeAt(exerciseIndex));
  }

  // ---------- Serie ----------

  void addSet(int exerciseIndex) {
    _updateState((exercises) {
      final sets = exercises[exerciseIndex].sets;
      final last = sets.isNotEmpty ? sets.last : null;
      sets.add(
        WorkoutSet(weightKg: last?.weightKg ?? 0, reps: last?.reps ?? 0),
      );
    });
  }

  void updateSet(
    int exerciseIndex,
    int setIndex, {
    required double? weightKg,
    required int? reps,
    int? durationSeconds,
    double? distanceMeters,
  }) {
    _updateState((exercises) {
      final set = exercises[exerciseIndex].sets[setIndex];
      set.weightKg = weightKg;
      set.reps = reps ?? 0;
      set.durationSeconds = durationSeconds;
      set.distanceMeters = distanceMeters;
    });
  }

  void setSetType(int exerciseIndex, int setIndex, String setType) {
    _updateState(
      (exercises) => exercises[exerciseIndex].sets[setIndex].setType = setType,
    );
  }

  void toggleSetComplete(int exerciseIndex, int setIndex) {
    var completed = false;
    _updateState((exercises) {
      final set = exercises[exerciseIndex].sets[setIndex];
      set.isCompleted = !set.isCompleted;
      completed = set.isCompleted;
    });
    // Po kazde dokoncene serii se spusti odpocinek nastaveny u toho cviku –
    // i po posledni serii, protoze odpocinek patri za ni. Odskrtnuti zpet
    // casovac nespousti.
    if (completed) {
      ref
          .read(restTimerProvider.notifier)
          .start(
            exerciseIndex: exerciseIndex,
            seconds: state.exercises[exerciseIndex].restSeconds,
            exerciseName: state.exercises[exerciseIndex].exercise.name,
          );
    }
  }

  /// Nastavi delku odpocinku u konkretniho cviku (0 = vypnuto).
  void setExerciseRestSeconds(int exerciseIndex, int seconds) {
    final value = seconds < 0
        ? 0
        : (seconds > kMaxRestSeconds ? kMaxRestSeconds : seconds);
    _updateState((exercises) {
      exercises[exerciseIndex].restSeconds = value;
    });
    // Kdyz uzivatel casovac u beziciho cviku vypne, odecty hned zastavime.
    final timer = ref.read(restTimerProvider);
    if (value == 0 && timer.isRunningFor(exerciseIndex)) {
      ref.read(restTimerProvider.notifier).cancel();
    }
  }

  void removeSet(int exerciseIndex, int setIndex) {
    _updateState(
      (exercises) => exercises[exerciseIndex].sets.removeAt(setIndex),
    );
  }

  // ---------- Minimizace ----------

  /// Schova workout do pasky dole (uzivatel presel na jinou zalozku).
  void minimize() {
    state = ActiveWorkout(
      startedAt: state.startedAt,
      exercises: state.exercises,
      isMinimized: true,
    );
  }

  /// Obnovi workout z pasky dole zpet na celou obrazovku.
  void restore() {
    state = ActiveWorkout(
      startedAt: state.startedAt,
      exercises: state.exercises,
      isMinimized: false,
    );
  }

  // ---------- Zakladni operace ----------

  /// Prepne na prazdny workout (nova session).
  void reset() {
    ref.read(restTimerProvider.notifier).cancel();
    state = ActiveWorkout(startedAt: DateTime.now(), exercises: []);
    unawaited(ActiveWorkoutStorage.clear().catchError((_) {}));
  }

  /// Predvyplni workout z rutiny – cilove serie se prenesou jako startovni hodnoty.
  void loadFromRoutine(List<RoutineExerciseDraft> drafts) {
    final exercises = <WorkoutExercise>[];
    for (final draft in drafts) {
      final entry = WorkoutExercise(
        draft.exercise,
        restSeconds: draft.restTimeSeconds ?? kDefaultRestSeconds,
      );
      if (draft.targets.isEmpty) {
        entry.sets.add(WorkoutSet());
      } else {
        for (final target in draft.targets) {
          entry.sets.add(
            WorkoutSet(
              weightKg: target.weightKg,
              reps: target.reps,
              durationSeconds: target.durationSeconds,
              distanceMeters: target.distanceMeters,
              setType: target.setType,
            ),
          );
        }
      }
      exercises.add(entry);
    }
    state = ActiveWorkout(startedAt: DateTime.now(), exercises: exercises);
    _persist();
  }

  /// Ulozi workout do DB.
  ///
  /// [durationSeconds] a [startedAt] urcuje uzivatel na finish obrazovce
  /// (muze si je upravit). Kdyz chybi pripojeni, workout se ulozi do telefonu
  /// a nahraje se automaticky pozdeji ([FinishOutcome.savedOffline]).
  Future<FinishOutcome> finish({
    required String title,
    required int durationSeconds,
    required DateTime startedAt,
  }) async {
    final client = Supabase.instance.client;
    final userId = client.auth.currentUser?.id;
    if (userId == null) return const FinishOutcome.failed('Not signed in.');
    if (state.isEmpty) {
      return const FinishOutcome.failed('Add at least one exercise.');
    }

    final pending = PendingWorkout.fromActive(
      userId: userId,
      workout: state,
      title: title,
      durationSeconds: durationSeconds,
      startedAt: startedAt,
    );

    try {
      await uploadPendingWorkout(client, pending).timeout(_saveTimeout);
      reset();
      ref.invalidate(rankReportProvider);
      return const FinishOutcome.saved();
    } catch (e) {
      if (isConnectionError(e)) return _queueOffline(pending);
      // Server data odmitl – rozepsany workout se smaze, aby po opakovanem
      // ulozeni nevznikl duplikat.
      await _discardPartialWorkout(client, pending.id);
      return FinishOutcome.failed(
        e is PostgrestException
            ? e.message
            : 'Could not save workout. Please try again.',
      );
    }
  }

  /// Bez pripojeni se workout ulozi do telefonu a nahraje pozdeji.
  Future<FinishOutcome> _queueOffline(PendingWorkout pending) async {
    try {
      await ref.read(pendingWorkoutsProvider.notifier).enqueue(pending);
    } catch (_) {
      return const FinishOutcome.failed(
        'No connection and the workout could not be saved on this phone.',
      );
    }
    reset();
    return const FinishOutcome.savedOffline();
  }

  /// Pri selhani ulozeni smaze rozepsany workout (serie a cviky se smazou
  /// kaskadou).
  Future<void> _discardPartialWorkout(
    SupabaseClient client,
    String workoutId,
  ) async {
    try {
      await client.from('workouts').delete().eq('workout_id', workoutId);
    } catch (_) {
      // Nelze nic delat – uzivatel uvidi puvodni chybu.
    }
  }

  /// Bezpecne prepne stav – zavola [mutate] a vytvori kopii listu pro rebuild.
  void _updateState(void Function(List<WorkoutExercise>) mutate) {
    mutate(state.exercises);
    state = ActiveWorkout(
      startedAt: state.startedAt,
      exercises: List.of(state.exercises),
      isMinimized: state.isMinimized,
    );
    _persist();
  }
}
