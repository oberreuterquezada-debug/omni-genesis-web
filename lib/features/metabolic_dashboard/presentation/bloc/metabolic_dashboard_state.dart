// =============================================================================
// OMNI-GÉNESIS 37 — MetabolicDashboardState
//
// Estados sellados del Quirófano Digital.
//
// Flujo nominal:
//   MetabolicDashboardInitial
//     → MetabolicDashboardSearching  (escaneo BLE activo)
//     → MetabolicDashboardActive     (sensor conectado, biométricos en vivo)
//
// Flujo de error:
//   MetabolicDashboardActive → MetabolicDashboardError
//
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/foundation.dart';

import '../../domain/entities/biological_state.dart';

// ─── Enum auxiliar ────────────────────────────────────────────────────────────

/// Estado de la conexión BLE con el sensor glucémico/HRV.
enum BleStatus {
  /// Escaneando dispositivos cercanos (ningún sensor vinculado aún).
  searching,

  /// Sensor detectado y enlazado. Datos en tiempo real activos.
  connected;

  String get label => switch (this) {
        BleStatus.searching => 'BUSCANDO SENSOR...',
        BleStatus.connected => 'SENSOR CONECTADO',
      };

  bool get isConnected => this == BleStatus.connected;
}

// ─── Estados sellados ────────────────────────────────────────────────────────

@immutable
sealed class MetabolicDashboardUiState {
  const MetabolicDashboardUiState();
}

/// Estado inicial antes de que el BLoC arranque cualquier proceso.
final class MetabolicDashboardInitial extends MetabolicDashboardUiState {
  const MetabolicDashboardInitial();
}

/// BLE en modo escaneo activo — primera vez que la pantalla carga.
final class MetabolicDashboardSearching extends MetabolicDashboardUiState {
  const MetabolicDashboardSearching();
}

/// Panel activo: BLE respondiendo y biométricos en vivo (o simulados).
final class MetabolicDashboardActive extends MetabolicDashboardUiState {
  /// Estado de la conexión BLE
  final BleStatus bleStatus;

  /// Glucosa en mg/dL (FreeStyle Libre 2 o mock)
  final double glucoseMgDl;

  /// Heart Rate Variability en ms (Oura Ring / Polar H10 o mock)
  final double hrvMs;

  /// Estado metabólico derivado por el BLoC — controla el color del aura
  final BiologicalState biologicalState;

  /// Payload de la Capa 1 (Hardware Sync) - Datos adicionales de telemetría
  final double? temperatureCelsius;
  final double? sleepQualityScore;
  final Map<String, double>? hormoneData;

  const MetabolicDashboardActive({
    required this.bleStatus,
    required this.glucoseMgDl,
    required this.hrvMs,
    required this.biologicalState,
    this.temperatureCelsius,
    this.sleepQualityScore,
    this.hormoneData,
  });

  MetabolicDashboardActive copyWith({
    BleStatus? bleStatus,
    double? glucoseMgDl,
    double? hrvMs,
    BiologicalState? biologicalState,
    double? temperatureCelsius,
    double? sleepQualityScore,
    Map<String, double>? hormoneData,
  }) =>
      MetabolicDashboardActive(
        bleStatus:           bleStatus           ?? this.bleStatus,
        glucoseMgDl:         glucoseMgDl         ?? this.glucoseMgDl,
        hrvMs:               hrvMs               ?? this.hrvMs,
        biologicalState:     biologicalState     ?? this.biologicalState,
        temperatureCelsius:  temperatureCelsius  ?? this.temperatureCelsius,
        sleepQualityScore:   sleepQualityScore   ?? this.sleepQualityScore,
        hormoneData:         hormoneData         ?? this.hormoneData,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MetabolicDashboardActive &&
          bleStatus           == other.bleStatus &&
          glucoseMgDl         == other.glucoseMgDl &&
          hrvMs               == other.hrvMs &&
          biologicalState     == other.biologicalState &&
          temperatureCelsius  == other.temperatureCelsius &&
          sleepQualityScore   == other.sleepQualityScore &&
          hormoneData         == other.hormoneData;

  @override
  int get hashCode =>
      Object.hash(bleStatus, glucoseMgDl, hrvMs, biologicalState,
          temperatureCelsius, sleepQualityScore, hormoneData);
}

/// Error irrecuperable en la capa de sensores / BLE.
final class MetabolicDashboardError extends MetabolicDashboardUiState {
  final String message;
  const MetabolicDashboardError(this.message);
}
