// =============================================================================
// OMNI-GÉNESIS — Telemetry Strip
// Barra de estado superior con indicadores de nodos B2B.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';

class TelemetryStrip extends StatelessWidget {
  const TelemetryStrip({
    super.key,
    required this.patientId,
    required this.rationalOnline,
    required this.iotOnline,
  });

  final String patientId;
  final bool rationalOnline;
  final bool iotOnline;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.md),
      decoration: BoxDecoration(
        color: AppColors.voidSurface.withOpacity(0.6),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
        border: Border.all(
          color: AppColors.panelOutline,
          width: AppDimensions.strokeThin,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.person_outline_rounded,
            color: AppColors.primaryCyan,
            size: 18,
          ),
          const SizedBox(width: AppDimensions.sm),
          Text(
            patientId,
            style: GoogleFonts.orbitron(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 2.0,
            ),
          ),
          const Spacer(),
          _StatusDot(label: 'RATIONAL', online: rationalOnline),
          const SizedBox(width: AppDimensions.md),
          _StatusDot(label: 'IoT', online: iotOnline),
        ],
      ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.label, required this.online});
  final String label;
  final bool online;

  @override
  Widget build(BuildContext context) {
    final color = online ? AppColors.stateNominal : AppColors.stateOffline;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            boxShadow: online
                ? [BoxShadow(color: color.withOpacity(0.6), blurRadius: 8)]
                : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.rajdhani(
            color: AppColors.textSecondary,
            fontSize: 11,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
