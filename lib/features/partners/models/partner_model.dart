// =============================================================================
// OMNI-GÉNESIS — PartnerModel
// Estado del formulario de partners + métricas del dashboard.
// Patente INAPI N° 2026-01041
// =============================================================================

class PartnerModel {
  final String nombreRestaurante;
  final String nombreContacto;
  final String email;
  final String telefono;
  final String ciudad;
  final String tipoEstablecimiento;
  final String? fichaFileName;
  final String? fichaFileContent;

  const PartnerModel({
    this.nombreRestaurante = '',
    this.nombreContacto = '',
    this.email = '',
    this.telefono = '',
    this.ciudad = '',
    this.tipoEstablecimiento = '',
    this.fichaFileName,
    this.fichaFileContent,
  });

  PartnerModel copyWith({
    String? nombreRestaurante,
    String? nombreContacto,
    String? email,
    String? telefono,
    String? ciudad,
    String? tipoEstablecimiento,
    String? fichaFileName,
    String? fichaFileContent,
  }) {
    return PartnerModel(
      nombreRestaurante: nombreRestaurante ?? this.nombreRestaurante,
      nombreContacto: nombreContacto ?? this.nombreContacto,
      email: email ?? this.email,
      telefono: telefono ?? this.telefono,
      ciudad: ciudad ?? this.ciudad,
      tipoEstablecimiento: tipoEstablecimiento ?? this.tipoEstablecimiento,
      fichaFileName: fichaFileName ?? this.fichaFileName,
      fichaFileContent: fichaFileContent ?? this.fichaFileContent,
    );
  }

  bool get isComplete =>
      nombreRestaurante.isNotEmpty &&
      nombreContacto.isNotEmpty &&
      email.isNotEmpty &&
      email.contains('@') &&
      ciudad.isNotEmpty &&
      tipoEstablecimiento.isNotEmpty;

  Map<String, dynamic> toJson() => {
        'nombreRestaurante': nombreRestaurante,
        'nombreContacto': nombreContacto,
        'email': email,
        'telefono': telefono,
        'ciudad': ciudad,
        'tipoEstablecimiento': tipoEstablecimiento,
        'fichaFileName': fichaFileName,
        'fichaContent': fichaFileContent,
      };
}

// ── Tipos de establecimiento ──────────────────────────────────────────────────
const List<String> tiposEstablecimiento = [
  'Restaurante',
  'Clínica / Centro médico',
  'Gimnasio / Centro deportivo',
  'Hotel / Spa',
  'Farmacia / Parafarmacia',
  'Otro',
];

// ── Métricas mock para el dashboard ──────────────────────────────────────────
class DashboardMetrics {
  final int usuariosActivos;
  final double revenueTotal;
  final int platosAnalizados;
  final double satisfaccion;
  final List<RevenuePoint> revenueChart;
  final List<PlatoMetric> topPlatos;

  const DashboardMetrics({
    required this.usuariosActivos,
    required this.revenueTotal,
    required this.platosAnalizados,
    required this.satisfaccion,
    required this.revenueChart,
    required this.topPlatos,
  });
}

class RevenuePoint {
  final String mes;
  final double valor;
  const RevenuePoint(this.mes, this.valor);
}

class PlatoMetric {
  final String nombre;
  final int pedidos;
  final double porcentaje;
  const PlatoMetric(this.nombre, this.pedidos, this.porcentaje);
}

// Datos mock
final DashboardMetrics mockMetrics = DashboardMetrics(
  usuariosActivos: 1_247,
  revenueTotal: 48_320.0,
  platosAnalizados: 3_891,
  satisfaccion: 94.7,
  revenueChart: [
    RevenuePoint('Ene', 3200),
    RevenuePoint('Feb', 4100),
    RevenuePoint('Mar', 3800),
    RevenuePoint('Abr', 5200),
    RevenuePoint('May', 6100),
    RevenuePoint('Jun', 7400),
    RevenuePoint('Jul', 8200),
    RevenuePoint('Ago', 9100),
    RevenuePoint('Sep', 8700),
    RevenuePoint('Oct', 10200),
    RevenuePoint('Nov', 11500),
    RevenuePoint('Dic', 12320),
  ],
  topPlatos: [
    PlatoMetric('Bowl Proteico OMNI', 892, 0.92),
    PlatoMetric('Ensalada Metabólica', 743, 0.77),
    PlatoMetric('Salmón Cetogénico', 621, 0.64),
    PlatoMetric('Smoothie Genético', 534, 0.55),
    PlatoMetric('Wrap Longevidad', 412, 0.43),
  ],
);
