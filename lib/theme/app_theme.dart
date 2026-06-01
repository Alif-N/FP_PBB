import 'package:flutter/material.dart';

/// SIGAP color palette — navy + royal blue (sesuai mockup).
class AppColors {
  // Brand blues
  static const Color primary = Color(0xFF1D4ED8); // royal blue (tombol, aktif)
  static const Color primaryDark = Color(0xFF15347A); // navy (header/gradien)
  static const Color navy = Color(0xFF1B3A6B); // navy header mockup
  static const Color primarySoft = Color(0xFFE7EEFB); // biru sangat muda

  // Surfaces & text
  static const Color scaffold = Color(0xFFF3F6FC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF0F1B2D);
  static const Color textMuted = Color(0xFF64748B);
  static const Color fieldFill = Color(0xFFEEF2F9);
  static const Color border = Color(0xFFE2E8F0);

  // Status
  static const Color error = Color(0xFFDC2626);
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF0EA5E9);

  /// Warna berdasarkan kekuatan gempa (skala Richter).
  static Color magnitude(double m) {
    if (m >= 6.0) return const Color(0xFFB91C1C); // merah tua — besar
    if (m >= 5.0) return const Color(0xFFEA580C); // oranye — kuat
    if (m >= 4.0) return warning; // amber — sedang
    return success; // hijau — ringan
  }

  /// Gradien navy untuk header & banner.
  static const LinearGradient navyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1B3A6B), Color(0xFF15347A)],
  );

  /// Gradien royal blue untuk tombol/aksen.
  static const LinearGradient blueGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
  );
}

class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.scaffold,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      surface: AppColors.surface,
      brightness: Brightness.light,
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.bold,
        color: AppColors.textDark,
      ),
      bodyMedium: TextStyle(fontSize: 14, color: AppColors.textMuted),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.fieldFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        elevation: 0,
      ),
    ),
  );
}
