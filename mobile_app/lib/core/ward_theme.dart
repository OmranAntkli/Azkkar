import 'package:flutter/material.dart';

enum WardThemePreference { system, light, dark }

extension WardThemePreferenceX on WardThemePreference {
  ThemeMode get mode => switch (this) {
    WardThemePreference.system => ThemeMode.system,
    WardThemePreference.light => ThemeMode.light,
    WardThemePreference.dark => ThemeMode.dark,
  };

  String get label => switch (this) {
    WardThemePreference.system => 'تلقائي',
    WardThemePreference.light => 'فاتح',
    WardThemePreference.dark => 'داكن',
  };
}

class WardTheme {
  static const emerald = Color(0xFF153C35);
  static const deepEmerald = Color(0xFF0F302B);
  static const gold = Color(0xFFC89E57);
  static const lightBackground = Color(0xFFF6F1E7);
  static const lightSurface = Color(0xFFFFFCF5);
  static const darkBackground = Color(0xFF081F1B);
  static const darkSurface = Color(0xFF10342D);

  static ThemeData light() => _build(
    brightness: Brightness.light,
    scheme: const ColorScheme.light(
      primary: emerald,
      onPrimary: Color(0xFFFFFCF5),
      primaryContainer: Color(0xFFDDE9E4),
      onPrimaryContainer: deepEmerald,
      secondary: Color(0xFF876124),
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFF6E4BD),
      onSecondaryContainer: Color(0xFF4A3309),
      surface: lightSurface,
      onSurface: Color(0xFF1C2B27),
      outline: Color(0xFF788A84),
      outlineVariant: Color(0xFFD8E0DC),
      error: Color(0xFFBA1A1A),
    ),
    scaffold: lightBackground,
  );

  static ThemeData dark() => _build(
    brightness: Brightness.dark,
    scheme: const ColorScheme.dark(
      primary: Color(0xFFB8D9CE),
      onPrimary: Color(0xFF08251F),
      primaryContainer: Color(0xFF1B4C42),
      onPrimaryContainer: Color(0xFFD6F4EA),
      secondary: Color(0xFFDFB86F),
      onSecondary: Color(0xFF402D07),
      secondaryContainer: Color(0xFF5A4319),
      onSecondaryContainer: Color(0xFFFFDEA0),
      surface: darkSurface,
      onSurface: Color(0xFFF4ECD9),
      outline: Color(0xFF849791),
      outlineVariant: Color(0xFF36534C),
      error: Color(0xFFFFB4AB),
    ),
    scaffold: darkBackground,
  );

  static ThemeData _build({
    required Brightness brightness,
    required ColorScheme scheme,
    required Color scaffold,
  }) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffold,
      fontFamily: 'NotoKufiArabic',
    );

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        headlineLarge: base.textTheme.headlineLarge?.copyWith(
          fontWeight: FontWeight.w800,
          height: 1.35,
        ),
        headlineMedium: base.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w800,
          height: 1.4,
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          height: 1.45,
        ),
        titleMedium: base.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          height: 1.45,
        ),
        bodyLarge: base.textTheme.bodyLarge?.copyWith(height: 1.75),
        bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.65),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: scaffold,
        foregroundColor: scheme.onSurface,
        titleTextStyle: base.textTheme.titleLarge?.copyWith(
          color: scheme.onSurface,
          fontFamily: 'NotoKufiArabic',
          fontWeight: FontWeight.w800,
        ),
      ),
      cardTheme: CardThemeData(
        margin: EdgeInsets.zero,
        color: scheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 74,
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return base.textTheme.labelMedium?.copyWith(
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w800
                : FontWeight.w600,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        hintStyle: TextStyle(color: scheme.onSurfaceVariant),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        side: BorderSide(color: scheme.outlineVariant),
        labelStyle: base.textTheme.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(
            fontFamily: 'NotoKufiArabic',
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
    );
  }
}
