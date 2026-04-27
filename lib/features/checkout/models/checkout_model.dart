// =============================================================================
// OMNI-GÉNESIS — CheckoutModel
// Datos del formulario de checkout.
// Patente INAPI N° 2026-01041
// =============================================================================

class CheckoutModel {
  final String email;
  final String hardwareOption;

  const CheckoutModel({
    required this.email,
    required this.hardwareOption,
  });
}

/// Opciones de hardware disponibles para el dispensador IoT
const List<String> hardwareOptions = [
  'Dispensador Básico',
  'Dispensador Pro (WiFi + BLE)',
  'Kit Elite (Dispensador + Biosensores)',
];
