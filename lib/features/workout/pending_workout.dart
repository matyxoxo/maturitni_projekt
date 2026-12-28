import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'active_workout_provider.dart';

// ============================================================
//  Dokonceny workout cekajici na nahrani (offline fronta)
// ============================================================

/// Nahodne UUID v4. Workout, cviky a serie dostavaji id uz v telefonu, aby
/// sel stejny workout nahrat opakovane bez vzniku duplicit.
String newUuid([Random? random]) {
  final rng = random ?? Random.secure();
  final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

class PendingSet {
  const PendingSet({
    required this.id,
    required this.setNumber,
    required this.weightKg,
    required this.reps,
    required this.durationSeconds,
    required this.distanceMeters,
    required this.setType,
    required this.isCompleted,
  });

  factory PendingSet.fromJson(Map<String, dynamic> json) => PendingSet(
    id: json['id'] as String,
    setNumber: json['setNumber'] as int,
    weightKg: (json['weightKg'] as num?)?.toDouble(),
    reps: json['reps'] as int,
    durationSeconds: json['durationSeconds'] as int?,
    distanceMeters: (json['distanceMeters'] as num?)?.toDouble(),
    setType: json['setType'] as String,
    isCompleted: json['isCompleted'] as bool,
  );

  final String id;
  final int setNumber;
  final double? weightKg;
  final int reps;
  final int? durationSeconds;
  final double? distanceMeters;
  final String setType;
  final bool isCompleted;

  Map<String, dynamic> toJson() => {
    'id': id,
    'setNumber': setNumber,
    'weightKg': weightKg,
    'reps': reps,
    'durationSeconds': durationSeconds,
    'distanceMeters': distanceMeters,
    'setType': setType,
    'isCompleted': isCompleted,
  };
}

class PendingExercise {
  const PendingExercise({
    required this.id,
    required this.exerciseId,
    required this.orderIndex,
    required this.sets,
  });

  factory PendingExercise.fromJson(Map<String, dynamic> json) =>
      PendingExercise(
        id: json['id'] as String,
        exerciseId: json['exerciseId'] as String,
        orderIndex: json['orderIndex'] as int,
        sets: [
          for (final s in json['sets'] as List<dynamic>)
            PendingSet.fromJson(s as Map<String, dynamic>),
        ],
      );

  final String id;
  final String exerciseId;
  final int orderIndex;
  final List<PendingSet> sets;

  Map<String, dynamic> toJson() => {
    'id': id,
    'exerciseId': exerciseId,
    'orderIndex': orderIndex,
    'sets': [for (final s in sets) s.toJson()],
  };
}

/// Hotovy workout, ktery se zatim nepodarilo nahrat na server.
class PendingWorkout {
  const PendingWorkout({
    required this.id,
    required this.userId,
    required this.title,
    required this.durationSeconds,
    required this.startedAt,
    required this.exercises,
  });

  /// Pripravi workout k nahrani. Prazdne serie se vynechaji stejne jako
  /// pri primem ulozeni.
  factory PendingWorkout.fromActive({
    required String userId,
    required ActiveWorkout workout,
    required String title,
    required int durationSeconds,
    required DateTime startedAt,
  }) {
    return PendingWorkout(
      id: newUuid(),
      userId: userId,
      title: title,
      durationSeconds: durationSeconds,
      startedAt: startedAt,
      exercises: [
        for (var i = 0; i < workout.exercises.length; i++)
          PendingExercise(
            id: newUuid(),
            exerciseId: workout.exercises[i].exercise.id,
            orderIndex: i,
            sets: _pendingSets(workout.exercises[i]),
          ),
      ],
    );
  }

  factory PendingWorkout.fromJson(Map<String, dynamic> json) => PendingWorkout(
    id: json['id'] as String,
    userId: json['userId'] as String,
    title: json['title'] as String,
    durationSeconds: json['durationSeconds'] as int,
    startedAt: DateTime.parse(json['startedAt'] as String),
    exercises: [
      for (final e in json['exercises'] as List<dynamic>)
        PendingExercise.fromJson(e as Map<String, dynamic>),
    ],
  );

  final String id;
  final String userId;
  final String title;
  final int durationSeconds;
  final DateTime startedAt;
  final List<PendingExercise> exercises;

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'title': title,
    'durationSeconds': durationSeconds,
    'startedAt': startedAt.toUtc().toIso8601String(),
    'exercises': [for (final e in exercises) e.toJson()],
  };

  static List<PendingSet> _pendingSets(WorkoutExercise entry) {
    final sets = entry.sets.where((set) => !set.isBlank).toList();
    return [
      for (var s = 0; s < sets.length; s++)
        PendingSet(
          id: newUuid(),
          setNumber: s + 1,
          weightKg: sets[s].weightKg,
          reps: sets[s].reps,
          durationSeconds: sets[s].durationSeconds,
          distanceMeters: sets[s].distanceMeters,
          setType: sets[s].setType,
          isCompleted: sets[s].isCompleted,
        ),
    ];
  }
}

