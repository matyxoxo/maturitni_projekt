import 'package:flutter/material.dart';

/// Barvy jednoho rezimu (tmavy / svetly).
class _Palette {
  const _Palette({
    required this.brightness,
    required this.bg,
    required this.surface,
    required this.surfaceHigh,
    required this.surfaceHighest,
    required this.outline,
    required this.textMuted,
    required this.accentBright,
    required this.cyan,
    required this.ink,
  });

  final Brightness brightness;
  final Color bg;
  final Color surface;
  final Color surfaceHigh;
  final Color surfaceHighest;
  final Color outline;
  final Color textMuted;
  final Color accentBright;
  final Color cyan;

  /// Hlavni barva textu a ikon (bila / skoro cerna).
  final Color ink;

  /// Zaklad pro jemne okraje, deliciky a podbarveni (alpha se dolad uje).
  Color get overlay =>
      brightness == Brightness.dark ? Colors.white : Colors.black;

  static const dark = _Palette(
    brightness: Brightness.dark,
    bg: Color(0xFF000000),
    surface: Color(0xFF0B0F17),
    surfaceHigh: Color(0xFF131A26),
    surfaceHighest: Color(0xFF1B2433),
    outline: Color(0xFF232C3B),
    textMuted: Color(0xFF9AA5B5),
    accentBright: Color(0xFF5B9CFF),
    cyan: Color(0xFF43D9FF),
    ink: Colors.white,
  );

  static const light = _Palette(
    brightness: Brightness.light,
    bg: Color(0xFFF3F5F9),
    surface: Color(0xFFFFFFFF),
    surfaceHigh: Color(0xFFEDF0F5),
    surfaceHighest: Color(0xFFE1E6EE),
    outline: Color(0xFFD3DAE5),
    textMuted: Color(0xFF5B6678),
    accentBright: Color(0xFF1D62E0),
    cyan: Color(0xFF0A86A8),
    ink: Color(0xFF0B0F17),
  );
}

/// Centrální barevnost a témata AlphaLiftu.
///
/// Paleta: hluboká černá + elektrická modrá (tmavý režim) a bílá + stejná
/// modrá (světlý režim). Všechny obrazovky tahají barvy odsud. Barvy, které
/// se mezi režimy liší, jsou gettery podle [brightness]; po přepnutí režimu
/// aplikace znovu sestaví celý strom (viz `app.dart`).
class AppTheme {
  AppTheme._();

  /// Aktualne pouzity rezim. Nastavuje ho `AlphaLiftApp` pred sestavenim
  /// stromu.
  static Brightness brightness = Brightness.dark;

  static _Palette get _p =>
      brightness == Brightness.dark ? _Palette.dark : _Palette.light;

  // ---------- Barvy ----------
  static const accent = Color(0xFF2F7BFF);
  static Color get accentBright => _p.accentBright;
  static Color get cyan => _p.cyan;

  static Color get bg => _p.bg;
  static Color get surface => _p.surface;
  static Color get surfaceHigh => _p.surfaceHigh;
  static Color get surfaceHighest => _p.surfaceHighest;
  static Color get outline => _p.outline;

  static Color get textMuted => _p.textMuted;
  static const success = Color(0xFF3DDC97);
  static const danger = Color(0xFFFF5C6C);

  /// Hlavni barva textu / ikon (na tmavem bila, na svetlem skoro cerna).
  static Color get ink => _p.ink;

  /// Zaklad pro jemne okraje a podbarveni: bila na tmavem, cerna na svetlem.
  static Color get overlay => _p.overlay;

