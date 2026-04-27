// =============================================================================
// OMNI-GÉNESIS — DashboardPage
// SaaS dashboard completo para partners con métricas, gráfica y top platos.
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/cyberpunk_theme.dart';
import '../partners/models/partner_model.dart';
import 'widgets/metric_card_widget.dart';
import 'widgets/revenue_chart_widget.dart';
import 'widgets/platos_table_widget.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 768;
    final metrics = mockMetrics;

    return Scaffold(
      backgroundColor: CyberpunkTheme.bgDeep,
      appBar: AppBar(
        backgroundColor: CyberpunkTheme.bgDeep,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios,
              color: CyberpunkTheme.cian, size: 18),
          onPressed: () => context.go('/'),
        ),
        title: Row(
          children: [
            Text(
              'OMNI',
              style: TextStyle(
                color: CyberpunkTheme.cian,
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 3,
              ),
            ),
            Text(
              ' · DASHBOARD',
              style: TextStyle(
                color: CyberpunkTheme.textMuted,
                fontSize: 12,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: TextButton.icon(
              onPressed: () => context.go('/partners'),
              icon: const Icon(Icons.add_business_outlined,
                  color: CyberpunkTheme.cian, size: 16),
              label: Text(
                'Nuevo partner',
                style: TextStyle(color: CyberpunkTheme.cian, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 16 : 40,
          vertical: 32,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'PANEL DE CONTROL',
              style: TextStyle(
                color: CyberpunkTheme.cian.withOpacity(0.5),
                fontSize: 10,
                letterSpacing: 3,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Resumen operacional',
              style: TextStyle(
                color: CyberpunkTheme.textPrimary,
                fontSize: 24,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 32),

            // KPI Cards
            isMobile
                ? Column(
                    children: _buildMetricCards(metrics)
                        .map((c) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: c,
                            ))
                        .toList(),
                  )
                : Row(
                    children: _buildMetricCards(metrics)
                        .map((c) => Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(right: 12),
                                child: c,
                              ),
                            ))
                        .toList(),
                  ),
            const SizedBox(height: 24),

            // Gráfica + Tabla
            isMobile
                ? Column(
                    children: [
                      RevenueChartWidget(data: metrics.revenueChart),
                      const SizedBox(height: 16),
                      PlatosTableWidget(platos: metrics.topPlatos),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: RevenueChartWidget(data: metrics.revenueChart),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: PlatosTableWidget(platos: metrics.topPlatos),
                      ),
                    ],
                  ),
            const SizedBox(height: 24),

            // Acciones rápidas
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: CyberpunkTheme.bgCard,
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: CyberpunkTheme.cian.withOpacity(0.12)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ACCIONES RÁPIDAS',
                    style: TextStyle(
                      color: CyberpunkTheme.textMuted,
                      fontSize: 11,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _QuickAction(
                        icon: Icons.biotech_outlined,
                        label: 'Nuevo análisis ADN',
                        onTap: () => context.go('/onboarding'),
                      ),
                      _QuickAction(
                        icon: Icons.store_outlined,
                        label: 'Registrar partner',
                        onTap: () => context.go('/partners'),
                      ),
                      _QuickAction(
                        icon: Icons.credit_card_outlined,
                        label: 'Ver planes',
                        onTap: () => context.go('/'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildMetricCards(DashboardMetrics m) => [
        MetricCardWidget(
          label: 'USUARIOS ACTIVOS',
          value: '${m.usuariosActivos.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (match) => '${match[1]}.')}',
          icon: Icons.people_outline,
          subtitle: '+12% este mes',
        ),
        MetricCardWidget(
          label: 'REVENUE TOTAL',
          value: '\$${(m.revenueTotal / 1000).toStringAsFixed(1)}K',
          icon: Icons.attach_money,
          subtitle: 'USD acumulado 2026',
          accentColor: const Color(0xFF00FF88),
        ),
        MetricCardWidget(
          label: 'PLATOS ANALIZADOS',
          value: '${m.platosAnalizados.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (match) => '${match[1]}.')}',
          icon: Icons.restaurant_menu_outlined,
          subtitle: 'Análisis genéticos',
          accentColor: const Color(0xFFFF6B35),
        ),
        MetricCardWidget(
          label: 'SATISFACCIÓN',
          value: '${m.satisfaccion}%',
          icon: Icons.star_outline,
          subtitle: 'NPS partners',
          accentColor: const Color(0xFFFFD700),
        ),
      ];
}

class _QuickAction extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  State<_QuickAction> createState() => _QuickActionState();
}

class _QuickActionState extends State<_QuickAction> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: _hovered
                ? CyberpunkTheme.cian.withOpacity(0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _hovered
                  ? CyberpunkTheme.cian.withOpacity(0.5)
                  : CyberpunkTheme.cian.withOpacity(0.2),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, color: CyberpunkTheme.cian, size: 16),
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: TextStyle(
                  color: CyberpunkTheme.cian,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
