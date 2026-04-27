// =============================================================================
// OMNI-GÉNESIS — PricingSection
// Grid de planes de suscripción con integración Stripe.
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/plan_model.dart';
import '../../../../core/theme/cyberpunk_theme.dart';

class PricingSection extends StatelessWidget {
  const PricingSection({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 768;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 24 : 80,
        vertical: 80,
      ),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: CyberpunkTheme.borderCian),
        ),
      ),
      child: Column(
        children: [
          // Header
          Text(
            'ACCESO AL SISTEMA',
            style: TextStyle(
              color: CyberpunkTheme.cian.withOpacity(0.6),
              fontSize: 11,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Protocolo de suscripción',
            style: TextStyle(
              color: CyberpunkTheme.textPrimary,
              fontSize: 32,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Elige el nivel de precisión que necesita tu metabolismo.',
            style: TextStyle(
              color: CyberpunkTheme.textSecondary,
              fontSize: 15,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 56),
          // Grid de planes
          isMobile
              ? Column(
                  children: planes
                      .map((p) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _PlanCard(plan: p),
                          ))
                      .toList(),
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: planes
                      .map((p) => Expanded(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: p.esDestacado ? 0 : 8,
                                vertical: p.esDestacado ? 0 : 16,
                              ),
                              child: _PlanCard(plan: p),
                            ),
                          ))
                      .toList(),
                ),
          const SizedBox(height: 32),
          // Nota legal
          Text(
            'Sin permanencia. Cancela cuando quieras. Hardware enviado en 48h.',
            style: TextStyle(
              color: CyberpunkTheme.textMuted,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatefulWidget {
  final PlanModel plan;
  const _PlanCard({required this.plan});

  @override
  State<_PlanCard> createState() => _PlanCardState();
}

class _PlanCardState extends State<_PlanCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.plan;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: p.esDestacado
              ? CyberpunkTheme.bgCard
              : CyberpunkTheme.bgCardDim.withOpacity(0.6),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: p.esDestacado
                ? CyberpunkTheme.cian.withOpacity(_hovered ? 0.8 : 0.5)
                : CyberpunkTheme.cian.withOpacity(_hovered ? 0.35 : 0.12),
            width: p.esDestacado ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Badge destacado
            if (p.esDestacado) ...[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: CyberpunkTheme.cian.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: CyberpunkTheme.cian.withOpacity(0.4)),
                ),
                child: Text(
                  'MÁS POPULAR',
                  style: TextStyle(
                    color: CyberpunkTheme.cian,
                    fontSize: 9,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            // Nombre del plan
            Text(
              p.nombre,
              style: TextStyle(
                color: p.esDestacado
                    ? CyberpunkTheme.cian
                    : CyberpunkTheme.textSecondary,
                fontSize: 14,
                letterSpacing: 2,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            // Precio
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  p.precio,
                  style: const TextStyle(
                    color: CyberpunkTheme.textPrimary,
                    fontSize: 40,
                    fontWeight: FontWeight.w500,
                    height: 1,
                  ),
                ),
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    p.periodo,
                    style: TextStyle(
                      color: CyberpunkTheme.textMuted,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              p.descripcion,
              style: TextStyle(
                color: CyberpunkTheme.textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            // Divider
            Container(
                height: 1, color: CyberpunkTheme.cian.withOpacity(0.1)),
            const SizedBox(height: 24),
            // Features
            ...p.features.map((f) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 3),
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: CyberpunkTheme.cian.withOpacity(0.15),
                          border: Border.all(
                              color: CyberpunkTheme.cian.withOpacity(0.6)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          f,
                          style: TextStyle(
                            color: CyberpunkTheme.textSecondary,
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
            const SizedBox(height: 24),
            // CTA
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _handleCheckout(context, p),
                style: ElevatedButton.styleFrom(
                  backgroundColor: p.esDestacado
                      ? CyberpunkTheme.cian
                      : Colors.transparent,
                  foregroundColor: p.esDestacado
                      ? CyberpunkTheme.bgDeep
                      : CyberpunkTheme.cian,
                  side: p.esDestacado
                      ? BorderSide.none
                      : BorderSide(
                          color: CyberpunkTheme.cian.withOpacity(0.4)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                  elevation: 0,
                ),
                child: Text(
                  p.ctaLabel,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleCheckout(BuildContext context, PlanModel plan) {
    context.push('/checkout', extra: plan);
  }
}
