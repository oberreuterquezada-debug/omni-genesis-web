// =============================================================================
// OMNI-GÉNESIS 37 — GlassBackButton
//
// Botón de retroceso con efecto glassmorphism. Diseño Cian/Obsidian.
// Usado en HardwareSyncScreen y MetabolicDashboardScreen.
//
// Patente INAPI N° 2026-01041
// =============================================================================

import 'dart:ui';

import 'package:flutter/material.dart';

class GlassBackButton extends StatelessWidget {
  const GlassBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 55.0, // Ajuste para SafeArea en iOS
      left: 20.0,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.0),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.cyan.withOpacity(0.15),
              border: Border.all(color: Colors.cyanAccent.withOpacity(0.4)),
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new,
                  color: Colors.cyanAccent, size: 20),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ),
      ),
    );
  }
}
