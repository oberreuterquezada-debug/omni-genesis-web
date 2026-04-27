// =============================================================================
// OMNI-GÉNESIS — HUD Grid Background
// Fondo con grid sutil estilo HUD militar/médico.
// =============================================================================

import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class HudGridBackground extends StatelessWidget {
  const HudGridBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Fondo base
        Container(color: AppColors.deepSpace),
        // Grid sutil
        CustomPaint(painter: _GridPainter(), child: Container()),
        // Contenido
        child,
      ],
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.gridLine
      ..strokeWidth = 0.5;

    const spacing = 40.0;

    // Líneas verticales
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Líneas horizontales
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
