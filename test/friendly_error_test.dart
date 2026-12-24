import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:alphalift/core/errors.dart';

void main() {
  test('network errors become a connection message', () {
    expect(
      friendlyError(Exception('ClientException with SocketException: x')),
      contains('No connection'),
    );
    expect(friendlyError(TimeoutException('slow')), contains('No connection'));
  });

  test('unknown errors do not leak internal details', () {
    final text = friendlyError(StateError('secret table name'));
    expect(text, 'Something went wrong. Please try again.');
    expect(text, isNot(contains('secret')));
  });
}
