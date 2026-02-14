import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Paleta HUD Futurista
  static const Color primary = Color(0xFF00F2FF); // Cyan Neón
  static const Color secondary = Color(
    0xFF7000FF,
  ); // Violeta Neón (para contrastes)
  static const Color error = Color(0xFFFF2A6D); // Rojo Cyberpunk
  static const Color warning = Color(0xFFFFD300); // Amarillo Ámbar

  static const Color background = Color(0xFF050B14); // Negro profundo azulado
  static const Color surface = Color(0xFF0D1625); // Gris azulado oscuro
  static const Color surfaceLight = Color(
    0xFF1E2A3F,
  ); // Para hovers o tarjetas secundarias

  static const Color textHighEmphasis = Color(0xFFE0E6ED);
  static const Color textMediumEmphasis = Color(0xFF94A3B8);
}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: AppColors.primary,

      // Configuración de Texto (Orbitron)
      textTheme: GoogleFonts.orbitronTextTheme().apply(
        bodyColor: AppColors.textHighEmphasis,
        displayColor: AppColors.primary,
      ),

      // Configuración de AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.orbitron(
          color: AppColors.primary,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
        iconTheme: const IconThemeData(color: AppColors.primary),
      ),

      // Inputs (TextFields)
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: AppColors.textMediumEmphasis.withValues(alpha: 0.3),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: AppColors.primary.withValues(alpha: 0.3),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        labelStyle: const TextStyle(color: AppColors.textMediumEmphasis),
        hintStyle: TextStyle(
          color: AppColors.textMediumEmphasis.withValues(alpha: 0.5),
        ),
      ),

      // Botones Elevados
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor:
              Colors.black, // Texto negro sobre cyan para contraste
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ),

      // Botones Flotantes (FAB)
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.black,
      ),

      // SnackBar theme
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surface,
        contentTextStyle: const TextStyle(color: AppColors.textHighEmphasis),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: AppColors.primary),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
