import 'package:alphalift/core/theme.dart';
import 'package:alphalift/features/home/feed_repository.dart';
import 'package:alphalift/features/profile/profile_repository.dart';
import 'package:alphalift/features/profile/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _MemoryAsyncStorage extends GotrueAsyncStorage {
  final _values = <String, String>{};

  @override
  Future<String?> getItem({required String key}) async => _values[key];

  @override
  Future<void> removeItem({required String key}) async {
    _values.remove(key);
  }

  @override
  Future<void> setItem({required String key, required String value}) async {
    _values[key] = value;
  }
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await Supabase.initialize(
      url: 'https://example.supabase.co',
      publishableKey: 'test-key',
      authOptions: FlutterAuthClientOptions(
        localStorage: const EmptyLocalStorage(),
        pkceAsyncStorage: _MemoryAsyncStorage(),
      ),
    );
  });

  testWidgets('activity chart fits narrow phone and range switch works', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileProvider.overrideWith(
            (ref, id) async => ProfileData(
              username: 'friend',
              email: 'friend@example.com',
              profilePhotoUrl: null,
              fullName: 'Friend Name',
              memberSince: DateTime(2025, 1, 1),
              workoutCount: 3,
              totalVolumeKg: 1200,
              avgDurationSeconds: 3600,
              lastWorkoutAt: DateTime(2025, 2, 1),
            ),
          ),
          followCountsProvider.overrideWith(
            (ref, id) async => const FollowCounts(followers: 2, following: 3),
          ),
          workoutHistoryProvider.overrideWith(
            (ref, id) async => [
              WorkoutHistoryEntry(
                createdAt: DateTime.now(),
                durationSeconds: 3600,
                volumeKg: 4200,
                reps: 150,
              ),
            ],
          ),
          userFeedProvider.overrideWith((ref, id) async => <FeedWorkout>[]),
          myFollowingProvider.overrideWith((ref) async => <String>{}),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const ProfileScreen(userId: 'other-user-id'),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.scrollUntilVisible(
      find.text('1W'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Last 3 months'), findsOneWidget);

    await tester.tap(find.text('1W'));
    await tester.pumpAndSettle();
    expect(find.text('This week'), findsOneWidget);

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -250));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Volume'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reps'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('3M'));
    await tester.pumpAndSettle();
    expect(find.text('Last 3 months'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('3M summary counts the whole range, not just the last week', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final now = DateTime.now();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileProvider.overrideWith(
            (ref, id) async => ProfileData(
              username: 'friend',
              email: 'friend@example.com',
              profilePhotoUrl: null,
              fullName: 'Friend Name',
              memberSince: DateTime(2025, 1, 1),
              workoutCount: 3,
              totalVolumeKg: 6200,
              avgDurationSeconds: 3600,
              lastWorkoutAt: now,
            ),
          ),
          followCountsProvider.overrideWith(
            (ref, id) async => const FollowCounts(followers: 2, following: 3),
          ),
          workoutHistoryProvider.overrideWith(
            (ref, id) async => [
              // Tento tyden.
              WorkoutHistoryEntry(
                createdAt: now,
                durationSeconds: 3600,
                volumeKg: 4200,
                reps: 150,
              ),
              // Pred 45 dny – porad v rozsahu 3 mesicu.
              WorkoutHistoryEntry(
                createdAt: now.subtract(const Duration(days: 45)),
                durationSeconds: 3600,
                volumeKg: 2000,
                reps: 100,
              ),
            ],
          ),
          userFeedProvider.overrideWith((ref, id) async => <FeedWorkout>[]),
          myFollowingProvider.overrideWith((ref) async => <String>{}),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const ProfileScreen(userId: 'other-user-id'),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.scrollUntilVisible(
      find.text('1W'),
      300,
      scrollable: find.byType(Scrollable).first,
    );

    String summaryValue() {
      final summaries = tester
          .widgetList<Text>(find.byType(Text))
          .where((text) => text.style?.fontSize == 30)
          .toList();
      expect(summaries, hasLength(1));
      return summaries.single.data!;
    }

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -250));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Volume'));
    await tester.pumpAndSettle();
    // Vychozi rozsah 3M = 4200 + 2000.
    expect(summaryValue(), '6 200');

    await tester.tap(find.text('1W'));
    await tester.pumpAndSettle();
    expect(summaryValue(), '4 200');

    await tester.tap(find.text('3M'));
    await tester.pumpAndSettle();
    expect(summaryValue(), '6 200');
    expect(tester.takeException(), isNull);
  });
}
