// =============================================================================
// OMNI-GÉNESIS — EnvConfig
// Variables de entorno para Stripe y Cloud Run.
// Patente INAPI N° 2026-01041
// =============================================================================

class EnvConfig {
  EnvConfig._();

  // -------- Stripe --------
  /// Clave pública de Stripe (pk_live_... o pk_test_...)
  static const String stripePublishableKey =
      String.fromEnvironment('STRIPE_PUBLISHABLE_KEY', defaultValue: 'pk_test_PLACEHOLDER');

  // -------- Cloud Run / Backend --------
  /// URL base del backend en Cloud Run
  static const String cloudRunBaseUrl =
      String.fromEnvironment('CLOUD_RUN_BASE_URL', defaultValue: 'https://omni-backend-PLACEHOLDER.run.app');

  /// Endpoint para crear sesión de Stripe Checkout
  static String get createCheckoutSessionUrl =>
      '$cloudRunBaseUrl/create-checkout-session';
}
