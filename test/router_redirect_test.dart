import 'package:flutter_test/flutter_test.dart';

import 'package:alphalift/core/router.dart';
import 'package:alphalift/features/auth/auth_controller.dart';

void main() {
  group('signed out', () {
    test('can stay on login, signup and reset password', () {
      for (final location in ['/login', '/signup', '/reset-password']) {
        expect(authRedirect(AppAuthStatus.signedOut, location), isNull);
      }
    });

    test('is sent to login from protected pages', () {
      for (final location in ['/home', '/workout', '/profile', '/rank']) {
        expect(authRedirect(AppAuthStatus.signedOut, location), '/login');
      }
    });

    test('cannot open the new password page without a recovery link', () {
      expect(
        authRedirect(AppAuthStatus.signedOut, '/new-password'),
        '/login',
      );
    });
  });

  group('password recovery', () {
    test('is locked to the new password page', () {
      expect(
        authRedirect(AppAuthStatus.passwordRecovery, '/new-password'),
        isNull,
      );
      expect(
        authRedirect(AppAuthStatus.passwordRecovery, '/home'),
        '/new-password',
      );
      expect(
        authRedirect(AppAuthStatus.passwordRecovery, '/login'),
        '/new-password',
      );
    });
  });

  group('onboarding', () {
    test('missing username goes to username page', () {
      expect(authRedirect(AppAuthStatus.needsUsername, '/home'), '/onboarding');
      expect(authRedirect(AppAuthStatus.needsUsername, '/onboarding'), isNull);
    });

    test('missing weight goes to weight page', () {
      expect(
        authRedirect(AppAuthStatus.needsWeight, '/home'),
        '/onboarding-weight',
      );
      expect(
        authRedirect(AppAuthStatus.needsWeight, '/onboarding-weight'),
        isNull,
      );
    });
  });

  group('ready', () {
    test('leaves login, onboarding, splash and new password for home', () {
      for (final location in [
        '/login',
        '/signup',
        '/reset-password',
        '/onboarding',
        '/onboarding-weight',
        '/splash',
        '/new-password',
      ]) {
        expect(authRedirect(AppAuthStatus.ready, location), '/home');
      }
    });

    test('can stay on normal pages', () {
      for (final location in ['/home', '/workout', '/profile', '/settings']) {
        expect(authRedirect(AppAuthStatus.ready, location), isNull);
      }
    });
  });

  test('loading shows only the splash screen', () {
    expect(authRedirect(AppAuthStatus.loading, '/splash'), isNull);
    expect(authRedirect(AppAuthStatus.loading, '/home'), '/splash');
  });
}
