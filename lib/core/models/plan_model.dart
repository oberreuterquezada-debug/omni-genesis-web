// =============================================================================
// OMNI-GÉNESIS — PlanModel
// Modelo de datos para los planes de suscripción con integración Stripe.
// Patente INAPI N° 2026-01041
// =============================================================================

class PlanModel {
  final String nombre;
  final String precio;
  final String periodo;
  final String descripcion;
  final List<String> features;
  final bool esDestacado;
  final String ctaLabel;
  final String stripePriceId; // reemplaza con tu Price ID de Stripe

  const PlanModel({
    required this.nombre,
    required this.precio,
    required this.periodo,
    required this.descripcion,
    required this.features,
    required this.ctaLabel,
    required this.stripePriceId,
    this.esDestacado = false,
  });
}

const List<PlanModel> planes = [
  PlanModel(
    nombre: 'Básico',
    precio: '\$49',
    periodo: '/ mes',
    descripcion: 'Para comenzar tu protocolo metabólico.',
    features: [
      'Análisis genético inicial',
      'App móvil OMNI',
      'Dashboard biosensores básico',
      'Soporte por email',
    ],
    ctaLabel: 'Iniciar Básico',
    stripePriceId: 'price_BASICO_PLACEHOLDER',
  ),
  PlanModel(
    nombre: 'Pro',
    precio: '\$97',
    periodo: '/ mes',
    descripcion: 'El protocolo completo con hardware IoT.',
    features: [
      'Todo lo de Básico',
      'Dispensador IoT incluido',
      'Biosensores en tiempo real 24/7',
      'Rescates metabólicos automáticos',
      'Motor de IA adaptativo',
      'Soporte prioritario',
    ],
    ctaLabel: 'Iniciar Pro',
    stripePriceId: 'price_PRO_PLACEHOLDER',
    esDestacado: true,
  ),
  PlanModel(
    nombre: 'Elite',
    precio: '\$197',
    periodo: '/ mes',
    descripcion: 'Máxima precisión con atención médica dedicada.',
    features: [
      'Todo lo de Pro',
      'Médico IA dedicado',
      'Secuenciación ADN completa',
      'Hardware premium de biosensores',
      'Delivery de precisión ilimitado',
      'Acceso anticipado a nuevas fases',
      'Onboarding 1:1 con especialista',
    ],
    ctaLabel: 'Iniciar Elite',
    stripePriceId: 'price_ELITE_PLACEHOLDER',
  ),
];
