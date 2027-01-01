import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:alphalift/core/errors.dart';

void main() {
  test('network errors become a connection message', () {
    expect(
      friendlyError(Exception('ClientException with SocketException: x')),
      contains('No internet'),
    );
    expect(friendlyError(TimeoutException('slow')), contains('No internet'));
  });

  test('unknown errors do not leak internal details', () {
    final text = friendlyError(StateError('secret table name'));
    expect(text, 'Something went wrong. Please try again.');
    expect(text, isNot(contains('secret')));
  });

  test('auth errors are translated instead of showing server text', () {
    expect(
      authErrorMessage(const AuthException('Invalid login credentials')),
      'Wrong email or password.',
    );
    expect(
      authErrorMessage(const AuthException('missing email or phone')),
      'Enter a valid email address.',
    );
    expect(
      authErrorMessage(const AuthException('User already registered')),
      contains('already exists'),
    );
    expect(
      authErrorMessage(const AuthException('boom internal')),
      'Something went wrong. Please try again.',
    );
  });

  test('email validation', () {
    expect(validateEmail('  '), 'Enter your email.');
    expect(validateEmail('abc'), 'Enter a valid email address.');
    expect(validateEmail('a@b.cz'), isNull);
    expect(validateEmail(' Jan.Novak+x@mail.seznam.cz '), isNull);
    for (final bad in [
      'a@b.c',
      'jan@seznam..cz',
      'jan@-seznam.cz',
      'jan@seznam',
      'jan @seznam.cz',
      '@seznam.cz',
      'jan@@seznam.cz',
      '${'a' * 250}@b.cz',
    ]) {
      expect(validateEmail(bad), 'Enter a valid email address.', reason: bad);
    }
  });

  test('failureMessage names the action unless offline', () {
    expect(
      failureMessage(StateError('x'), 'Could not save.'),
      'Could not save. Please try again.',
    );
    expect(
      failureMessage(TimeoutException('x'), 'Could not save.'),
      contains('No internet'),
    );
  });

  test('username validation', () {
    expect(validateUsername('ab'), isNotNull);
    expect(validateUsername('a' * 21), isNotNull);
    expect(validateUsername('john doe'), contains('lowercase letters'));
    expect(validateUsername('John'), isNotNull);
    expect(validateUsername('jan.novak_9'), isNull);
    expect(validateUsername('.jan'), contains('start or end'));
    expect(validateUsername('jan.'), contains('start or end'));
    expect(validateUsername('ja..n'), contains('two'));
    expect(validateUsername('john@x'), isNotNull);
    expect(validateUsername('john_doe.9'), isNull);
  });
}
