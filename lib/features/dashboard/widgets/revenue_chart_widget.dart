// =============================================================================
// OMNI-GÉNESIS — RevenueChartWidget
// Gráfica de barras nativa con CustomPainter (sin dependencias externas).
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';
import '../../../core/theme/cyberpunk_theme.dart';
import '../../partners/models/partner_model.dart';

class RevenueChartWidget extends StatelessWidget {
  final List<RevenuePoint> data;

  const RevenueChartWidget({super.key, required this.data});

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'REVENUE MENSUAL',
                style: TextStyle(
                  color: CyberpunkTheme.textMuted,
                  fontSize: 11,
                  letterSpacing: 2,
                ),
              ),
              Text(
                'USD 2026',
                style: TextStyle(
                  color: CyberpunkTheme.cian.withOpacity(0.5),
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 180,
            child: CustomPaint(
              painter: _BarChartPainter(data: data),
              child: const SizedBox.expand(),
            ),
          ),
          const SizedBox(height: 12),
          // Labels de meses
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: data
                .map((p) => Text(
                      p.mes,
                      style: TextStyle(
                        color: CyberpunkTheme.textMuted,
                        fontSize: 9,
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  final List<RevenuePoint> data;

  _BarChartPainter({required this.data});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final maxVal = data.map((p) => p.valor).reduce((a, b) => a > b ? a : b);
    final barWidth = (size.width / data.length) * 0.55;
    final gap = (size.width / data.length) * 0.45;

    final paintBar = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [
          const Color(0xFF00E5FF).withOpacity(0.3),
          const Color(0xFF00E5FF).withOpacity(0.9),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final paintGrid = Paint()
      ..color = const Color(0xFF00E5FF).withOpacity(0.06)
      ..strokeWidth = 1;

    // Líneas de cuadrícula horizontales
    for (int i = 0; i <= 4; i++) {
      final y = size.height * (1 - i / 4);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paintGrid);
    }

    // Barras
    for (int i = 0; i < data.length; i++) {
      final x = i * (barWidth + gap) + gap / 2;
      final barH = (data[i].valor / maxVal) * size.height;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, size.height - barH, barWidth, barH),
        const Radius.circular(3),
      );
      canvas.drawRRect(rect, paintBar);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
