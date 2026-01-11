import 'package:flutter/material.dart';

class WashifyColors {
  // Gradient from Screenshot: Cyan to Blue
  static const Color cyan = Color(0xFF00E5FF);
  static const Color myBlue = Color(0xFF2979FF);
  static const Color darkBlue = Color(0xFF0D47A1);
  static const Color primary = Color(0xFF00B4DB); // Added primary color
  
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF00B4DB), Color(0xFF0083B0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Color background = Color(0xFFF7F9FC);
  static const Color textDark = Color(0xFF1A1A1A);
  static const Color textGrey = Color(0xFF888888);
}

class WashifyTheme {
  static ThemeData get theme {
    return ThemeData(
      primarySwatch: Colors.blue,
      scaffoldBackgroundColor: WashifyColors.background,
      fontFamily: 'Inter', // Ensure GoogleFonts.inter() is used or valid font family
      // cardTheme: CardThemeData(...) - Removed to prevent version conflict

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
      ),
    );
  }
}
