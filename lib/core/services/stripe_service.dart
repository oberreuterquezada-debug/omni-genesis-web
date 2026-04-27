// =============================================================================
// OMNI-GÉNESIS — StripeService
// Cliente HTTP hacia el backend Cloud Run para crear sesiones de Stripe Checkout.
// Patente INAPI N° 2026-01041
// =============================================================================

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/env_config.dart';

class StripeService {
  StripeService._();
  static final StripeService instance = StripeService._();

  /// Crea una sesión de Stripe Checkout en el backend Cloud Run.
  /// Retorna la URL de redirección a Stripe.
  Future<String> createCheckoutSession({
    required String stripePriceId,
    required String email,
    required String hardwareOption,
  }) async {
    final uri = Uri.parse(EnvConfig.createCheckoutSessionUrl);

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'priceId': stripePriceId,
        'email': email,
        'hardwareOption': hardwareOption,
        'successUrl': '${Uri.base.origin}/payment-success',
        'cancelUrl': '${Uri.base.origin}/payment-cancel',
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final url = data['url'] as String?;
      if (url != null && url.isNotEmpty) return url;
      throw Exception('URL de Stripe no recibida');
    } else {
      debugPrint('StripeService error: ${response.statusCode} ${response.body}');
      throw Exception('Error al crear sesión de pago: ${response.statusCode}');
    }
  }
}
