// =============================================================================
// OMNI-GÉNESIS — ThemeData Deep-Tech
// Dark-only. No "light mode" clínicamente justificable.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';

class AppTheme {
  AppTheme._();

  /// Tema principal — único tema autorizado para el Nodo Cero.
  static ThemeData get deepTech {
    final base = ThemeData.dark(useMaterial3: true);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.deepSpace,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primaryCyan,
        onPrimary: AppColors.textOnAccent,
        secondary: AppColors.bioViolet,
        onSecondary: AppColors.textPrimary,
        surface: AppColors.voidSurface,
        onSurface: AppColors.textPrimary,
        error: AppColors.stateCritical,
        onError: AppColors.textPrimary,
        outline: AppColors.panelOutline,
      ),

      // Tipografía militar / HUD — Orbitron para titulares, Rajdhani fallback.
      textTheme: _buildTextTheme(base.textTheme),

      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
        ),
        iconTheme: IconThemeData(color: AppColors.primaryCyan),
        centerTitle: false,
      ),

      cardTheme: CardThemeData(
        color: AppColors.voidSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          side: const BorderSide(
            color: AppColors.panelOutline,
            width: AppDimensions.strokeThin,
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.panelElevated,
        hintStyle: GoogleFonts.rajdhani(
          color: AppColors.textMuted,
          letterSpacing: 1.2,
        ),
        labelStyle: GoogleFonts.rajdhani(
          color: AppColors.textSecondary,
          letterSpacing: 2.0,
          fontWeight: FontWeight.w500,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.md,
          vertical: AppDimensions.md,
        ),
        border: _outlineBorder(AppColors.panelOutline),
        enabledBorder: _outlineBorder(AppColors.panelOutline),
        focusedBorder: _outlineBorder(AppColors.primaryCyan, width: 1.5),
        errorBorder: _outlineBorder(AppColors.stateCritical),
        focusedErrorBorder: _outlineBorder(AppColors.stateCritical, width: 1.5),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryCyan,
          foregroundColor: AppColors.textOnAccent,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.xl,
            vertical: AppDimensions.md,
          ),
          textStyle: GoogleFonts.orbitron(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 3.0,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryCyan,
          side: const BorderSide(
            color: AppColors.primaryCyan,
            width: AppDimensions.strokeThin,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.lg,
            vertical: AppDimensions.md,
          ),
          textStyle: GoogleFonts.orbitron(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 2.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          ),
        ),
      ),

      dividerTheme: const DividerThemeData(
        color: AppColors.panelOutline,
        thickness: AppDimensions.strokeHairline,
        space: AppDimensions.md,
      ),
    );
  }

  static OutlineInputBorder _outlineBorder(Color color, {double width = 1.0}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  static TextTheme _buildTextTheme(TextTheme base) {
    final orbitron = GoogleFonts.orbitronTextTheme(base);
    final rajdhani = GoogleFonts.rajdhaniTextTheme(base);

    return TextTheme(
      // Headings — Orbitron (militar/HUD)
      displayLarge: orbitron.displayLarge?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w900,
        letterSpacing: 4.0,
      ),
      displayMedium: orbitron.displayMedium?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 3.0,
      ),
      headlineLarge: orbitron.headlineLarge?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 2.5,
      ),
      headlineMedium: orbitron.headlineMedium?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 2.0,
      ),
      titleLarge: orbitron.titleLarge?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 2.0,
      ),
      titleMedium: orbitron.titleMedium?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w500,
        letterSpacing: 1.8,
      ),
      // Body — Rajdhani (condensed, legible en HUD)
      bodyLarge: rajdhani.bodyLarge?.copyWith(
        color: AppColors.textPrimary,
        letterSpacing: 0.5,
      ),
      bodyMedium: rajdhani.bodyMedium?.copyWith(
        color: AppColors.textSecondary,
        letterSpacing: 0.5,
      ),
      bodySmall: rajdhani.bodySmall?.copyWith(
        color: AppColors.textMuted,
        letterSpacing: 1.2,
      ),
      labelLarge: orbitron.labelLarge?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 2.5,
      ),
      labelMedium: orbitron.labelMedium?.copyWith(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w500,
        letterSpacing: 2.0,
      ),
      labelSmall: orbitron.labelSmall?.copyWith(
        color: AppColors.textMuted,
        fontWeight: FontWeight.w500,
        letterSpacing: 1.8,
      ),
    );
  }
}
