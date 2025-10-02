import 'package:flutter/material.dart';

ThemeData buildDarkTheme() {
  const Color navy = Color(0xFF0F2A43);
  const Color card = Color(0xFF173552);
  const Color accent = Color(0xFF00E5A8);
  const Color yellow = Color(0xFFFFC85C);
  const Color red = Color(0xFFFF5D5D);

  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: navy,
    colorScheme: base.colorScheme.copyWith(
      primary: accent,
      secondary: yellow,
      error: red,
      surface: card,
      onSurface: Colors.white,
      onPrimary: Colors.black,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: navy,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.white),
      titleTextStyle: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
    ),
    cardTheme: const CardTheme(
      color: card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
    ),
    chipTheme: const ChipThemeData(
      color: WidgetStatePropertyAll(card),
      side: BorderSide.none,
      labelStyle: TextStyle(color: Colors.white),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: accent,
      foregroundColor: Colors.black,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: card,
      border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16)), borderSide: BorderSide.none),
    ),
  );
}
