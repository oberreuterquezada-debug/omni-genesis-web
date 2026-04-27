// =============================================================================
// OMNI-GÉNESIS — PlatosTableWidget
// Top 5 platos con barras de progreso nativas.
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';
import '../../../core/theme/cyberpunk_theme.dart';
import '../../partners/models/partner_model.dart';

class PlatosTableWidget extends StatelessWidget {
  final List<PlatoMetric> platos;

  const PlatosTableWidget({super.key, required this.platos});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: CyberpunkTheme.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: CyberpunkTheme.cian.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TOP 5 PLATOS',
            style: TextStyle(
              color: CyberpunkTheme.textMuted,
              fontSize: 11,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 20),
          ...platos.asMap().entries.map((entry) {
            final i = entry.key;
            final p = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _PlatoRow(rank: i + 1, plato: p),
            );
          }),
        ],
      ),
    );
  }
}

class _PlatoRow extends StatelessWidget {
  final int rank;
  final PlatoMetric plato;

  const _PlatoRow({required this.rank, required this.plato});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // Rank
            SizedBox(
              width: 24,
              child: Text(
                '#$rank',
                style: TextStyle(
                  color: CyberpunkTheme.cian.withOpacity(0.5),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Nombre
            Expanded(
              child: Text(
                plato.nombre,
                style: TextStyle(
                  color: CyberpunkTheme.textSecondary,
                  fontSize: 13,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // Pedidos
            Text(
              '${plato.pedidos}',
              style: TextStyle(
                color: CyberpunkTheme.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        // Barra de progreso
        Padding(
          padding: const EdgeInsets.only(left: 32),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: plato.porcentaje,
              backgroundColor: CyberpunkTheme.cian.withOpacity(0.08),
              valueColor: AlwaysStoppedAnimation<Color>(
                CyberpunkTheme.cian.withOpacity(0.7),
              ),
              minHeight: 4,
            ),
          ),
        ),
      ],
    );
  }
}
