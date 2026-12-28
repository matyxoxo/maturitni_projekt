import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme.dart';

/// Volba vzhledu ulozena v telefonu: podle systemu, svetly nebo tmavy.
///
/// Nacita se pred spustenim aplikace ([ThemeModeStore.load]), aby se hned
/// od prvniho snimku zobrazila spravna barevnost a neblikla tmava.
class ThemeModeStore {
  const ThemeModeStore._();

  static const _key = 'theme_mode';

  /// Hodnota nactena pri startu (do nacteni vychozi = podle systemu).
  static ThemeMode initial = ThemeMode.system;

  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      initial = parse(prefs.getString(_key));
    } catch (_) {
      initial = ThemeMode.system;
    }
  }

  static Future<void> save(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, mode.name);
  }

  static ThemeMode parse(String? value) => ThemeMode.values.firstWhere(
    (mode) => mode.name == value,
    orElse: () => ThemeMode.system,
  );
}

/// Zvoleny rezim vzhledu.
final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeModeStore.initial;

  Future<void> set(ThemeMode mode) async {
    state = mode;
    try {
      await ThemeModeStore.save(mode);
    } catch (_) {
      // Vzhled se zmeni i bez ulozeni, jen po restartu se nezapamatuje.
    }
  }
}

/// Jaky vzhled se ma opravdu pouzit (rezim "podle systemu" se prelozi).
Brightness resolveBrightness(ThemeMode mode, Brightness platform) =>
    switch (mode) {
      ThemeMode.light => Brightness.light,
      ThemeMode.dark => Brightness.dark,
      ThemeMode.system => platform,
    };

/// Nastavi vzhled pro [AppTheme] hned pri startu, pred prvnim snimkem.
void applyInitialBrightness(Brightness platform) {
  AppTheme.brightness = resolveBrightness(ThemeModeStore.initial, platform);
}
