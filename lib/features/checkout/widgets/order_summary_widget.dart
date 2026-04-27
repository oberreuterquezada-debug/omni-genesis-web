// =============================================================================
// OMNI-GÉNESIS — OrderSummaryWidget
// Resumen del pedido en el checkout.
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';
import '../../../core/models/plan_model.dart';
import '../../../core/theme/cyberpunk_theme.dart';

class OrderSummaryWidget extends StatelessWidget {
  final PlanModel plan;
  final String hardwareOption;

  const OrderSummaryWidget({
    super.key,
    required this.plan,
    required this.hardwareOption,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: CyberpunkTheme.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: CyberpunkTheme.cian.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'RESUMEN DEL PEDIDO',
            style: TextStyle(
              color: CyberpunkTheme.cian.withOpacity(0.6),
              fontSize: 10,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 16),
          _SummaryRow(label: 'Plan', value: plan.nombre),
          _SummaryRow(label: 'Precio', value: '${plan.precio} ${plan.periodo}'),
          _SummaryRow(label: 'Hardware', value: hardwareOption),
          const SizedBox(height: 12),
          Container(height: 1, color: CyberpunkTheme.cian.withOpacity(0.1)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total hoy',
                style: TextStyle(
                  color: CyberpunkTheme.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                plan.precio,
                style: TextStyle(
                  color: CyberpunkTheme.cian,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Hardware enviado en 48h · Sin permanencia',
            style: TextStyle(
              color: CyberpunkTheme.textMuted,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: CyberpunkTheme.textMuted,
              fontSize: 13,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: CyberpunkTheme.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
