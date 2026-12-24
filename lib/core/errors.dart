import 'dart:async';

/// Srozumitelna hlaska pro uzivatele misto surove vyjimky.
///
/// Surovy text (napr. "ClientException with SocketException: Failed host
/// lookup") uzivateli nic neřekne a muze odhalit interni detaily.
String friendlyError(Object error) {
  if (error is TimeoutException) return _offline;
  final text = error.toString();
  if (text.contains('SocketException') ||
      text.contains('ClientException') ||
      text.contains('Failed host lookup') ||
      text.contains('TimeoutException') ||
      text.contains('Connection')) {
    return _offline;
  }
  return 'Something went wrong. Please try again.';
}

const _offline = 'No connection. Check your internet and try again.';
