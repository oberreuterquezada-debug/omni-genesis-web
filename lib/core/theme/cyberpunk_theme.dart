// =============================================================================
// OMNI-GÉNESIS — CyberpunkTheme
// Paleta cian cyberpunk con Space Grotesk
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CyberpunkTheme {
  CyberpunkTheme._();

  // -------- Paleta cian cyberpunk --------
  static const Color cian          = Color(0xFF00F5FF);
  static const Color cianDim       = Color(0xFF00C8D4);
  static const Color cianGlow      = Color(0x3300F5FF);
  static const Color bgDeep        = Color(0xFF050D14);
  static const Color bgCard        = Color(0xFF0A1E28);
  static const Color bgCardDim     = Color(0xFF061820);
  static const Color borderCian    = Color(0x3300F5FF);
  static const Color textPrimary   = Color(0xFFE0FAFF);
  static const Color textSecondary = Color(0xFF8AB8C0);
  static const Color textMuted     = Color(0xFF3A6470);

  static ThemeData get theme => ThemeData(
    scaffoldBackgroundColor: bgDeep,
    colorScheme: const ColorScheme.dark(
      primary: cian,
      surface: bgCard,
      onPrimary: bgDeep,
      onSurface: textPrimary,
    ),
    textTheme: GoogleFonts.spaceGroteskTextTheme().apply(
      bodyColor: textPrimary,
      displayColor: textPrimary,
    ),
    useMaterial3: true,
  );
}
