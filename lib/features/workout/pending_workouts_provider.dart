import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/theme.dart';
import '../home/feed_repository.dart';
import '../home/home_repository.dart';
import '../profile/profile_repository.dart';
import '../rank/rank_repository.dart';
import 'pending_workout.dart';
import 'records_repository.dart';

/// Workouty dokoncene bez pripojeni, ktere cekaji na nahrani.
///
/// Nahravaji se samy: pri startu aplikace, po navratu do popredi a kazdych
/// [syncInterval], dokud nejake zbyvaji.
final pendingWorkoutsProvider =
    NotifierProvider<PendingWorkoutsController, List<PendingWorkout>>(
      PendingWorkoutsController.new,
    );

class PendingWorkoutsController extends Notifier<List<PendingWorkout>> {
  static const syncInterval = Duration(seconds: 30);
  static const _uploadTimeout = Duration(seconds: 30);

  Timer? _timer;
  bool _syncing = false;

  /// Workouty, na kterych server odmitl data (ne chyba spojeni). Opakovat je
  /// v kratkych intervalech nema smysl, zkusi se znovu po restartu aplikace.
  final Set<String> _rejected = {};

  @override
  List<PendingWorkout> build() {
    ref.onDispose(() => _timer?.cancel());
    final userId = _currentUserId();
    if (userId == null) return const [];
    unawaited(_load(userId));
    return const [];
  }

  String? _currentUserId() {
    try {
      return ref.watch(currentUserIdProvider);
    } catch (_) {
      return null;
    }
  }

  Future<void> _load(String userId) async {
    final List<PendingWorkout> items;
    try {
      items = await PendingWorkoutStorage.load(userId);
    } catch (_) {
      return;
    }
    if (!ref.mounted) return;
    state = items;
    _updateTimer();
    if (items.isNotEmpty) unawaited(sync());
  }

  /// Ulozi hotovy workout do fronty.
  Future<void> enqueue(PendingWorkout workout) async {
    await PendingWorkoutStorage.add(workout);
    state = [...state, workout];
    _updateTimer();
  }

  /// Zkusi nahrat vsechno, co ve fronte ceka. Pri chybe spojeni skonci
  /// a zkusi to pozdeji.
  ///
  /// Rucni volani ([manual]) zkusi znovu i workouty, ktere server drive odmitl.
  Future<void> sync({bool manual = false}) async {
    if (_syncing || state.isEmpty) return;
    if (manual) _rejected.clear();
    final SupabaseClient client;
    try {
      client = Supabase.instance.client;
    } catch (_) {
      return;
    }

    _syncing = true;
    var uploaded = false;
    try {
      for (final workout in [...state]) {
        if (_rejected.contains(workout.id)) continue;
        try {
          await uploadPendingWorkout(client, workout).timeout(_uploadTimeout);
        } catch (e) {
          if (isConnectionError(e)) break;
          _rejected.add(workout.id);
          continue;
        }
        await PendingWorkoutStorage.remove(workout.id);
        if (!ref.mounted) return;
        state = [
          for (final item in state)
            if (item.id != workout.id) item,
        ];
        uploaded = true;
      }
    } finally {
      _syncing = false;
    }

    if (!ref.mounted) return;
    _updateTimer();
    if (uploaded) _refreshData();
  }

  /// Po nahrani se obnovi vse, co z workoutu vychazi.
  void _refreshData() {
    ref.invalidate(feedProvider);
    ref.invalidate(userFeedProvider);
    ref.invalidate(myWorkoutsProvider);
    ref.invalidate(profileProvider);
    ref.invalidate(workoutHistoryProvider);
    ref.invalidate(rankReportProvider);
    ref.invalidate(userRecordSetsProvider);
    ref.invalidate(exerciseBestsProvider);
  }

  void _updateTimer() {
    final hasRetryable = state.any((w) => !_rejected.contains(w.id));
    if (!hasRetryable) {
      _timer?.cancel();
      _timer = null;
    } else {
      _timer ??= Timer.periodic(syncInterval, (_) => unawaited(sync()));
    }
  }
}

/// Pruh nad obsahem: "N workoutu ceka na nahrani" s tlacitkem Sync.
class PendingSyncBanner extends ConsumerWidget {
  const PendingSyncBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingWorkoutsProvider);
    if (pending.isEmpty) return const SizedBox.shrink();

    final count = pending.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
        decoration: BoxDecoration(
          color: AppTheme.accent.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.accent.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(
              Icons.cloud_upload_outlined,
              size: 20,
              color: AppTheme.accentBright,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                count == 1
                    ? '1 workout waiting to upload'
                    : '$count workouts waiting to upload',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: () =>
                  ref.read(pendingWorkoutsProvider.notifier).sync(manual: true),
              child: const Text('Sync now'),
            ),
          ],
        ),
      ),
    );
  }
}
