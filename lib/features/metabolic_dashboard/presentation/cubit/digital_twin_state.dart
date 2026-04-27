// =============================================================================
// OMNI-GÉNESIS 37 — DigitalTwinState
//
// Sistema de estados del Gemelo Digital. Controla:
//   · BioStatus de cada órgano (colorimetría del Whitepaper)
//   · Posición de hotspots dentro del canvas del avatar
//   · Selección activa + datos de billboarding
//   · Género del modelo 3D
//
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';

import '../../../../core/blocs/user/user_state.dart';
import '../../../../core/constants/app_colors.dart';

// ─── Constantes del canvas del avatar ─────────────────────────────────────────

/// Dimensiones fijas del contenedor del Gemelo Digital (píxeles lógicos).
/// Los hotspots se definen en este espacio de coordenadas.
const double kAvatarWidth  = 220.0;
const double kAvatarHeight = 360.0;

/// Ancho del card de billboarding.
const double kLabelWidth  = 154.0;
const double kLabelHeight = 78.0;

/// Gap entre el hotspot y el borde del label.
const double kLabelGap = 22.0;

// ─── BioStatus — Colorimetría del Whitepaper ──────────────────────────────────

/// Los cuatro estados biomédicos que definen el color de cada órgano.
enum BioStatus {
  /// ● VERDE — Biomarcador en rango nominal.
  optimal,

  /// ● AMARILLO/DORADO — Atención. Pico glucémico activo.
  caution,

  /// ● ROJO — Alerta crítica. Intervención requerida.
  alert,

  /// ● CIAN — Estático. Datos genómicos o cinemática articular.
  genetic,
}

extension BioStatusX on BioStatus {
  /// Color primario del hotspot y del aura del órgano.
  Color get color => switch (this) {
        BioStatus.optimal => AppColors.stateNominal,   // #00FF88
        BioStatus.caution => AppColors.stateWatch,     // #FFB800 — dorado CGM
        BioStatus.alert   => AppColors.stateCritical,  // #FF3366
        BioStatus.genetic => AppColors.primaryCyan,    // #00E5FF
      };

  /// Color secundario para gradientes y glows.
  Color get glowColor => switch (this) {
        BioStatus.optimal => const Color(0xFF00C870),
        BioStatus.caution => const Color(0xFFFF8C00),
        BioStatus.alert   => const Color(0xFFB71C1C),
        BioStatus.genetic => AppColors.primaryGlow,    // #00B8D4
      };

  String get label => switch (this) {
        BioStatus.optimal => 'ÓPTIMO',
        BioStatus.caution => 'ATENCIÓN',
        BioStatus.alert   => 'ALERTA',
        BioStatus.genetic => 'GENÓMICA',
      };
}


// ─── OrganSystem — Catálogo de sistemas anatómicos ───────────────────────────

enum OrganSystem {
  brain,      // Estrés & Sueño (HRV)
  heart,      // Sistema Cardiovascular (BPM/PPG)
  lungs,      // Oxigenación (SpO2)
  liver,      // Control Metabólico CGM — Glow dorado en picos
  spine,      // Genómica / ADN — Cian estático
  wristLeft,  // Cinemática + Termodinámica — Cian
  wristRight,
  kneeLeft,   // Cinemática — Cian
  kneeRight,
}

extension OrganSystemX on OrganSystem {
  String get anatomicalName => switch (this) {
        OrganSystem.brain      => 'CEREBRO',
        OrganSystem.heart      => 'CORAZÓN',
        OrganSystem.lungs      => 'PULMONES',
        OrganSystem.liver      => 'HÍGADO',
        OrganSystem.spine      => 'EJE CENTRAL',
        OrganSystem.wristLeft  => 'MUÑECA IZQ.',
        OrganSystem.wristRight => 'MUÑECA DER.',
        OrganSystem.kneeLeft   => 'RODILLA IZQ.',
        OrganSystem.kneeRight  => 'RODILLA DER.',
      };

  String get systemLabel => switch (this) {
        OrganSystem.brain      => 'ESTRÉS & SUEÑO · HRV',
        OrganSystem.heart      => 'SISTEMA CARDIOVASCULAR · PPG',
        OrganSystem.lungs      => 'OXIGENACIÓN · SpO₂',
        OrganSystem.liver      => 'CONTROL METABÓLICO · CGM',
        OrganSystem.spine      => 'GENÓMICA · ADN',
        OrganSystem.wristLeft  => 'CINEMÁTICA · TERMODINÁMICA',
        OrganSystem.wristRight => 'CINEMÁTICA · TERMODINÁMICA',
        OrganSystem.kneeLeft   => 'CINEMÁTICA ARTICULAR',
        OrganSystem.kneeRight  => 'CINEMÁTICA ARTICULAR',
      };

