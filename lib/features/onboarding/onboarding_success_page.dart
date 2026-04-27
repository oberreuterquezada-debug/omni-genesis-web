// =============================================================================
// OMNI-GÉNESIS — OnboardingSuccessPage
// Pantalla final tras envío exitoso del perfil genético.
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/cyberpunk_theme.dart';

class OnboardingSuccessPage extends StatelessWidget {
  final String profileId;
  const OnboardingSuccessPage({super.key, required this.profileId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CyberpunkTheme.bgDeep,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icono ADN
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: CyberpunkTheme.cian.withOpacity(0.08),
                    border: Border.all(
                        color: CyberpunkTheme.cian.withOpacity(0.4), width: 2),
                  ),
                  child: const Icon(
                    Icons.biotech_outlined,
                    color: CyberpunkTheme.cian,
                    size: 44,
                  ),
                ),
                const SizedBox(height: 32),
                const Text(
                  'PERFIL GENÉTICO ACTIVADO',
                  style: TextStyle(
                    color: CyberpunkTheme.cian,
                    fontSize: 11,
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Análisis en proceso',
                  style: TextStyle(
                    color: CyberpunkTheme.textPrimary,
                    fontSize: 28,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  'Tu perfil genético ha sido enviado al motor de IA OMNI-GÉNESIS. Recibirás los resultados en tu email en las próximas 24h.',
                  style: TextStyle(
                    color: CyberpunkTheme.textSecondary,
                    fontSize: 15,
                    height: 1.6,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                // ID del perfil
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: CyberpunkTheme.bgCard,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: CyberpunkTheme.cian.withOpacity(0.2)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'ID: ',
                        style: TextStyle(
                          color: CyberpunkTheme.textMuted,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        profileId,
                        style: TextStyle(
                          color: CyberpunkTheme.cian,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                // Deep link → App móvil OMNI
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final deepLink = Uri.parse(
                          'omnigenesis://dashboard?profile_id=$profileId');
                      if (await canLaunchUrl(deepLink)) {
                        await launchUrl(deepLink);
                      } else {
                        // Fallback: App Store / Play Store
                        await launchUrl(
                          Uri.parse('https://omnigenesis.app/download'),
                          mode: LaunchMode.externalApplication,
                        );
                      }
                    },
                    icon: const Icon(Icons.smartphone, size: 18),
                    label: const Text(
                      'ABRIR APP OMNI',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        letterSpacing: 2,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CyberpunkTheme.cian,
                      foregroundColor: CyberpunkTheme.bgDeep,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      elevation: 0,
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
