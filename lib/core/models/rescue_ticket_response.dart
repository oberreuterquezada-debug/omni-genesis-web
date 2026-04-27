// =============================================================================
// OMNI-GÉNESIS 37 — Respuesta de la Bóveda WORM (Cerebro Gemini)
//
// Parser lenient: Gemini puede devolver las llaves con distintos nombres o en
// estructura anidada. Aceptamos varias convenciones sin romper el BLoC.
// =============================================================================

class RescueTicketResponse {
  const RescueTicketResponse({
    required this.ticketRational,
    required this.justificacionMedica,
    required this.raw,
    this.pacienteId,
    this.severidad,
    this.accionesIoT,
    this.wormRef,
  });

  final String ticketRational;
  final String justificacionMedica;
  final String? pacienteId;
  final String? severidad;
  final List<String>? accionesIoT;
  final String? wormRef;

  /// Payload crudo — conservado para auditoría/debug y bitácora WORM espejo.
  final Map<String, dynamic> raw;

  factory RescueTicketResponse.fromJson(Map<String, dynamic> json) {
    // Gemini podría devolver el contenido anidado bajo `data`, `result`, etc.
    final root = (json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : (json['result'] is Map<String, dynamic>)
        ? json['result'] as Map<String, dynamic>
        : json;

    String pick(List<String> keys, {String fallback = ''}) {
      for (final k in keys) {
        final v = root[k];
        if (v is String && v.trim().isNotEmpty) return v;
        if (v is num) return v.toString();
      }
      return fallback;
    }

    List<String>? pickList(List<String> keys) {
      for (final k in keys) {
        final v = root[k];
        if (v is List) return v.map((e) => e.toString()).toList();
      }
      return null;
    }

    return RescueTicketResponse(
      ticketRational: pick([
        'ticket_rational',
        'ticketRational',
        'rational_ticket',
        'ticket',
      ], fallback: '—'),
      justificacionMedica: pick([
        'justificacion_medica',
        'justificacionMedica',
        'medical_justification',
        'justification',
        'razonamiento',
      ], fallback: 'Sin justificación recibida.'),
      pacienteId: pick(['paciente_id', 'patient_id']).isEmpty
          ? null
          : pick(['paciente_id', 'patient_id']),
      severidad: pick(['severidad', 'severity', 'nivel']).isEmpty
          ? null
          : pick(['severidad', 'severity', 'nivel']),
      accionesIoT: pickList([
        'acciones_iot',
        'accionesIoT',
        'iot_actions',
        'actions',
      ]),
      wormRef: pick(['worm_ref', 'wormRef', 'audit_id']).isEmpty
          ? null
          : pick(['worm_ref', 'wormRef', 'audit_id']),
      raw: json,
    );
  }

  @override
  String toString() =>
      'RescueTicket(#$ticketRational — ${justificacionMedica.substring(0, justificacionMedica.length.clamp(0, 60))}…)';
}
