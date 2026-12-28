import 'package:alphalift/features/workout/rest_notifications.dart';
import 'package:alphalift/features/workout/rest_timer_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeService implements RestNotificationService {
  final scheduled = <(DateTime, String?)>[];
  var cancels = 0;

  @override
  Future<void> scheduleRestEnd(DateTime endsAt, {String? exerciseName}) async {
    scheduled.add((endsAt, exerciseName));
  }

  @override
  Future<void> cancel() async => cancels++;
}

class _Enabled extends RestNotificationsEnabledController {
  _Enabled(this.value);

  final bool value;

  @override
  bool build() => value;
}

({ProviderContainer container, _FakeService service}) _setup({
  bool enabled = true,
  required DateTime Function() now,
}) {
  final service = _FakeService();
  final container = ProviderContainer(
    overrides: [
      restNotificationServiceProvider.overrideWithValue(service),
      restNotificationsEnabledProvider.overrideWith(() => _Enabled(enabled)),
      restTimerNowProvider.overrideWithValue(now),
    ],
  );
  addTearDown(container.dispose);
  return (container: container, service: service);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final start = DateTime(2026, 1, 1, 12);

  test('starting a rest schedules a notification for its end', () {
    final env = _setup(now: () => start);
    env.container
        .read(restTimerProvider.notifier)
        .start(exerciseIndex: 0, seconds: 90, exerciseName: 'Bench Press');

    expect(env.service.scheduled, [
      (start.add(const Duration(seconds: 90)), 'Bench Press'),
    ]);
  });

  test('adding time reschedules the notification', () {
    final env = _setup(now: () => start);
    final timer = env.container.read(restTimerProvider.notifier);
    timer.start(exerciseIndex: 0, seconds: 60, exerciseName: 'Squat');
    timer.addSeconds(15);

    expect(env.service.scheduled.map((s) => s.$1), [
      start.add(const Duration(seconds: 60)),
      start.add(const Duration(seconds: 75)),
    ]);
    expect(env.service.scheduled.last.$2, 'Squat');
  });

  test('skipping the rest cancels the notification', () {
    final env = _setup(now: () => start);
    final timer = env.container.read(restTimerProvider.notifier);
    timer.start(exerciseIndex: 0, seconds: 60);
    timer.skip();

    expect(env.service.cancels, 1);
  });

  test('a rest that ends in the foreground cancels the notification', () {
    var now = start;
    final env = _setup(now: () => now);
    final timer = env.container.read(restTimerProvider.notifier);
    timer.start(exerciseIndex: 0, seconds: 30);

    now = start.add(const Duration(seconds: 20));
    timer.addSeconds(-25); // zbyva < 0 -> odpocinek konci

    expect(env.container.read(restTimerProvider).isRunning, isFalse);
    expect(env.service.cancels, 1);
  });

  test('nothing is scheduled when notifications are disabled', () {
    final env = _setup(enabled: false, now: () => start);
    env.container
        .read(restTimerProvider.notifier)
        .start(exerciseIndex: 0, seconds: 60);

    expect(env.service.scheduled, isEmpty);
  });

  test('a zero-length rest schedules nothing', () {
    final env = _setup(now: () => start);
    env.container
        .read(restTimerProvider.notifier)
        .start(exerciseIndex: 0, seconds: 0);

    expect(env.service.scheduled, isEmpty);
  });
}
