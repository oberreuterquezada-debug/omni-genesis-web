// =============================================================================
// OMNI-GÉNESIS — Deep-Tech Color Palette
// Patente INAPI N° 2026-01041
// Grado: Software Médico / Militar
// =============================================================================
// Regla: Cero gradientes pasteles. Negros profundos, cianes quirúrgicos,
// verdes médicos, alertas rojas de emergencia.
// =============================================================================

import 'package:flutter/material.dart';

class AppColors {
  AppColors._(); // private constructor — class estática

  // -------- CORE BACKGROUNDS (Obsidian / Deep Space) --------
  static const Color obsidian = Color(0xFF05070D); // Fondo absoluto
  static const Color deepSpace = Color(0xFF0A0E1A); // Scaffold base
  static const Color voidSurface = Color(0xFF0F1624); // Cards / panels
  static const Color panelElevated = Color(0xFF131B2C); // Surfaces +1
  static const Color panelOutline = Color(0xFF1E2A44); // Bordes sutiles

  // -------- PRIMARY — CYAN QUIRÚRGICO (HUD médico) --------
  static const Color primaryCyan = Color(0xFF00E5FF);
  static const Color primaryGlow = Color(0xFF00B8D4);
  static const Color primaryDim = Color(0xFF006978);

  // -------- SECONDARY — VIOLETA BIOMÉTRICO --------
  static const Color bioViolet = Color(0xFF7C4DFF);
  static const Color bioVioletDim = Color(0xFF4527A0);

  // -------- STATUS — MEDICAL TELEMETRY --------
  static const Color stateNominal = Color(0xFF00FF88); // Verde médico OK
  static const Color stateWatch = Color(0xFFFFB800); // Atención
  static const Color stateAlert = Color(0xFFFF6D00); // Alerta
  static const Color stateCritical = Color(0xFFFF3366); // Emergencia
  static const Color stateOffline = Color(0xFF455A64); // Sin señal

  // -------- TEXT --------
  static const Color textPrimary = Color(0xFFE0E6F0);
  static const Color textSecondary = Color(0xFF8892B0);
  static const Color textMuted = Color(0xFF4E5A75);
  static const Color textOnAccent = Color(0xFF031014);

  // -------- SCANLINE / GRID --------
  static const Color gridLine = Color(0x1A00E5FF); // Cyan 10%
  static const Color scanlineDim = Color(0x0FFFFFFF);

  // -------- GRADIENTS — Deep-Tech HUD --------
  static const LinearGradient gradientCore = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00E5FF), Color(0xFF7C4DFF)],
  );

  static const RadialGradient radialPulse = RadialGradient(
    colors: [Color(0x4D00E5FF), Color(0x0000E5FF)],
    stops: [0.0, 1.0],
  );

  static const LinearGradient gradientNominal = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF00FF88), Color(0xFF00B871)],
  );

  static const LinearGradient gradientCritical = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFF3366), Color(0xFFB71C1C)],
  );
}
