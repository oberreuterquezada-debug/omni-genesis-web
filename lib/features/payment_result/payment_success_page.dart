// =============================================================================
// OMNI-GÉNESIS — PaymentSuccessPage
// Confirmación de pago exitoso → CTA hacia onboarding genético.
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/cyberpunk_theme.dart';

class PaymentSuccessPage extends StatelessWidget {
  final String sessionId;
  const PaymentSuccessPage({super.key, this.sessionId = ''});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CyberpunkTheme.bgDeep,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icono de éxito
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: CyberpunkTheme.cian.withOpacity(0.1),
                    border: Border.all(
                        color: CyberpunkTheme.cian.withOpacity(0.4), width: 2),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: CyberpunkTheme.cian,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 32),
                const Text(
                  'PROTOCOLO ACTIVADO',
                  style: TextStyle(
                    color: CyberpunkTheme.cian,
                    fontSize: 11,
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Pago confirmado',
                  style: TextStyle(
                    color: CyberpunkTheme.textPrimary,
                    fontSize: 28,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  'Tu hardware IoT será enviado en 48h. Ahora completa tu perfil genético para personalizar tu protocolo.',
                  style: TextStyle(
                    color: CyberpunkTheme.textSecondary,
                    fontSize: 15,
                    height: 1.6,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                // CTA → Misión 3: Onboarding genético con session_id
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      final uri = sessionId.isNotEmpty
                          ? '/onboarding?session_id=$sessionId'
                          : '/onboarding';
                      context.go(uri);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CyberpunkTheme.cian,
                      foregroundColor: CyberpunkTheme.bgDeep,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      elevation: 0,
                    ),
                    child: const Text(
                      'INICIAR PROTOCOLO GENÉTICO',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => context.go('/'),
                  child: Text(
                    'Volver al inicio',
                    style: TextStyle(
                      color: CyberpunkTheme.textMuted,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