  /// Posición del hotspot en píxeles dentro del canvas [kAvatarWidth × kAvatarHeight].
  /// Origen: esquina superior-izquierda del avatar.
  Offset get avatarPosition => switch (this) {
        OrganSystem.brain      => const Offset(110, 18),
        OrganSystem.heart      => const Offset(84,  102),
        OrganSystem.lungs      => const Offset(136, 100),
        OrganSystem.liver      => const Offset(130, 150),
        OrganSystem.spine      => const Offset(110, 198),
        OrganSystem.wristLeft  => const Offset(20,  178),
        OrganSystem.wristRight => const Offset(200, 178),
        OrganSystem.kneeLeft   => const Offset(80,  272),
        OrganSystem.kneeRight  => const Offset(140, 272),
      };

  /// Determina si el label de billboarding aparece a la IZQUIERDA del hotspot.
  bool get labelOnLeft => switch (this) {
        OrganSystem.brain      => false, // → derecha
        OrganSystem.heart      => true,  // ← izquierda
        OrganSystem.lungs      => false, // → derecha
        OrganSystem.liver      => false, // → derecha
        OrganSystem.spine      => true,  // ← izquierda
        OrganSystem.wristLeft  => false, // → derecha (evita off-screen)
        OrganSystem.wristRight => true,  // ← izquierda
        OrganSystem.kneeLeft   => true,  // ← izquierda
        OrganSystem.kneeRight  => false, // → derecha
      };

  /// BioStatus genético/cinemático por defecto (sin datos de sensor).
  BioStatus get defaultStatus => switch (this) {
        OrganSystem.spine      => BioStatus.genetic,
        OrganSystem.wristLeft  => BioStatus.genetic,
        OrganSystem.wristRight => BioStatus.genetic,
        OrganSystem.kneeLeft   => BioStatus.genetic,
        OrganSystem.kneeRight  => BioStatus.genetic,
        _                      => BioStatus.optimal,
      };
}

// ─── OrganHotspot — Snapshot de un órgano en un instante ─────────────────────

@immutable
class OrganHotspot {
  final OrganSystem system;
  final BioStatus   status;

  /// Línea principal del billboard (ej: "72", "110", "98")
  final String value;
  final String unit;

  /// Sublínea contextual (ej: "Ritmo Sinusal", "Rango Nominal")
  final String context;

  const OrganHotspot({
    required this.system,
    required this.status,
    required this.value,
    required this.unit,
    required this.context,
  });

  /// Posición del hotspot en el canvas del avatar.
  Offset get position => system.avatarPosition;

  bool get labelOnLeft => system.labelOnLeft;

  OrganHotspot copyWith({
    BioStatus? status,
    String?    value,
    String?    unit,
    String?    context,
  }) =>
      OrganHotspot(
        system:  system,
        status:  status  ?? this.status,
        value:   value   ?? this.value,
        unit:    unit    ?? this.unit,
        context: context ?? this.context,
      );
}

// ─── DigitalTwinState — Estados sellados del Cubit ───────────────────────────

@immutable
sealed class DigitalTwinState {
  const DigitalTwinState();
}

/// Estado inicial: cubit recién creado, sin datos.
final class DigitalTwinInitial extends DigitalTwinState {
  const DigitalTwinInitial();
}

/// Estado operacional: avatar cargado, hotspots derivados, interacción activa.
final class DigitalTwinReady extends DigitalTwinState {
  final PatientGender      gender;
  final List<OrganHotspot> hotspots;
  final OrganSystem?       selectedSystem; // null = ninguno seleccionado

  const DigitalTwinReady({
    required this.gender,
    required this.hotspots,
    this.selectedSystem,
  });

  OrganHotspot? get selectedHotspot => selectedSystem == null
      ? null
      : hotspots.firstWhere((h) => h.system == selectedSystem);

  DigitalTwinReady copyWith({
    PatientGender?      gender,
    List<OrganHotspot>? hotspots,
    OrganSystem?        selectedSystem,
    bool                clearSelection = false,
  }) =>
      DigitalTwinReady(
        gender:         gender         ?? this.gender,
        hotspots:       hotspots       ?? this.hotspots,
        selectedSystem: clearSelection ? null : (selectedSystem ?? this.selectedSystem),
      );
}
