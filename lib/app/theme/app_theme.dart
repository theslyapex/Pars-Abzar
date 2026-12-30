import 'package:flutter/material.dart';

class AppTheme {
  static const _seed = Color(0xFF168A72);
  static const _fontFamily = 'Estedad';

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );
    final isLight = brightness == Brightness.light;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
      fontFamily: _fontFamily,
      scaffoldBackgroundColor:
          isLight ? const Color(0xFFF6F8F7) : const Color(0xFF111816),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: _fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontFamily: _fontFamily),
        displayMedium: TextStyle(fontFamily: _fontFamily),
        displaySmall: TextStyle(fontFamily: _fontFamily),
        headlineLarge: TextStyle(fontFamily: _fontFamily),
        headlineMedium: TextStyle(fontFamily: _fontFamily),
        headlineSmall: TextStyle(fontFamily: _fontFamily),
        titleLarge: TextStyle(fontFamily: _fontFamily),
        titleMedium: TextStyle(fontFamily: _fontFamily),
        titleSmall: TextStyle(fontFamily: _fontFamily),
        bodyLarge: TextStyle(fontFamily: _fontFamily),
        bodyMedium: TextStyle(fontFamily: _fontFamily),
        bodySmall: TextStyle(fontFamily: _fontFamily),
        labelLarge: TextStyle(fontFamily: _fontFamily),
        labelMedium: TextStyle(fontFamily: _fontFamily),
        labelSmall: TextStyle(fontFamily: _fontFamily),
      ),
      cardTheme: CardTheme(
        elevation: 0,
        color: isLight ? Colors.white : const Color(0xFF1B2421),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}
