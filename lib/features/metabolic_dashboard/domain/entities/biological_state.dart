// =============================================================================
// OMNI-GÉNESIS 37 — BiologicalState
//
// Máquina de estados metabólicos del Gemelo Digital.
// Derivada por MetabolicDashboardBloc a partir de glucosa (mg/dL) y HRV (ms).
//
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

/// Tres regímenes metabólicos visibles en el aura del Gemelo Digital.
enum BiologicalState {
  /// Glucosa 70–140 mg/dL — Biomarcadores nominales. Aura CIAN.
  optimal,

  /// Glucosa > 140 mg/dL — Riesgo inflamatorio. Aura ROJO CRÍTICO.
  inflamed,

  /// Glucosa < 70 mg/dL — Estado cetogénico activo. Aura VIOLETA.
  ketosis,
}

extension BiologicalStateX on BiologicalState {
  // ─── Labels de HUD ──────────────────────────────────────────────────────────

  String get label => switch (this) {
        BiologicalState.optimal  => 'ÓPTIMO',
        BiologicalState.inflamed => 'INFLAMADO',
        BiologicalState.ketosis  => 'CETOSIS',
      };

  String get sublabel => switch (this) {
        BiologicalState.optimal  => 'Biomarcadores en rango nominal',
        BiologicalState.inflamed => 'Glucosa elevada · Riesgo inflamatorio',
        BiologicalState.ketosis  => 'Glucosa baja · Estado cetogénico activo',
      };

  // ─── Paleta de aura (mapeada a AppColors del sistema) ──────────────────────

  /// Color primario del aura — Azul / Rojo / Morado
  Color get auraColor => switch (this) {
        BiologicalState.optimal  => AppColors.primaryCyan,     // #00E5FF
        BiologicalState.inflamed => AppColors.stateCritical,   // #FF3366
        BiologicalState.ketosis  => AppColors.bioViolet,       // #7C4DFF
      };

  /// Color secundario para el gradiente de profundidad del aura
  Color get auraColorDeep => switch (this) {
        BiologicalState.optimal  => AppColors.primaryGlow,     // #00B8D4
        BiologicalState.inflamed => AppColors.stateAlert,      // #FF6D00
        BiologicalState.ketosis  => AppColors.bioVioletDim,    // #4527A0
      };

  /// Fondo de badge/chip de estado metabólico
  Color get badgeFill => auraColor.withOpacity(0.12);

  /// Borde de elementos UI asociados al estado
  Color get borderColor => auraColor.withOpacity(0.55);

  // ─── Gradiente lineal para botón CTA ────────────────────────────────────────

  LinearGradient get ctaGradient => LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [auraColorDeep, auraColor, auraColorDeep],
      );

  // ─── Lógica de derivación desde biométricos ─────────────────────────────────

  /// Calcula el estado a partir de glucosa y HRV.
  /// Umbral clínico simplificado (V1.0 — mock):
  ///   · Hiperglucemia  → inflamed   (glucosa > 140)
  ///   · Hipoglucemia   → ketosis    (glucosa < 70)
  ///   · Nominal        → optimal
  static BiologicalState fromBiometrics({
    required double glucoseMgDl,
    required double hrvMs,
  }) {
    if (glucoseMgDl > 140.0) return BiologicalState.inflamed;
    if (glucoseMgDl < 70.0)  return BiologicalState.ketosis;
    return BiologicalState.optimal;
  }
}
