import 'package:flutter/material.dart';

ThemeData buildDarkTheme() {
  return ThemeData.dark(useMaterial3: true).copyWith(
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF65D1FF),
      secondary: Color(0xFF59E4A8),
      surface: Color(0xFF0E2334),
    ),
    scaffoldBackgroundColor: const Color(0xFF0B2234),
    cardColor: const Color(0xFF132B3E),
    appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF0B2234)),
    navigationBarTheme: const NavigationBarThemeData(backgroundColor: Color(0xFF10283B)),
  );
}

