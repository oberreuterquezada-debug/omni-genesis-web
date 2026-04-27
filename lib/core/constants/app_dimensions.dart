// =============================================================================
// OMNI-GÉNESIS — Dimensions / Spacing / Sizing
// Sistema de espaciado consistente para el HUD médico.
// =============================================================================

class AppDimensions {
  AppDimensions._(); // private constructor — class estática

  // -------- SPACING --------
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;

  // -------- BORDER RADIUS --------
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 20.0;

  // -------- STROKE WIDTH --------
  static const double strokeHairline = 0.5;
  static const double strokeThin = 1.0;
  static const double strokeMedium = 1.5;
  static const double strokeBold = 2.0;

  // -------- COMPONENT SIZES --------
  static const double ctaBiometricSize = 320.0; // Power Core outer
  static const double ctaBiometricInnerSize = 220.0; // Power Core inner
}
