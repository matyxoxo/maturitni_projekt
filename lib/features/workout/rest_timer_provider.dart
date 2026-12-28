import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'rest_notifications.dart';

/// Vychozi odpocinek u noveho cviku – zadny.
///
/// Casovac si uzivatel zapne az u konkretniho cviku (workout i rutina).
const int kDefaultRestSeconds = 0;

/// Maximum, ktere lze u odpocinku nastavit (5 minut).
const int kMaxRestSeconds = 300;

/// Zdroj aktualniho casu pro odecty.
///
/// V testech se da podstrcit falesny cas, aby se dalo simulovat plyuti casu
/// bez realneho cekani.
final restTimerNowProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// Stav beziciho odpocinkoveho casovace.
///
/// Casovac je vzdy vazan na konkretni cvik – kazdy cvik ma vlastni delku
/// odpocinku a odecty se zobrazuji v jeho karte.
class RestTimerState {
  const RestTimerState({
    this.exerciseIndex,
    this.remainingSeconds = 0,
    this.totalSeconds = 0,
    this.isRunning = false,
  });

  /// Index cviku, ke kteremu odecty patri; `null` = casovac nebezi.
  final int? exerciseIndex;

  /// Zbyvajici sekundy aktualniho odpoctu.
  final int remainingSeconds;

  /// Puvodni delka aktualniho odpoctu (pro ukazatel prubehu).
  final int totalSeconds;

  final bool isRunning;

  /// 1.0 na zacatku odpoctu, 0.0 na konci.
  double get progress {
    if (!isRunning || totalSeconds <= 0) return 0;
    return (remainingSeconds / totalSeconds).clamp(0.0, 1.0);
  }

  /// True, pokud prave bezi odpocinek pro dany cvik.
  bool isRunningFor(int index) => isRunning && exerciseIndex == index;
}

/// Ridí odpocinkovy casovac: spusteni po dokoncene serii a samotny odecty.
///
/// Bezi vzdy jen jeden odpocinek – kdyz uzivatel dokonci serii u jineho cviku,
/// casovac se prepne na nej (stejne jako v Hevy).
final restTimerProvider = NotifierProvider<RestTimerController, RestTimerState>(
  RestTimerController.new,
);

class RestTimerController extends Notifier<RestTimerState> {
  Timer? _ticker;
  DateTime? _endsAt;
  String? _exerciseName;

  @override
  RestTimerState build() {
    ref.onDispose(_stopTicker);
    return const RestTimerState();
  }

  DateTime _now() => ref.read(restTimerNowProvider)();

  /// Spusti odpocinek pro cvik [exerciseIndex] na [seconds] sekund.
  /// 0 nebo mene znamena, ze casovac je pro cvik vypnuty.
  ///
  /// [exerciseName] se ukaze v oznameni, ktere zazni i na pozadi.
  void start({
    required int exerciseIndex,
    required int seconds,
    String? exerciseName,
  }) {
    if (seconds <= 0) {
      cancel();
      return;
    }
    final value = seconds > kMaxRestSeconds ? kMaxRestSeconds : seconds;
    _stopTicker();
    _endsAt = _now().add(Duration(seconds: value));
    _exerciseName = exerciseName;
    _scheduleNotification();
    state = RestTimerState(
      exerciseIndex: exerciseIndex,
      remainingSeconds: value,
      totalSeconds: value,
      isRunning: true,
    );
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  /// Upravi bezici odecty o [seconds] (zaporne cislo ubira, kladne pridava).
  void addSeconds(int seconds) {
    final endsAt = _endsAt;
    if (!state.isRunning || endsAt == null) return;
    final newEndsAt = endsAt.add(Duration(seconds: seconds));
    final remaining = newEndsAt.difference(_now()).inSeconds;
    if (remaining <= 0) {
      _finish();
      return;
    }
    _endsAt = newEndsAt;
    _scheduleNotification();
    state = RestTimerState(
      exerciseIndex: state.exerciseIndex,
      remainingSeconds: remaining,
      totalSeconds: state.totalSeconds,
      isRunning: true,
    );
  }

  /// Preskoci odpocinek.
  void skip() => cancel();

  /// Posune vazbu beziciho casovace na jiny index cviku.
  ///
  /// Pouziva se po smazani cviku, ktery byl v seznamu pred bezicim.
  void retarget(int exerciseIndex) {
    if (!state.isRunning) return;
    state = RestTimerState(
      exerciseIndex: exerciseIndex,
      remainingSeconds: state.remainingSeconds,
      totalSeconds: state.totalSeconds,
      isRunning: true,
    );
  }

  /// Zastavi odecty a schova casovac.
  void cancel() {
    _stopTicker();
    _endsAt = null;
    _cancelNotification();
    if (state.isRunning || state.remainingSeconds != 0) {
      state = const RestTimerState();
    }
  }

  void _tick() {
    final endsAt = _endsAt;
    if (endsAt == null) return;
    final remaining = endsAt.difference(_now()).inSeconds;
    if (remaining <= 0) {
      _finish();
      return;
    }
    if (remaining != state.remainingSeconds) {
      state = RestTimerState(
        exerciseIndex: state.exerciseIndex,
        remainingSeconds: remaining,
        totalSeconds: state.totalSeconds,
        isRunning: true,
      );
    }
  }

  void _finish() {
    _stopTicker();
    _endsAt = null;
    // V popredi staci vibrace. Na pozadi se oznameni nema rusit – ticker
    // muze dobehnout tesne pred jeho zobrazenim.
    if (_isInForeground) _cancelNotification();
    state = const RestTimerState();
    HapticFeedback.vibrate();
  }

  bool get _isInForeground {
    try {
      final lifecycle = WidgetsBinding.instance.lifecycleState;
      return lifecycle == null || lifecycle == AppLifecycleState.resumed;
    } catch (_) {
      return true;
    }
  }

  /// Naplanuje oznameni na konec odpocinku, pokud je zapnute.
  void _scheduleNotification() {
    final endsAt = _endsAt;
    if (endsAt == null || !ref.read(restNotificationsEnabledProvider)) return;
    unawaited(
      ref
          .read(restNotificationServiceProvider)
          .scheduleRestEnd(endsAt, exerciseName: _exerciseName)
          .catchError((_) {}),
    );
  }

  void _cancelNotification() {
    unawaited(
      ref.read(restNotificationServiceProvider).cancel().catchError((_) {}),
    );
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }
}
