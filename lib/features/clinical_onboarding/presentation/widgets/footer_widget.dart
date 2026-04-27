// =============================================================================
// OMNI-GÉNESIS — FooterWidget
// Pie de página con branding y referencia de patente.
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';
import '../../../../core/theme/cyberpunk_theme.dart';

class FooterWidget extends StatelessWidget {
  const FooterWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: w < 768 ? 24 : 80,
        vertical: 32,
      ),
      color: const Color(0xFF030A10),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'OMNI GENESIS',
                style: TextStyle(
                  color: CyberpunkTheme.cian.withOpacity(0.5),
                  fontSize: 13,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '© 2025 · Patente pendiente',
                style: TextStyle(
                  color: CyberpunkTheme.textMuted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            'omni-genesis.com',
            style: TextStyle(
              color: CyberpunkTheme.cian.withOpacity(0.3),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
