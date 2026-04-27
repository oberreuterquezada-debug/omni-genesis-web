// =============================================================================
// OMNI-GÉNESIS — PartnersService
// Cliente HTTP para registrar partners en Cloud Run.
// Patente INAPI N° 2026-01041
// =============================================================================

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/env_config.dart';
import '../../features/partners/models/partner_model.dart';

class PartnersService {
  PartnersService._();
  static final PartnersService instance = PartnersService._();

  /// Registra un nuevo partner en el backend Cloud Run.
  /// Retorna el ID del partner creado.
  Future<String> registerPartner(PartnerModel data) async {
    final uri = Uri.parse('${EnvConfig.cloudRunBaseUrl}/partners');

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final partnerId =
          body['partnerId'] as String? ?? 'PARTNER-${DateTime.now().millisecondsSinceEpoch}';
      return partnerId;
    } else {
      debugPrint('PartnersService error: ${response.statusCode} ${response.body}');
      throw Exception('Error al registrar partner: ${response.statusCode}');
    }
  }
}
