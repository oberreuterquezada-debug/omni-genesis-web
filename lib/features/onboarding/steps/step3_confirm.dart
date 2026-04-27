// =============================================================================
// OMNI-GÉNESIS — Step3: Confirm
// Resumen del onboarding antes de enviar al backend.
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';
import '../models/onboarding_model.dart';
import '../../../core/theme/cyberpunk_theme.dart';

class Step3Confirm extends StatelessWidget {
  final OnboardingModel data;

  const Step3Confirm({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CONFIRMAR PROTOCOLO',
          style: TextStyle(
            color: CyberpunkTheme.cian.withOpacity(0.6),
            fontSize: 10,
            letterSpacing: 3,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Revisa tu información',
          style: TextStyle(
            color: CyberpunkTheme.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Verifica los datos antes de iniciar el análisis genético.',
          style: TextStyle(
            color: CyberpunkTheme.textSecondary,
            fontSize: 14,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 32),

        // Resumen
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: CyberpunkTheme.bgCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: CyberpunkTheme.cian.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ConfirmRow(
                icon: Icons.person_outline,
                label: 'Nombre',
                value: data.nombre,
              ),
              const SizedBox(height: 16),
              _ConfirmRow(
                icon: Icons.cake_outlined,
                label: 'Edad',
                value: '${data.edad} años',
              ),
              const SizedBox(height: 16),
              Container(height: 1, color: CyberpunkTheme.cian.withOpacity(0.1)),
              const SizedBox(height: 16),
              _ConfirmRow(
                icon: Icons.biotech_outlined,
                label: 'Archivo ADN',
                value: data.dnaFileName ?? 'No cargado',
                valueColor: data.isDnaLoaded
                    ? CyberpunkTheme.cian
                    : Colors.redAccent,
              ),
              if (data.isDnaLoaded) ...[
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(left: 32),
                  child: Text(
                    '${(data.dnaFileContent!.length / 1024).toStringAsFixed(1)} KB · listo para análisis',
                    style: TextStyle(
                      color: CyberpunkTheme.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Aviso de privacidad
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: CyberpunkTheme.cian.withOpacity(0.04),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: CyberpunkTheme.cian.withOpacity(0.1)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lock_outline,
                  color: CyberpunkTheme.cian.withOpacity(0.5), size: 16),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Tus datos genéticos son procesados de forma segura y encriptada. Nunca se comparten con terceros.',
                  style: TextStyle(
                    color: CyberpunkTheme.textMuted,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ConfirmRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _ConfirmRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: CyberpunkTheme.cian.withOpacity(0.5), size: 18),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: CyberpunkTheme.textMuted,
                fontSize: 11,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                color: valueColor ?? CyberpunkTheme.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
