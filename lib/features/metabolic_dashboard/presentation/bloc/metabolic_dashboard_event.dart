// =============================================================================
// OMNI-GÉNESIS 37 — MetabolicDashboardEvent
//
// Eventos sellados del Quirófano Digital.
// Públicos: disparados por la UI.
// Internos (_): disparados por los timers del propio BLoC.
//
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/foundation.dart';

import 'metabolic_dashboard_state.dart';

@immutable
sealed class MetabolicDashboardEvent {
  const MetabolicDashboardEvent();
}

// ─── Eventos públicos (UI → BLoC) ────────────────────────────────────────────

/// Arranca el escaneo BLE y el ticker de biométricos simulados.
/// Disparar en initState / didChangeDependencies de la pantalla.
final class MetabolicDashboardStarted extends MetabolicDashboardEvent {
  const MetabolicDashboardStarted();
}

/// Detiene todos los timers y libera recursos BLE.
final class MetabolicDashboardStopped extends MetabolicDashboardEvent {
  const MetabolicDashboardStopped();
}

/// El usuario presiona "Analizar Requerimiento Biomédico".
/// El BLoC lo retransmite; la UI lo captura con BlocListener para navegar.
final class MetabolicDashboardAnalyzeRequested extends MetabolicDashboardEvent {
  const MetabolicDashboardAnalyzeRequested();
}

// ─── Eventos internos (BLoC → BLoC) — no instanciar desde la UI ─────────────

/// Notifica un cambio en el estado de la conexión BLE simulada.
final class MetabolicDashboardBleChanged extends MetabolicDashboardEvent {
  final BleStatus status;
  const MetabolicDashboardBleChanged(this.status);
}

/// Entrega una nueva lectura de biométricos desde el ticker mock.
final class MetabolicDashboardBiometricsReceived extends MetabolicDashboardEvent {
  final double glucoseMgDl;
  final double hrvMs;
  const MetabolicDashboardBiometricsReceived({
    required this.glucoseMgDl,
    required this.hrvMs,
  });
}
