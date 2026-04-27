// =============================================================================
// OMNI-GÉNESIS — FaseModel
// Modelo de datos para las fases del protocolo OMNI-GÉNESIS.
// Patente INAPI N° 2026-01041
// =============================================================================

class FaseModel {
  final int numero;
  final String nombre;
  final String descripcion;
  final String icono;

  const FaseModel({
    required this.numero,
    required this.nombre,
    required this.descripcion,
    required this.icono,
  });
}

const List<FaseModel> fases = [
  FaseModel(
    numero: 1,
    nombre: 'Diagnóstico Genético',
    descripcion:
        'Análisis de ADN y polimorfismos FTO, APOE4 para personalizar tu protocolo.',
    icono: '🧬',
  ),
  FaseModel(
    numero: 2,
    nombre: 'Perfil Metabólico',
    descripcion:
        'Biosensores IoT capturan glucosa, temperatura y ritmo circadiano en tiempo real.',
    icono: '📡',
  ),
  FaseModel(
    numero: 3,
    nombre: 'Motor de IA',
    descripcion:
        'Algoritmos de precisión térmica calculan tu ventana metabólica óptima.',
    icono: '🤖',
  ),
  FaseModel(
    numero: 4,
    nombre: 'Prescripción',
    descripcion:
        'Plan nutricional adaptativo generado por IA y validado médicamente.',
    icono: '⚕️',
  ),
  FaseModel(
    numero: 5,
    nombre: 'Rescate Metabólico',
    descripcion:
        'Delivery automático activado cuando tu IA detecta un desvío crítico.',
    icono: '🚀',
  ),
  FaseModel(
    numero: 6,
    nombre: 'Cierre del Bucle',
    descripcion:
        'Retroalimentación continua que reprograma el protocolo cada 24h.',
    icono: '🔁',
  ),
];
