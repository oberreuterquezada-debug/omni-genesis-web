// =============================================================================
// OMNI-GÉNESIS — GeneticService
// Cliente HTTP para enviar datos ADN al backend Cloud Run.
// Patente INAPI N° 2026-01041
// =============================================================================

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/env_config.dart';
import '../../features/onboarding/models/onboarding_model.dart';

class GeneticService {
  GeneticService._();
  static final GeneticService instance = GeneticService._();

  /// Envía el perfil genético + datos personales al backend Cloud Run.
  /// Retorna el ID del perfil creado.
  Future<String> submitOnboarding(OnboardingModel data) async {
    final uri = Uri.parse('${EnvConfig.cloudRunBaseUrl}/onboarding');

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final profileId = body['profileId'] as String? ?? 'OMNI-${DateTime.now().millisecondsSinceEpoch}';
      return profileId;
    } else {
      debugPrint('GeneticService error: ${response.statusCode} ${response.body}');
      throw Exception('Error al enviar perfil genético: ${response.statusCode}');
    }
  }
}
