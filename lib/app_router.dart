// =============================================================================
// OMNI-GÉNESIS 37 — AppRouter
//
// Tabla de rutas centralizada. Orden de flujo nominal:
//   /              → ClinicalOnboardingScreen  (captura de identidad + género)
//   /hardware-sync → HardwareSyncScreen        (Radar Cian / conexión BLE)
//   /dashboard     → MetabolicDashboardScreen  (Quirófano Digital)
//
// Patente INAPI N° 2026-01041
// =============================================================================

abstract final class AppRoutes {
  static const String onboarding   = '/';
  static const String hardwareSync = '/hardware-sync';
  static const String dashboard    = '/dashboard';
  static const String marketplace  = '/marketplace';
}
