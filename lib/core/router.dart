import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/auth_controller.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/new_password_screen.dart';
import '../features/auth/reset_password_screen.dart';
import '../features/auth/signup_screen.dart';
import '../features/exercises/exercise_browser_screen.dart';
import '../features/home/home_screen.dart';
import '../features/onboarding/username_screen.dart';
import '../features/onboarding/sex_screen.dart';
import '../features/profile/edit_profile_screen.dart';
import '../features/profile/follow_list_screen.dart';
import '../features/profile/muscle_chart_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/profile/settings_screen.dart';
import '../features/profile/training_calendar_screen.dart';
import '../features/rank/rank_muscle_screen.dart';
import '../features/rank/rank_screen.dart';
import '../features/rank/rank_tiers_screen.dart';
import '../features/routines/routine_builder_screen.dart';
import '../features/shell/home_shell.dart';
import '../features/social/find_friends_screen.dart';
import '../features/workout/active_workout_screen.dart';
import '../features/workout/edit_workout_screen.dart';
import '../features/workout/exercise_progress_screen.dart';
import '../features/workout/workout_detail_screen.dart';
import '../features/workout/workout_screen.dart';

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<void> stream) {
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<void> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

const _authLocations = ['/login', '/signup', '/reset-password'];
const _onboardingLocations = ['/onboarding', '/onboarding-sex'];

/// Kam presmerovat uzivatele podle stavu prihlaseni; `null` = zustat.
String? authRedirect(AppAuthStatus status, String location) {
  switch (status) {
    case AppAuthStatus.loading:
      return location == '/splash' ? null : '/splash';
    case AppAuthStatus.signedOut:
      return _authLocations.contains(location) ? null : '/login';
    case AppAuthStatus.passwordRecovery:
      return location == '/new-password' ? null : '/new-password';
    case AppAuthStatus.needsUsername:
      return location == '/onboarding' ? null : '/onboarding';
    case AppAuthStatus.needsSex:
      return location == '/onboarding-sex' ? null : '/onboarding-sex';
    case AppAuthStatus.ready:
      if (_authLocations.contains(location) ||
          location == '/new-password' ||
          _onboardingLocations.contains(location) ||
          location == '/splash') {
        return '/home';
      }
      return null;
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final controller = ref.read(authControllerProvider.notifier);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream(controller.changes),
    redirect: (context, state) {
      return authRedirect(
        ref.read(authControllerProvider),
        state.matchedLocation,
      );
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/signup', builder: (_, _) => const SignupScreen()),
      GoRoute(
        path: '/reset-password',
        builder: (_, _) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: '/new-password',
        builder: (_, _) => const NewPasswordScreen(),
      ),
      GoRoute(path: '/onboarding', builder: (_, _) => const UsernameScreen()),
      GoRoute(path: '/onboarding-sex', builder: (_, _) => const SexScreen()),
      GoRoute(
        path: '/history/:id',
        builder: (_, state) =>
            WorkoutDetailScreen(workoutId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/history/:id/edit',
        builder: (_, state) =>
            EditWorkoutScreen(workoutId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/exercise-progress',
        builder: (_, state) => ExerciseProgressScreen(
          exerciseName: state.uri.queryParameters['name'] ?? '',
          gifUrl: state.uri.queryParameters['gif'],
          subtitle: state.uri.queryParameters['sub'],
        ),
      ),
      GoRoute(
        path: '/routine-builder',
        builder: (_, state) => RoutineBuilderScreen(
          routineId: state.uri.queryParameters['id'],
          initialName: state.uri.queryParameters['name'],
        ),
      ),
      GoRoute(
        path: '/muscle-chart',
        builder: (_, _) => const MuscleChartScreen(),
      ),
      GoRoute(
        path: '/calendar',
        builder: (_, state) =>
            TrainingCalendarScreen(userId: state.uri.queryParameters['user']),
      ),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(
        path: '/exercises',
        builder: (_, _) => const ExerciseBrowserScreen(),
      ),
      GoRoute(
        path: '/profile/edit',
        builder: (_, _) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/find-friends',
        builder: (_, _) => const FindFriendsScreen(),
      ),
      GoRoute(
        path: '/profile/follow-list',
        builder: (_, state) => FollowListScreen(
          userId: state.uri.queryParameters['id'] ?? '',
          type: state.uri.queryParameters['type'] ?? 'followers',
        ),
      ),
      GoRoute(
        path: '/u/:userId',
        builder: (_, state) =>
            ProfileScreen(userId: state.pathParameters['userId']),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            HomeShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/workout',
                builder: (_, _) => const WorkoutScreen(),
                routes: [
                  GoRoute(
                    path: 'active',
                    builder: (_, _) => const ActiveWorkoutScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (_, _) => const ProfileScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/rank',
                builder: (_, _) => const RankScreen(),
                routes: [
                  GoRoute(
                    path: 'muscle',
                    builder: (_, state) => RankMuscleScreen(
                      groupName: state.uri.queryParameters['group'] ?? '',
                      muscleName: state.uri.queryParameters['muscle'] ?? '',
                    ),
                  ),
                  GoRoute(
                    path: 'tiers',
                    builder: (_, _) => const RankTiersScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/logo/logo.png', width: 96, height: 96),
            const SizedBox(height: 16),
            const Text(
              'AlphaLift',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
