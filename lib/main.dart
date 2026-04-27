// =============================================================================
// OMNI-GÉNESIS — Entrypoint (Misión 2)
// MaterialApp.router con GoRouter + CyberpunkTheme
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';
import 'core/theme/cyberpunk_theme.dart';
import 'core/router/app_router.dart';

void main() {
  runApp(const OmniApp());
}

class OmniApp extends StatelessWidget {
  const OmniApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'OMNI Genesis',
      theme: CyberpunkTheme.theme,
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,
    );
  }
}
