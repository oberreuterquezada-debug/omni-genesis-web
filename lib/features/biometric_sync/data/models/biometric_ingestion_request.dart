// =============================================================================
// OMNI-GÉNESIS 37 — Payload de ingesta biométrica
// Contrato exacto exigido por /api/v1/biometria/ingesta (Cloud Run us-central1)
// =============================================================================

class BiometricIngestionRequest {
  const BiometricIngestionRequest({
    required this.pacienteId,
    required this.glucosaMgdl,
    required this.vfcMs,
    required this.polimorfismo,
  });

  final String pacienteId;
  final double glucosaMgdl;
  final double vfcMs;
  final String polimorfismo;

  /// Payload de crisis simulada (MVP V1.0).
  /// Reemplazar por lecturas reales al integrar flutter_blue_plus.
  factory BiometricIngestionRequest.simulatedCrisis() =>
      const BiometricIngestionRequest(
        pacienteId: 'OG-0001-A7',
        glucosaMgdl: 145.5,
        vfcMs: 32.4,
        polimorfismo: 'FTO_TT',
      );

  Map<String, dynamic> toJson() => {
    'paciente_id': pacienteId,
    'glucosa_mgdl': glucosaMgdl,
    'vfc_ms': vfcMs,
    'polimorfismo': polimorfismo,
  };
}
