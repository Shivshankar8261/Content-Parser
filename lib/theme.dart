import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Clean light theme for Content Parser.
/// Blue primary, white background, orange action buttons.
class AppTheme {
  // Core palette
  static const _primary = Color(0xFF1565C0);
  static const _primaryLight = Color(0xFF1E88E5);

  static const _bgBody = Color(0xFFFFFFFF);
  static const _bgCard = Color(0xFFFFFFFF);
  static const _bgSection = Color(0xFFF5F7FA);
  static const _borderColor = Color(0xFFE0E6ED);
  static const _actionOrange = Color(0xFFF57C00);

  static const _textPrimary = Color(0xFF212121);
  static const _textSecondary = Color(0xFF616161);
  static const _textMuted = Color(0xFF9E9E9E);

  // Semantic colors
  static const success = Color(0xFF2E7D32);
  static const successLight = Color(0xFF4CAF50);
  static const warning = Color(0xFFF9A825);
  static const danger = Color(0xFFD32F2F);
  static const purple = Color(0xFF7B1FA2);
  static const purpleLight = Color(0xFF9C27B0);
  static const orange = Color(0xFFF57C00);
  static const pink = Color(0xFFE91E63);
  static const info = Color(0xFF0288D1);

  // Public getters
  static Color get accent => _primary;
  static Color get card => _bgCard;
  static Color get surface => _bgSection;
  static Color get border => _borderColor;
  static Color get textSecondary => _textSecondary;
  static Color get textMuted => _textMuted;
  static Color get textPrimary => _textPrimary;
  static Color get actionOrange => _actionOrange;

  static ThemeData get lightTheme {
    final baseTextTheme = GoogleFonts.interTextTheme();

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: _bgBody,
      colorScheme: const ColorScheme.light(
        primary: _primary,
        secondary: _primaryLight,
        surface: _bgCard,
        error: danger,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: _textPrimary,
        outline: _borderColor,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: _bgBody,
        foregroundColor: _textPrimary,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: _textPrimary,
          letterSpacing: -0.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: _bgCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: _borderColor, width: 1),
        ),
        margin: const EdgeInsets.symmetric(vertical: 6),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: _bgBody,
        selectedItemColor: _primary,
        unselectedItemColor: _textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        selectedLabelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        unselectedLabelStyle: TextStyle(fontSize: 12),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _actionOrange,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: _primary,
          side: const BorderSide(color: _borderColor),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _bgSection,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _borderColor)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _borderColor)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _primary, width: 2)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: TextStyle(color: _textMuted, fontSize: 14),
      ),
      dividerTheme: const DividerThemeData(color: _borderColor, thickness: 1),
      textTheme: baseTextTheme.copyWith(
        headlineLarge: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.w800, color: _textPrimary, letterSpacing: -0.5),
        headlineMedium: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w700, color: _textPrimary, letterSpacing: -0.5),
        titleLarge: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: _textPrimary),
        titleMedium: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: _textPrimary),
        bodyLarge: GoogleFonts.inter(fontSize: 15, color: _textSecondary),
        bodyMedium: GoogleFonts.inter(fontSize: 14, color: _textSecondary),
        bodySmall: GoogleFonts.inter(fontSize: 12, color: _textMuted),
        labelSmall: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: _textMuted, letterSpacing: 0.5),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: _textPrimary,
        contentTextStyle: GoogleFonts.inter(color: Colors.white, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        behavior: SnackBarBehavior.floating,
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: _bgCard,
      ),
    );
  }
}
