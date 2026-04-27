import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiMedicalService {
  // LA URL MAESTRA DE LA BÓVEDA DE TITANIO (El slash / final es vital para evitar el bloqueo CORS)
  static const String _cloudRunUrl = 'https://api-omnigenesis-app-991542780202.us-central1.run.app/';

  Future<String> generateGenesisProtocol({
    required Map<String, dynamic> biometricMatrix,
    required String targetDish,
  }) async {
    try {
      // 1. COMPILACIÓN DE LA MATRIZ VECTORIAL
      final String contextoBiometrico = '''
Intervención física requerida: $targetDish.
Evalúa esta matriz biológica actual del paciente:
Cerebro: ${biometricMatrix['cerebro']}
Corazón: ${biometricMatrix['corazon']}
Pulmones: ${biometricMatrix['pulmones']}
Páncreas: ${biometricMatrix['pancreas']}
Riñones: ${biometricMatrix['rinones']}
Glándulas: ${biometricMatrix['glandulas']}
Músculos: ${biometricMatrix['musculos']}
Piel: ${biometricMatrix['piel']}
Responde en formato Markdown estructurado.
''';

      // 2. EMPAQUETADO JSON PARA CLOUD RUN (Basado en el cURL del Comandante)
      final Map<String, dynamic> payload = {
        "paciente_id": "OMNI-PACIENTE-001",
        "mensaje": contextoBiometrico
      };

      // 3. DISPARO BALÍSTICO AL SERVIDOR (POST REQUEST)
      final response = await http.post(
        Uri.parse(_cloudRunUrl),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 45)); // Tolerancia táctica para el arranque en frío del contenedor

      // 4. DESENCRIPTACIÓN DE LA RESPUESTA
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        // La bóveda de Python devuelve {"texto_medico": "...", "url_imagen": "..."}
        return data['texto_medico'] ?? "Error: La Bóveda no devolvió la justificación clínica.";
      } else {
        return "ERROR CRÍTICO DEL BACKEND: Código ${response.statusCode}. \nDetalles: ${response.body}";
      }
    } catch (e) {
      return "FALLA DE TRANSMISIÓN (TIMEOUT O RED): $e";
    }
  }
}
