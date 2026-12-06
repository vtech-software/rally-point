import 'package:flutter/material.dart';

class RP {
  static const bg = Color(0xFF101820);
  static const surface = Color(0xFF1B2730);
  static const border = Color(0xFF2E3D47);
  static const text = Color(0xFFEEF1EC);
  static const muted = Color(0xFFA9B4AE);
  static const amber = Color(0xFFF2A541);
  static const amberTint = Color(0xFF2A2418);
  static const navBg = Color(0xFF0C1318);

  static const radius = 16.0;
}

ThemeData buildTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: RP.bg,
    colorScheme: const ColorScheme.dark(
      primary: RP.amber,
      onPrimary: RP.bg,
      secondary: RP.amber,
      onSecondary: RP.bg,
      surface: RP.surface,
      onSurface: RP.text,
      error: Color(0xFFFF8A80),
    ),
    textTheme: base.textTheme.apply(bodyColor: RP.text, displayColor: RP.text),
    appBarTheme: const AppBarTheme(
      backgroundColor: RP.bg,
      foregroundColor: RP.text,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: RP.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(RP.radius)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: RP.bg,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: RP.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: RP.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: RP.amber),
      ),
      labelStyle: const TextStyle(color: RP.muted),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: RP.amber,
        foregroundColor: RP.bg,
        minimumSize: const Size(48, 52),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: RP.text,
        side: const BorderSide(color: RP.border),
        minimumSize: const Size(48, 52),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: RP.navBg,
      indicatorColor: RP.amberTint,
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
          color: s.contains(WidgetState.selected) ? RP.amber : RP.muted)),
      labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: s.contains(WidgetState.selected) ? RP.amber : RP.muted)),
    ),
    dividerColor: RP.border,
  );
}
