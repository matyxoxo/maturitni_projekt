import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Je chyba zpusobena chybejicim spojenim?
bool isNetworkError(Object error) {
  if (error is TimeoutException || error is AuthRetryableFetchException) {
    return true;
  }
  final text = error.toString();
  return text.contains('SocketException') ||
      text.contains('ClientException') ||
      text.contains('Failed host lookup') ||
      text.contains('TimeoutException') ||
      text.contains('Connection');
}

/// Srozumitelna hlaska pro uzivatele misto surove vyjimky.
///
/// Surovy text (napr. "ClientException with SocketException: Failed host
/// lookup") uzivateli nic neřekne a muze odhalit interni detaily.
String friendlyError(Object error) {
  if (isNetworkError(error)) return _offline;
  return 'Something went wrong. Please try again.';
}

/// Hlaska k akci, ktera selhala (napr. "Could not delete the workout.").
/// Bez pripojeni rekne radeji to, protoze je to skutecny duvod.
String failureMessage(Object error, String action) {
  if (isNetworkError(error)) return _offline;
  return '$action Please try again.';
}

/// Prelozi chybu prihlaseni / registrace / hesla z Supabase na srozumitelnou
/// hlasku. Surovy anglicky text serveru (napr. "missing email or phone")
/// uzivateli nic neřekne.
String authErrorMessage(AuthException error) {
  if (isNetworkError(error)) return _offline;
  final code = error.code ?? '';
  final text = error.message.toLowerCase();

  if (code == 'invalid_credentials' || text.contains('invalid login')) {
    return 'Wrong email or password.';
  }
  if (code == 'email_not_confirmed' || text.contains('not confirmed')) {
    return 'Please confirm your email first.';
  }
  if (code == 'user_already_exists' ||
      code == 'email_exists' ||
      text.contains('already registered')) {
    return 'An account with this email already exists.';
  }
  if (code == 'weak_password' || text.contains('at least')) {
    return 'Password must be at least 6 characters.';
  }
  if (code == 'same_password') {
    return 'Choose a different password.';
  }
  if (code == 'email_address_invalid' ||
      code == 'validation_failed' ||
      text.contains('invalid format') ||
      text.contains('missing email')) {
    return 'Enter a valid email address.';
  }
  if (code.contains('rate_limit') || text.contains('rate limit')) {
    return 'Too many attempts. Try again later.';
  }
  if (code == 'signup_disabled' || text.contains('signups not allowed')) {
    return 'Sign up is currently unavailable.';
  }
  if (code == 'session_expired' ||
      code == 'otp_expired' ||
      text.contains('expired')) {
    return 'The link has expired. Request a new one.';
  }
  return 'Something went wrong. Please try again.';
}

/// Jedna `@`, domena z pismen/cisel/pomlcek (bez pomlcky na kraji labelu)
/// a koncovka alespon ze dvou pismen.
final _emailPattern = RegExp(
  r'^[A-Za-z0-9.!#$%&*+/=?^_`{|}~-]+@([A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?\.)+[A-Za-z]{2,}$',
);

/// Zkontroluje e-mail; vrati hlasku, nebo null kdyz je v poradku.
String? validateEmail(String email) {
  final value = email.trim();
  if (value.isEmpty) return 'Enter your email.';
  if (value.length > 254 ||
      value.contains('..') ||
      !_emailPattern.hasMatch(value)) {
    return 'Enter a valid email address.';
  }
  return null;
}

/// Zkontroluje prezdivku; vrati hlasku, nebo null kdyz je v poradku.
String? validateUsername(String username) {
  final value = username.trim();
  if (value.length < 3 || value.length > 20) {
    return 'Username must be 3-20 characters.';
  }
  if (!RegExp(r'^[a-z0-9._]+$').hasMatch(value)) {
    return 'Use only lowercase letters, numbers, "." and "_".';
  }
  if (value.startsWith('.') || value.endsWith('.')) {
    return 'Username cannot start or end with a ".".';
  }
  if (value.contains('..')) {
    return 'Username cannot contain two "." in a row.';
  }
  return null;
}

const _offline = 'No internet connection. Please try again.';
