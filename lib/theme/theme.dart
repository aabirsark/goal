import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Main Colors
  static const Color _seedColor = Color(0xFF6C63FF); // Modern Indigo
  static const Color _secondaryColor = Color(0xFF03DAC6); // Teal accent

  // Status Colors
  static const Color statusInProgress = Color(0xFF8B80F9); // Periwinkle Blue
  static const Color statusInReview = Color(0xFFEFB6F7); // Light Pink
  static const Color statusOnHold = Color(0xFFFDCB6E); // Soft Orange
  static const Color statusCompleted = Color(0xFF55EFC4); // Mint Green
  static const Color statusToDo = Color(0xFFE0E0E0); // Light Grey for To Do

  // Priority Colors
  static const Color priorityHigh = Color(0xFFFF7675); // Salmon Red
  static const Color priorityMedium = Color(0xFFFDCB6E); // Soft Orange
  static const Color priorityLow = Color(0xFF55EFC4); // Mint Green

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _seedColor,
        brightness: Brightness.light,
        secondary: _secondaryColor,
        surface: Colors.white,
        background: const Color(0xFFF8F0FF), // Light Lavender background
      ),
      scaffoldBackgroundColor: const Color(
        0xFFF8F0FF,
      ), // Light Lavender background
      textTheme: GoogleFonts.outfitTextTheme(ThemeData.light().textTheme),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
        titleTextStyle: TextStyle(
          color: Colors.black,
          fontSize: 24,
          fontWeight: FontWeight.bold,
          fontFamily: 'Outfit',
        ),
      ),
      cardTheme: CardTheme(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        clipBehavior: Clip.antiAlias,
        color: Colors.white,
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        side: BorderSide.none,
        labelStyle: const TextStyle(fontWeight: FontWeight.w500),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _seedColor,
        brightness: Brightness.dark,
        secondary: _secondaryColor,
        surface: const Color(0xFF1E1E2C),
      ),
      scaffoldBackgroundColor: const Color(0xFF121212),
      textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.bold,
          fontFamily: 'Outfit',
        ),
      ),
      cardTheme: CardTheme(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        clipBehavior: Clip.antiAlias,
        color: const Color(0xFF2A2D3E),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        side: BorderSide.none,
      ),
    );
  }
}