// ============================================================
//  Nahrani na server
// ============================================================

/// Nahraje workout na server.
///
/// Vsechny radky maji id vytvorene v telefonu a vkladaji se s
/// `ignoreDuplicates`, takze se dá volání bezpecne opakovat – po preruseni
/// se jen doplni, co chybi, a nic se neduplikuje.
Future<void> uploadPendingWorkout(
  SupabaseClient client,
  PendingWorkout workout,
) async {
  await client
      .from('workouts')
      .upsert(
        {
          'workout_id': workout.id,
          'user_id': workout.userId,
          'workout_title': workout.title,
          'duration_seconds': workout.durationSeconds,
          'created_at': workout.startedAt.toUtc().toIso8601String(),
        },
        onConflict: 'workout_id',
        ignoreDuplicates: true,
      );

  if (workout.exercises.isNotEmpty) {
    await client
        .from('workout_exercises')
        .upsert(
          [
            for (final e in workout.exercises)
              {
                'workout_exercise_id': e.id,
                'workout_id': workout.id,
                'exercise_id': e.exerciseId,
                'order_index': e.orderIndex,
              },
          ],
          onConflict: 'workout_exercise_id',
          ignoreDuplicates: true,
        );
  }

  final sets = [
    for (final e in workout.exercises)
      for (final s in e.sets)
        {
          'set_id': s.id,
          'workout_exercise_id': e.id,
          'set_number': s.setNumber,
          'weight_kg': s.weightKg,
          'reps_count': s.reps > 0 ? s.reps : null,
          'duration_seconds': s.durationSeconds,
          'distance_meters': s.distanceMeters,
          'set_type': s.setType,
          'is_completed': s.isCompleted,
        },
  ];
  if (sets.isNotEmpty) {
    await client
        .from('workout_sets')
        .upsert(sets, onConflict: 'set_id', ignoreDuplicates: true);
  }
}

/// Je chyba zpusobena chybejicim spojenim (a ma smysl to zkusit pozdeji)?
///
/// Chyby validace nebo opravneni sem nepatri – ty by se opakovanim
/// nevyresily.
bool isConnectionError(Object error) {
  if (error is SocketException || error is TimeoutException) return true;
  if (error is AuthRetryableFetchException) return true;
  if (error is PostgrestException) {
    final code = error.code;
    return code == '502' || code == '503' || code == '504';
  }
  // `ClientException` a `HandshakeException` patri do balicku, ktere
  // nemame jako primou zavislost – poznavaji se podle jmena typu.
  final type = error.runtimeType.toString();
  return type == 'ClientException' ||
      type == 'HandshakeException' ||
      type == '_ClientSocketException' ||
      type == 'WebSocketException';
}

// ============================================================
//  Ulozeni fronty v telefonu
// ============================================================

/// Fronta nahranych-pozdeji workoutu v `shared_preferences`.
///
/// Uklada polozky vsech uzivatelu; kazdy vidi a nahrava jen svoje.
class PendingWorkoutStorage {
  const PendingWorkoutStorage._();

  static const _key = 'pending_workouts_v1';

  static Future<List<PendingWorkout>> _loadAll(SharedPreferences prefs) async {
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    try {
      return [
        for (final item in jsonDecode(raw) as List<dynamic>)
          PendingWorkout.fromJson(item as Map<String, dynamic>),
      ];
    } catch (_) {
      // Poskozena data – radsi je zahodit nez zablokovat nahravani.
      await prefs.remove(_key);
      return [];
    }
  }

  static Future<void> _saveAll(
    SharedPreferences prefs,
    List<PendingWorkout> items,
  ) async {
    if (items.isEmpty) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(
        _key,
        jsonEncode([for (final item in items) item.toJson()]),
      );
    }
  }

  static Future<List<PendingWorkout>> load(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    return [
      for (final item in await _loadAll(prefs))
        if (item.userId == userId) item,
    ];
  }

  static Future<void> add(PendingWorkout workout) async {
    final prefs = await SharedPreferences.getInstance();
    final items = await _loadAll(prefs);
    if (items.any((item) => item.id == workout.id)) return;
    await _saveAll(prefs, [...items, workout]);
  }

  static Future<void> remove(String workoutId) async {
    final prefs = await SharedPreferences.getInstance();
    final items = await _loadAll(prefs);
    await _saveAll(prefs, [
      for (final item in items)
        if (item.id != workoutId) item,
    ]);
  }
}