  // ---------- Gradienty ----------
  static LinearGradient get heroGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [_p.surface, _p.surface],
  );

  static const accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2F7BFF), Color(0xFF2F7BFF)],
  );

  static const barGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF2F7BFF), Color(0xFF2F7BFF)],
  );

  static const avatarColors = <Color>[
    Color(0xFF3D8BFF),
    Color(0xFF5B6CFF),
    Color(0xFF2FA8FF),
    Color(0xFF6D7DFF),
    Color(0xFF2C4A8A),
    Color(0xFF42526B),
  ];

  static Color avatarColor(String name) =>
      avatarColors[name.hashCode.abs() % avatarColors.length];

  // ---------- Téma ----------
  static final ThemeData dark = _build(_Palette.dark);
  static final ThemeData light = _build(_Palette.light);

  static ThemeData _build(_Palette p) {
    final bg = p.bg;
    final surface = p.surface;
    final surfaceHigh = p.surfaceHigh;
    final surfaceHighest = p.surfaceHighest;
    final outline = p.outline;
    final textMuted = p.textMuted;
    final accentBright = p.accentBright;
    final cyan = p.cyan;
    final isDark = p.brightness == Brightness.dark;

    final scheme = ColorScheme(
      brightness: p.brightness,
      primary: accent,
      onPrimary: Colors.white,
      primaryContainer: isDark
          ? const Color(0xFF12213D)
          : const Color(0xFFDCE8FF),
      onPrimaryContainer: isDark
          ? const Color(0xFFD8E6FF)
          : const Color(0xFF0B2A66),
      secondary: cyan,
      onSecondary: isDark ? Colors.black : Colors.white,
      secondaryContainer: isDark
          ? const Color(0xFF16263E)
          : const Color(0xFFD9EEF6),
      onSecondaryContainer: isDark
          ? const Color(0xFFCFE2FF)
          : const Color(0xFF083A4C),
      error: danger,
      onError: Colors.white,
      surface: bg,
      onSurface: p.ink,
      onSurfaceVariant: textMuted,
      outline: outline,
      outlineVariant: surfaceHighest,
      surfaceContainerLowest: isDark
          ? const Color(0xFF000000)
          : const Color(0xFFFFFFFF),
      surfaceContainerLow: isDark
          ? const Color(0xFF05070B)
          : const Color(0xFFF8F9FC),
      surfaceContainer: surface,
      surfaceContainerHigh: surfaceHigh,
      surfaceContainerHighest: surfaceHighest,
    );

    final onSurface = scheme.onSurface;
    final baseText = ThemeData(
      brightness: p.brightness,
      useMaterial3: true,
    ).textTheme.apply(bodyColor: onSurface, displayColor: onSurface);

    return ThemeData(
      useMaterial3: true,
      brightness: p.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      splashFactory: InkRipple.splashFactory,
      textTheme: baseText.copyWith(
        headlineMedium: baseText.headlineMedium?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -1,
        ),
        titleLarge: baseText.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
        titleMedium: baseText.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 64,
        iconTheme: IconThemeData(color: onSurface),
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: p.overlay.withValues(alpha: isDark ? 0.08 : 0.12)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: p.overlay.withValues(alpha: isDark ? 0.07 : 0.12),
        thickness: 1,
        space: 1,
      ),
      iconTheme: IconThemeData(color: onSurface.withValues(alpha: 0.88)),
      listTileTheme: ListTileThemeData(
        iconColor: textMuted,
        textColor: onSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceHigh,
        hintStyle: TextStyle(color: textMuted, fontSize: 14),
        labelStyle: TextStyle(color: textMuted),
        prefixIconColor: textMuted,
        suffixIconColor: textMuted,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: p.overlay.withValues(alpha: isDark ? 0.07 : 0.18)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: danger, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          // Pozor: Size.fromHeight = nekonečná šířka. Je to záměr pro
          // full-width tlačítka v Column/ListView. V Row vždy nastav
          // vlastní konečný minimumSize!
          minimumSize: const Size.fromHeight(52),
          backgroundColor: accent,
          foregroundColor: Colors.white,
          disabledBackgroundColor: accent.withValues(alpha: 0.3),
          disabledForegroundColor: Colors.white.withValues(alpha: 0.6),
          elevation: 0,
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: onSurface,
          minimumSize: const Size.fromHeight(52),
          side: BorderSide(color: p.overlay.withValues(alpha: isDark ? 0.12 : 0.3)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accentBright,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(
            onSurface.withValues(alpha: 0.85),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: accent.withValues(alpha: 0.18),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? accentBright : textMuted,
            size: 24,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? accentBright : textMuted,
          );
        }),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: accent,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surfaceHighest,
        contentTextStyle: TextStyle(
          color: onSurface,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        actionTextColor: accentBright,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: p.overlay.withValues(alpha: 0.06)),
        ),
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: onSurface,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: surfaceHigh,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: p.overlay.withValues(alpha: 0.06)),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: accent,
        linearTrackColor: surfaceHigh,
        circularTrackColor: surfaceHigh,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceHigh,
        selectedColor: accent,
        disabledColor: surfaceHigh,
        checkmarkColor: Colors.white,
        showCheckmark: false,
        labelStyle: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: textMuted,
        ),
        secondaryLabelStyle: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
        side: BorderSide(color: p.overlay.withValues(alpha: 0.07)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          visualDensity: VisualDensity.compact,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return accent;
            return surfaceHigh;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return Colors.white;
            return textMuted;
          }),
          side: WidgetStatePropertyAll(
            BorderSide(color: p.overlay.withValues(alpha: 0.07)),
          ),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: accent,
        selectionColor: accent.withValues(alpha: 0.3),
        selectionHandleColor: accent,
      ),
    );
  }
}
