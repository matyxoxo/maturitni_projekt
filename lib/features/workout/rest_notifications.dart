import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

// ============================================================
//  Oznameni o konci odpocinku (kdyz je aplikace na pozadi)
// ============================================================

/// Sluzba, ktera naplanuje oznameni na konec odpocinku.
///
/// Odpocinek se meri podle konkretniho okamziku konce, takze oznameni
/// zazni i kdyz je telefon zamceny a aplikace uspana.
abstract class RestNotificationService {
  /// Naplanuje oznameni na [endsAt]; predchozi naplanovane nahradi.
  Future<void> scheduleRestEnd(DateTime endsAt, {String? exerciseName});

  /// Zrusi naplanovane (i uz zobrazene) oznameni.
  Future<void> cancel();
}

/// Vychozi sluzba: lokalni oznameni pres `flutter_local_notifications`.
///
/// Vsechny chyby se tise ignoruji (plugin nemusi byt dostupny – testy,
/// desktop, zamitnute povoleni), cviceni tim nikdy nespadne.
class LocalRestNotificationService implements RestNotificationService {
  LocalRestNotificationService([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const _notificationId = 4201;
  static const _channelId = 'rest_timer';

  final FlutterLocalNotificationsPlugin _plugin;
  Future<bool>? _ready;

  /// Inicializace pluginu a vyzadani povoleni; prvni volani se pta uzivatele.
  Future<bool> _ensureReady() => _ready ??= _init().catchError((_) => false);

  Future<bool> _init() async {
    if (kIsWeb) return false;
    final initialized = await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // Povoleni se zada az nize, ne pri startu aplikace.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    if (initialized == false) return false;

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    final granted =
        await android?.requestNotificationsPermission() ??
        await ios?.requestPermissions(alert: true, sound: true) ??
        true;
    if (granted && android != null) await _askForExactAlarmsOnce(android);
    return granted;
  }

  /// Android 14+ presne alarmy defaultne nepovoluje. Uzivatele na nastaveni
  /// pozadame jen jednou; kdyz odmitne, oznameni chodi nepresne.
  Future<void> _askForExactAlarmsOnce(
    AndroidFlutterLocalNotificationsPlugin android,
  ) async {
    try {
      if (await android.canScheduleExactNotifications() ?? true) return;
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_exactAskedKey) ?? false) return;
      await prefs.setBool(_exactAskedKey, true);
      await android.requestExactAlarmsPermission();
    } catch (_) {}
  }

  @override
  Future<void> scheduleRestEnd(DateTime endsAt, {String? exerciseName}) async {
    try {
      if (!await _ensureReady()) return;
      if (!endsAt.isAfter(DateTime.now())) return;

      // Presny alarm jen kdyz je uz povolen – nechceme uprostred treninku
      // otevirat systemova nastaveni.
      final exact =
          await _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.canScheduleExactNotifications() ??
          false;

      await _plugin.zonedSchedule(
        id: _notificationId,
        // Okamzik v UTC staci, casova zona zarizeni na nem nic nemeni.
        scheduledDate: tz.TZDateTime.from(endsAt, tz.UTC),
        title: 'Rest over',
        body: exerciseName == null || exerciseName.isEmpty
            ? 'Time for your next set'
            : 'Time for your next set of $exerciseName',
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            'Rest timer',
            channelDescription: 'Tells you when your rest between sets is over',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (_) {
      // Oznameni je jen bonus.
    }
  }

  @override
  Future<void> cancel() async {
    // Zrusit ma smysl jen kdyz uz plugin bezi; jinak neni co rusit.
    final ready = _ready;
    if (ready == null) return;
    try {
      if (!await ready) return;
      await _plugin.cancel(id: _notificationId);
    } catch (_) {}
  }
}

/// Aktualni sluzba; v testech se da nahradit falesnou.
final restNotificationServiceProvider = Provider<RestNotificationService>(
  (ref) => LocalRestNotificationService(),
);

// ============================================================
//  Nastaveni zapnuto / vypnuto
// ============================================================

const _exactAskedKey = 'exact_alarm_asked';
const _enabledKey = 'rest_notifications_enabled';

/// Zda se maji posilat oznameni o konci odpocinku (vychozi: ano).
final restNotificationsEnabledProvider =
    NotifierProvider<RestNotificationsEnabledController, bool>(
      RestNotificationsEnabledController.new,
    );

class RestNotificationsEnabledController extends Notifier<bool> {
  @override
  bool build() {
    unawaited(_load());
    return true;
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getBool(_enabledKey);
      if (stored != null && ref.mounted) state = stored;
    } catch (_) {}
  }

  Future<void> setEnabled(bool value) async {
    state = value;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_enabledKey, value);
    } catch (_) {}
    // Vypnuti zrusi uz naplanovane oznameni.
    if (!value) {
      unawaited(ref.read(restNotificationServiceProvider).cancel());
    }
  }
}
