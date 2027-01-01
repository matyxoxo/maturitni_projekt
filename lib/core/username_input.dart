import 'package:flutter/services.dart';

/// Pole pro prezdivku: male pismena bez diakritiky, cisla, "." a "_"
/// (jako na Instagramu). Velka pismena se hned prevedou na mala a ostatni
/// znaky se vubec nezapisou.
final List<TextInputFormatter> usernameInputFormatters = [
  TextInputFormatter.withFunction(
    (oldValue, newValue) =>
        newValue.copyWith(text: newValue.text.toLowerCase()),
  ),
  FilteringTextInputFormatter.allow(RegExp(r'[a-z0-9._]')),
  LengthLimitingTextInputFormatter(20),
];
