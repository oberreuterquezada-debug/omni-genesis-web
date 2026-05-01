// =============================================================================
// OMNI-GÉNESIS 37 — Gemelo Digital Page
// Diseño fiel a la app móvil:
//   01 · Núcleo de Encendido (botón power + sensores IoT)
//   02 · Calibración Genómica (FTO / MC4R / TCF7L2)
//   03 · Quirófano Digital (Avatar 3D + hotspots + billboarding)
// Patente INAPI N° 2026-01041
// =============================================================================

import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';

// ── Constantes ────────────────────────────────────────────────────────────────
const double kAvatarW = 260.0;
const double kAvatarH = 480.0;
const double kLabelW = 160.0;
const double kLabelH = 80.0;
const double kLabelGap = 28.0;

// ── Enums ─────────────────────────────────────────────────────────────────────
enum PatientGender { male, female }

extension PatientGenderX on PatientGender {
  String get modelPath => this == PatientGender.male
      ? 'assets/models/male_body.glb'
      : 'assets/models/female_body.glb';
  String get label => this == PatientGender.male ? '♂  Male' : '♀  Female';
}

enum BioStatus { nominal, watch, alert, critical, genetic }

extension BioStatusX on BioStatus {
  Color get color => switch (this) {
    BioStatus.nominal => AppColors.stateNominal,
    BioStatus.watch => AppColors.stateWatch,
    BioStatus.alert => AppColors.stateAlert,
    BioStatus.critical => AppColors.stateCritical,
    BioStatus.genetic => AppColors.primaryCyan,
  };
  String get label => switch (this) {
    BioStatus.nominal => 'NOMINAL',
    BioStatus.watch => 'WATCH',
    BioStatus.alert => 'ALERT',
    BioStatus.critical => 'CRITICAL',
    BioStatus.genetic => 'GENÉTICO',
  };
}

enum GenotypeFto { tt, at, aa }

extension GenotypeFtoX on GenotypeFto {
  String get code => switch (this) {
    GenotypeFto.tt => 'TT',
    GenotypeFto.at => 'AT',
    GenotypeFto.aa => 'AA',
  };
  String get phenotype => switch (this) {
    GenotypeFto.tt => 'Homocigoto protector',
    GenotypeFto.at => 'Heterocigoto · riesgo intermedio',
    GenotypeFto.aa => 'Homocigoto de riesgo (obesidad)',
  };
  Color get indicator => switch (this) {
    GenotypeFto.tt => AppColors.stateNominal,
    GenotypeFto.at => AppColors.stateWatch,
    GenotypeFto.aa => AppColors.stateCritical,
  };
}

// ── Hotspot model ─────────────────────────────────────────────────────────────
class OrganHotspot {
  const OrganHotspot({
    required this.id,
    required this.organName,
    required this.systemLabel,
    required this.position,
    required this.status,
    required this.value,
    required this.unit,
    required this.context,
    this.labelOnLeft = false,
  });
  final String id;
  final String organName;
  final String systemLabel;
  final Offset position;
  final BioStatus status;
  final String value;
  final String unit;
  final String context;
  final bool labelOnLeft;
}

final List<OrganHotspot> _demoHotspots = [
  const OrganHotspot(
    id: 'brain',
    organName: 'CORTEZA PREFRONTAL',
    systemLabel: 'Sistema Nervioso Central',
    position: Offset(130, 52),
    status: BioStatus.nominal,
    value: '98',
    unit: '%',
    context: 'Coherencia neuronal óptima',
    labelOnLeft: false,
  ),
  const OrganHotspot(
    id: 'heart',
    organName: 'CORAZÓN',
    systemLabel: 'Sistema Cardiovascular',
    position: Offset(108, 168),
    status: BioStatus.watch,
    value: '72',
    unit: 'bpm',
    context: 'HRV: 48ms · Ritmo sinusal',
    labelOnLeft: true,
  ),
  const OrganHotspot(
    id: 'liver',
    organName: 'HÍGADO',
    systemLabel: 'Sistema Hepatobiliar',
    position: Offset(148, 200),
    status: BioStatus.nominal,
    value: '0.8',
    unit: 'U/L',
    context: 'ALT normal · Sin inflamación',
    labelOnLeft: false,
  ),
  const OrganHotspot(
    id: 'pancreas',
    organName: 'PÁNCREAS',
    systemLabel: 'Sistema Endocrino',
    position: Offset(130, 228),
    status: BioStatus.alert,
    value: '126',
    unit: 'mg/dL',
    context: 'Glucosa en ayunas elevada',
    labelOnLeft: true,
  ),
  const OrganHotspot(
    id: 'gut',
    organName: 'MICROBIOMA',
    systemLabel: 'Sistema Digestivo',
    position: Offset(130, 272),
    status: BioStatus.nominal,
    value: '87',
    unit: '%',
    context: 'Diversidad bacteriana alta',
    labelOnLeft: false,
  ),
  const OrganHotspot(
    id: 'fto',
    organName: 'FTO rs9939609',
    systemLabel: 'Polimorfismo Genético',
    position: Offset(80, 130),
    status: BioStatus.genetic,
    value: 'AT',
    unit: '',
    context: 'Riesgo intermedio obesidad',
    labelOnLeft: true,
  ),
];

// =============================================================================
//  ENTRY POINT
// =============================================================================

class GemeloDigitalPage extends StatefulWidget {
  const GemeloDigitalPage({super.key});

  @override
  State<GemeloDigitalPage> createState() => _GemeloDigitalPageState();
}

class _GemeloDigitalPageState extends State<GemeloDigitalPage> {
  // ── Sección 01 — Núcleo ───────────────────────────────────────────────────
  bool _systemOn = false;

  // ── Sección 02 — Genómica ─────────────────────────────────────────────────
  GenotypeFto? _fto;
  String? _mc4r;
  String? _tcf7l2;
  static const _genotypeOptions = ['CC', 'CT', 'TT'];

  // ── Sección 03 — Quirófano ────────────────────────────────────────────────
  PatientGender _gender = PatientGender.male;
  String? _selectedId;
  bool _modelLoading = false;
  Timer? _loadingTimer;

  OrganHotspot? get _selectedHotspot => _selectedId == null
      ? null
      : _demoHotspots.firstWhere(
          (h) => h.id == _selectedId,
          orElse: () => _demoHotspots.first,
        );

  void _startLoadingTimer() {
    _loadingTimer?.cancel();
    _loadingTimer = Timer(const Duration(seconds: 10), () {
      if (mounted) setState(() => _modelLoading = false);
    });
  }

  void _switchGender(PatientGender g) {
    if (_gender == g) return;
    setState(() {
      _gender = g;
      _modelLoading = true;
      _selectedId = null;
    });
    _startLoadingTimer();
  }

  @override
  void dispose() {
    _loadingTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.obsidian,
      body: Column(
        children: [
          _TopBar(onBack: () => Navigator.of(context).maybePop()),
          _UserHeader(),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── 01 · Núcleo de Encendido ──────────────────────────────
                  _SectionHeader(number: '01', title: 'NÚCLEO DE ENCENDIDO'),
                  _PowerNucleus(
                    isOn: _systemOn,
                    onToggle: () => setState(() => _systemOn = !_systemOn),
                  ),
                  const SizedBox(height: 40),

                  // ── 02 · Calibración Genómica ─────────────────────────────
                  _SectionHeader(number: '02', title: 'CALIBRACIÓN GENÓMICA'),
                  _GenomicCalibration(
                    fto: _fto,
                    mc4r: _mc4r,
                    tcf7l2: _tcf7l2,
                    onFto: (v) => setState(() => _fto = v),
                    onMc4r: (v) => setState(() => _mc4r = v),
                    onTcf7l2: (v) => setState(() => _tcf7l2 = v),
                    onCommit: _systemOn ? () {} : null,
                    genotypeOptions: _genotypeOptions,
                  ),
                  const SizedBox(height: 40),

                  // ── 03 · Quirófano Digital ────────────────────────────────
                  if (_systemOn) ...[
                    _SectionHeader(number: '03', title: 'QUIRÓFANO DIGITAL'),
                    _QuirofanoSection(
                      gender: _gender,
                      selectedId: _selectedId,
                      modelLoading: _modelLoading,
                      hotspots: _demoHotspots,
                      selectedHotspot: _selectedHotspot,
                      onSwitchGender: _switchGender,
                      onSelectOrgan: (id) => setState(
                        () => _selectedId = _selectedId == id ? null : id,
                      ),
                      onDeselect: () => setState(() => _selectedId = null),
                    ),
                    const SizedBox(height: 40),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
//  TOP BAR
// =============================================================================

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Container(
    height: 52,
    padding: const EdgeInsets.symmetric(horizontal: 20),
    decoration: BoxDecoration(
      color: AppColors.deepSpace,
      border: Border(
        bottom: BorderSide(color: AppColors.primaryCyan.withOpacity(0.15)),
      ),
    ),
    child: Row(
      children: [
        // Logo
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            gradient: AppColors.gradientCore,
            borderRadius: BorderRadius.circular(6),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryCyan.withOpacity(0.5),
                blurRadius: 10,
              ),
            ],
          ),
          child: const Icon(
            Icons.biotech_rounded,
            color: AppColors.textOnAccent,
            size: 15,
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Text(
                  'OMNI-GÉNESIS',
                  style: GoogleFonts.spaceGrotesk(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryCyan,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Text(
                    '37',
                    style: GoogleFonts.spaceGrotesk(
                      color: AppColors.textOnAccent,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              'NODO CERO · DASHBOARD METABÓLICO',
              style: GoogleFonts.spaceGrotesk(
                color: AppColors.primaryCyan,
                fontSize: 8,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
        const Spacer(),
        // Status dots
        Row(
          children: [
            _StatusDot(label: 'RATIONAL', active: true),
            const SizedBox(width: 16),
            _StatusDot(label: 'IoT', active: true),
          ],
        ),
        const SizedBox(width: 16),
        GestureDetector(
          onTap: onBack,
          child: Icon(
            Icons.close_rounded,
            color: AppColors.textMuted,
            size: 18,
          ),
        ),
      ],
    ),
  );
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.label, required this.active});
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: active ? AppColors.stateNominal : AppColors.stateOffline,
          boxShadow: active
              ? [BoxShadow(color: AppColors.stateNominal, blurRadius: 4)]
              : null,
        ),
      ),
      const SizedBox(width: 5),
      Text(
        label,
        style: GoogleFonts.spaceGrotesk(
          color: AppColors.textSecondary,
          fontSize: 9,
          letterSpacing: 1,
        ),
      ),
    ],
  );
}

// =============================================================================
//  USER HEADER
// =============================================================================

class _UserHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
    decoration: BoxDecoration(
      color: AppColors.voidSurface,
      border: Border(bottom: BorderSide(color: AppColors.panelOutline)),
    ),
    child: Row(
      children: [
        Icon(
          Icons.person_outline_rounded,
          color: AppColors.primaryCyan,
          size: 14,
        ),
        const SizedBox(width: 8),
        Text(
          'OG-0001-A7',
          style: GoogleFonts.spaceGrotesk(
            color: AppColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
          ),
        ),
      ],
    ),
  );
}

// =============================================================================
//  SECTION HEADER
// =============================================================================

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.number, required this.title});
  final String number, title;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
    child: Row(
      children: [
        Container(width: 32, height: 1, color: AppColors.primaryCyan),
        const SizedBox(width: 12),
        Text(
          '$number · $title',
          style: GoogleFonts.spaceGrotesk(
            color: AppColors.primaryCyan,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 3,
          ),
        ),
      ],
    ),
  );
}

// =============================================================================
//  01 · POWER NUCLEUS
// =============================================================================

class _PowerNucleus extends StatefulWidget {
  const _PowerNucleus({required this.isOn, required this.onToggle});
  final bool isOn;
  final VoidCallback onToggle;

  @override
  State<_PowerNucleus> createState() => _PowerNucleusState();
}

class _PowerNucleusState extends State<_PowerNucleus>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _rotate;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
    _pulse = Tween<double>(
      begin: 0.85,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
    _rotate = Tween<double>(begin: 0, end: 1).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cyan = AppColors.primaryCyan;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          // ── Botón circular ────────────────────────────────────────────────
          AnimatedBuilder(
            animation: _ctrl,
            builder: (_, child) => GestureDetector(
              onTap: widget.onToggle,
              child: SizedBox(
                width: 220,
                height: 220,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Anillo exterior rotante (arco)
                    CustomPaint(
                      size: const Size(220, 220),
                      painter: _ArcRingPainter(
                        progress: _rotate.value,
                        color: cyan,
                        isOn: widget.isOn,
                      ),
                    ),
                    // Anillo medio pulsante
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      width: 170 * _pulse.value,
                      height: 170 * _pulse.value,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: cyan.withOpacity(widget.isOn ? 0.5 : 0.2),
                          width: 1,
                        ),
                      ),
                    ),
                    // Anillo interior
                    Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.deepSpace,
                        border: Border.all(
                          color: cyan.withOpacity(widget.isOn ? 0.8 : 0.3),
                          width: 1.5,
                        ),
                        boxShadow: widget.isOn
                            ? [
                                BoxShadow(
                                  color: cyan.withOpacity(0.3),
                                  blurRadius: 30,
                                  spreadRadius: 5,
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.power_settings_new_rounded,
                            color: widget.isOn ? cyan : cyan.withOpacity(0.4),
                            size: 28,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'OMNI-GÉNESIS 37',
                            style: GoogleFonts.spaceGrotesk(
                              color: AppColors.textPrimary,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'SINCRONIZAR SENSORES',
                            style: GoogleFonts.spaceGrotesk(
                              color: AppColors.textMuted,
                              fontSize: 7,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: cyan.withOpacity(
                                  widget.isOn ? 0.8 : 0.3,
                                ),
                              ),
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: Text(
                              widget.isOn
                                  ? 'SISTEMA ACTIVO'
                                  : 'ENCENDER SISTEMA',
                              style: GoogleFonts.spaceGrotesk(
                                color: widget.isOn
                                    ? cyan
                                    : cyan.withOpacity(0.5),
                                fontSize: 7,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          // ── Sensores IoT ──────────────────────────────────────────────────
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _SensorChip(
                icon: Icons.monitor_heart_outlined,
                label: 'FREESTYLE LIBRE 2',
                active: widget.isOn,
              ),
              _SensorChip(
                icon: Icons.circle_outlined,
                label: 'OURA RING GEN 3',
                active: widget.isOn,
              ),
              _SensorChip(
                icon: Icons.favorite_border_rounded,
                label: 'POLAR H10',
                active: widget.isOn,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ArcRingPainter extends CustomPainter {
  const _ArcRingPainter({
    required this.progress,
    required this.color,
    required this.isOn,
  });
  final double progress;
  final Color color;
  final bool isOn;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;
    final paint = Paint()
      ..color = color.withOpacity(isOn ? 0.9 : 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    // Arco principal (270° rotante)
    const sweepAngle = 4.71; // ~270°
    final startAngle = progress * 6.28 - 1.57;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      paint,
    );

    // Arco secundario (opuesto, más tenue)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 8),
      startAngle + 3.14,
      1.57,
      false,
      paint..color = color.withOpacity(isOn ? 0.3 : 0.1),
    );

    // Glow si está encendido
    if (isOn) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        Paint()
          ..color = color.withOpacity(0.15)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }
  }

  @override
  bool shouldRepaint(_ArcRingPainter old) =>
      old.progress != progress || old.isOn != isOn;
}

class _SensorChip extends StatelessWidget {
  const _SensorChip({
    required this.icon,
    required this.label,
    required this.active,
  });
  final IconData icon;
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 300),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
    decoration: BoxDecoration(
      color: active
          ? AppColors.primaryCyan.withOpacity(0.08)
          : AppColors.panelElevated,
      borderRadius: BorderRadius.circular(6),
      border: Border.all(
        color: active
            ? AppColors.primaryCyan.withOpacity(0.5)
            : AppColors.panelOutline,
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: active ? AppColors.primaryCyan : AppColors.textMuted,
          size: 12,
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.spaceGrotesk(
            color: active ? AppColors.textPrimary : AppColors.textMuted,
            fontSize: 9,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(width: 6),
        Container(
          width: 5,
          height: 5,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? AppColors.stateNominal : AppColors.stateOffline,
            boxShadow: active
                ? [BoxShadow(color: AppColors.stateNominal, blurRadius: 4)]
                : null,
          ),
        ),
      ],
    ),
  );
}

// =============================================================================
//  02 · GENOMIC CALIBRATION
// =============================================================================

class _GenomicCalibration extends StatelessWidget {
  const _GenomicCalibration({
    required this.fto,
    required this.mc4r,
    required this.tcf7l2,
    required this.onFto,
    required this.onMc4r,
    required this.onTcf7l2,
    required this.onCommit,
    required this.genotypeOptions,
  });

  final GenotypeFto? fto;
  final String? mc4r;
  final String? tcf7l2;
  final ValueChanged<GenotypeFto> onFto;
  final ValueChanged<String?> onMc4r;
  final ValueChanged<String?> onTcf7l2;
  final VoidCallback? onCommit;
  final List<String> genotypeOptions;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final maxW = w > 900 ? 800.0 : double.infinity;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxW),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.voidSurface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.panelOutline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      width: 4,
                      height: 32,
                      decoration: const BoxDecoration(
                        gradient: AppColors.gradientCore,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'POLIMORFISMO GENÉTICO',
                            style: GoogleFonts.spaceGrotesk(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2,
                            ),
                          ),
                          Text(
                            'Perfil de respuesta metabólica',
                            style: GoogleFonts.spaceGrotesk(
                              color: AppColors.textSecondary,
                              fontSize: 10,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppColors.primaryCyan.withOpacity(0.6),
                        ),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Text(
                        'SNP v1.0',
                        style: GoogleFonts.spaceGrotesk(
                          color: AppColors.primaryCyan,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // FTO selector
                _FtoLabel(),
                const SizedBox(height: 10),
                Row(
                  children: GenotypeFto.values.map((g) {
                    final selected = fto == g;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: g == GenotypeFto.aa ? 0 : 10,
                        ),
                        child: _GenotypeChip(
                          label: g.code,
                          color: g.indicator,
                          selected: selected,
                          onTap: () => onFto(g),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
                // Fenotipo
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: fto == null
                      ? Text(
                          'Seleccione genotipo (TT / AT / AA)',
                          key: const ValueKey('hint'),
                          style: GoogleFonts.spaceGrotesk(
                            color: AppColors.textMuted,
                            fontSize: 11,
                          ),
                        )
                      : Row(
                          key: ValueKey(fto),
                          children: [
                            Icon(
                              Icons.biotech_rounded,
                              size: 13,
                              color: fto!.indicator,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              fto!.phenotype,
                              style: GoogleFonts.spaceGrotesk(
                                color: fto!.indicator,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                ),
                const SizedBox(height: 20),

                // MC4R dropdown
                _GeneDropdown(
                  geneLabel: 'GEN MC4R · RS17782313',
                  value: mc4r,
                  options: genotypeOptions,
                  onChanged: onMc4r,
                ),
                const SizedBox(height: 14),

                // TCF7L2 dropdown
                _GeneDropdown(
                  geneLabel: 'GEN TCF7L2 · RS7903146',
                  value: tcf7l2,
                  options: genotypeOptions,
                  onChanged: onTcf7l2,
                ),
                const SizedBox(height: 24),

                // Commit button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: (fto != null && onCommit != null)
                        ? onCommit
                        : null,
                    icon: const Icon(Icons.lock_outline_rounded, size: 15),
                    label: Text(
                      'COMPROMETER PERFIL GENÓMICO',
                      style: GoogleFonts.spaceGrotesk(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                        fontSize: 11,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryCyan,
                      foregroundColor: AppColors.textOnAccent,
                      disabledBackgroundColor: AppColors.panelElevated,
                      disabledForegroundColor: AppColors.textMuted,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FtoLabel extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Text(
    'GEN FTO · RS9939609',
    style: GoogleFonts.spaceGrotesk(
      color: AppColors.textSecondary,
      fontSize: 9,
      letterSpacing: 2.5,
      fontWeight: FontWeight.w600,
    ),
  );
}

class _GenotypeChip extends StatelessWidget {
  const _GenotypeChip({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: selected ? color.withOpacity(0.08) : AppColors.panelElevated,
        border: Border.all(
          color: selected ? color : AppColors.panelOutline,
          width: selected ? 1.5 : 1.0,
        ),
        borderRadius: BorderRadius.circular(6),
        boxShadow: selected
            ? [BoxShadow(color: color.withOpacity(0.25), blurRadius: 12)]
            : null,
      ),
      child: Column(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(selected ? 0.9 : 0.3),
                  blurRadius: 6,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.spaceGrotesk(
              color: selected ? color : AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: 3,
            ),
          ),
        ],
      ),
    ),
  );
}

class _GeneDropdown extends StatelessWidget {
  const _GeneDropdown({
    required this.geneLabel,
    required this.value,
    required this.options,
    required this.onChanged,
  });
  final String geneLabel;
  final String? value;
  final List<String> options;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        geneLabel,
        style: GoogleFonts.spaceGrotesk(
          color: AppColors.textSecondary,
          fontSize: 9,
          letterSpacing: 2.5,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 6),
      DropdownButtonFormField<String>(
        initialValue: value,
        dropdownColor: AppColors.panelElevated,
        iconEnabledColor: AppColors.primaryCyan,
        style: GoogleFonts.spaceGrotesk(
          color: AppColors.textPrimary,
          fontSize: 13,
          letterSpacing: 1.5,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          hintText: '— seleccionar genotipo —',
          hintStyle: GoogleFonts.spaceGrotesk(
            color: AppColors.textMuted,
            fontSize: 12,
          ),
          filled: true,
          fillColor: AppColors.panelElevated,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide(color: AppColors.panelOutline),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide(color: AppColors.panelOutline),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide(
              color: AppColors.primaryCyan.withOpacity(0.6),
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
        ),
        items: options
            .map((o) => DropdownMenuItem<String>(value: o, child: Text(o)))
            .toList(),
        onChanged: onChanged,
      ),
    ],
  );
}

// =============================================================================
//  03 · QUIRÓFANO DIGITAL
// =============================================================================

class _QuirofanoSection extends StatelessWidget {
  const _QuirofanoSection({
    required this.gender,
    required this.selectedId,
    required this.modelLoading,
    required this.hotspots,
    required this.selectedHotspot,
    required this.onSwitchGender,
    required this.onSelectOrgan,
    required this.onDeselect,
  });

  final PatientGender gender;
  final String? selectedId;
  final bool modelLoading;
  final List<OrganHotspot> hotspots;
  final OrganHotspot? selectedHotspot;
  final ValueChanged<PatientGender> onSwitchGender;
  final ValueChanged<String> onSelectOrgan;
  final VoidCallback onDeselect;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 900;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: isMobile ? _buildMobile(context) : _buildDesktop(context),
    );
  }

  Widget _buildDesktop(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Panel izquierdo
      SizedBox(
        width: 240,
        child: _LeftInfoPanel(
          hotspots: hotspots,
          selectedId: selectedId,
          onSelect: onSelectOrgan,
        ),
      ),
      const SizedBox(width: 16),
      // Canvas central
      Expanded(
        child: SizedBox(
          height: 600,
          child: _AvatarCanvas(
            gender: gender,
            selectedId: selectedId,
            modelLoading: modelLoading,
            hotspots: hotspots,
            selectedHotspot: selectedHotspot,
            onSelectOrgan: onSelectOrgan,
            onDeselect: onDeselect,
          ),
        ),
      ),
      const SizedBox(width: 16),
      // Panel derecho
      SizedBox(
        width: 240,
        child: _RightInfoPanel(
          selectedHotspot: selectedHotspot,
          gender: gender,
          onSwitchGender: onSwitchGender,
        ),
      ),
    ],
  );

  Widget _buildMobile(BuildContext context) => Column(
    children: [
      SizedBox(
        height: 500,
        child: _AvatarCanvas(
          gender: gender,
          selectedId: selectedId,
          modelLoading: modelLoading,
          hotspots: hotspots,
          selectedHotspot: selectedHotspot,
          onSelectOrgan: onSelectOrgan,
          onDeselect: onDeselect,
        ),
      ),
      const SizedBox(height: 12),
      _GenderToggleBar(current: gender, onChanged: onSwitchGender),
      if (selectedHotspot != null) ...[
        const SizedBox(height: 12),
        _BioCard(hotspot: selectedHotspot!),
      ],
    ],
  );
}

// ── Left info panel ───────────────────────────────────────────────────────────
class _LeftInfoPanel extends StatelessWidget {
  const _LeftInfoPanel({
    required this.hotspots,
    required this.selectedId,
    required this.onSelect,
  });
  final List<OrganHotspot> hotspots;
  final String? selectedId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.voidSurface,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: AppColors.panelOutline),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SISTEMAS ORGÁNICOS',
          style: GoogleFonts.spaceGrotesk(
            color: AppColors.textMuted,
            fontSize: 8,
            letterSpacing: 2.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        ...hotspots.map((h) {
          final color = h.status.color;
          final selected = selectedId == h.id;
          return GestureDetector(
            onTap: () => onSelect(h.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: selected ? color.withOpacity(0.08) : Colors.transparent,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(
                  color: selected ? color : AppColors.panelOutline,
                  width: selected ? 1.0 : 0.5,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color,
                      boxShadow: [BoxShadow(color: color, blurRadius: 4)],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      h.organName,
                      style: GoogleFonts.spaceGrotesk(
                        color: selected ? color : AppColors.textSecondary,
                        fontSize: 9,
                        letterSpacing: 0.3,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                  Text(
                    h.value + (h.unit.isNotEmpty ? ' ${h.unit}' : ''),
                    style: GoogleFonts.spaceGrotesk(
                      color: color,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    ),
  );
}

// ── Right info panel ──────────────────────────────────────────────────────────
class _RightInfoPanel extends StatelessWidget {
  const _RightInfoPanel({
    required this.selectedHotspot,
    required this.gender,
    required this.onSwitchGender,
  });
  final OrganHotspot? selectedHotspot;
  final PatientGender gender;
  final ValueChanged<PatientGender> onSwitchGender;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      _GenderToggleBar(current: gender, onChanged: onSwitchGender),
      const SizedBox(height: 12),
      if (selectedHotspot != null)
        _BioCard(hotspot: selectedHotspot!)
      else
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.voidSurface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.panelOutline),
          ),
          child: Text(
            'Toca un punto sobre el avatar para ver el biomarcador',
            style: GoogleFonts.spaceGrotesk(
              color: AppColors.textMuted,
              fontSize: 10,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ),
    ],
  );
}

// ── Avatar canvas ─────────────────────────────────────────────────────────────
class _AvatarCanvas extends StatelessWidget {
  const _AvatarCanvas({
    required this.gender,
    required this.selectedId,
    required this.modelLoading,
    required this.hotspots,
    required this.selectedHotspot,
    required this.onSelectOrgan,
    required this.onDeselect,
  });

  final PatientGender gender;
  final String? selectedId;
  final bool modelLoading;
  final List<OrganHotspot> hotspots;
  final OrganHotspot? selectedHotspot;
  final ValueChanged<String> onSelectOrgan;
  final VoidCallback onDeselect;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onDeselect,
    child: Container(
      decoration: BoxDecoration(
        color: AppColors.obsidian,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.panelOutline),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = Size(constraints.maxWidth, constraints.maxHeight);
            final avatarOrigin = Offset(
              (size.width - kAvatarW) / 2,
              (size.height - kAvatarH) / 2,
            );
            final avatarCenter =
                avatarOrigin + const Offset(kAvatarW / 2, kAvatarH / 2);

            return Stack(
              clipBehavior: Clip.none,
              children: [
                // Grid HUD
                Positioned.fill(child: _HudGrid()),

                // Aura
                Positioned.fill(child: _BiologicalAura(center: avatarCenter)),

                // Avatar Silhouette (CustomPaint — sin WebView)
                Positioned(
                  left: avatarOrigin.dx,
                  top: avatarOrigin.dy,
                  width: kAvatarW,
                  height: kAvatarH,
                  child: _AvatarSilhouette(gender: gender),
                ),

                // Connector lines
                if (selectedHotspot != null)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _ConnectorPainter(
                          hotspot: selectedHotspot!,
                          avatarOrigin: avatarOrigin,
                          canvasSize: size,
                        ),
                      ),
                    ),
                  ),

                // Hotspot dots
                ...hotspots.map((hs) {
                  final abs = avatarOrigin + hs.position;
                  return Positioned(
                    left: abs.dx - 10,
                    top: abs.dy - 10,
                    child: _HotspotDot(
                      hotspot: hs,
                      isSelected: selectedId == hs.id,
                      onTap: () => onSelectOrgan(hs.id),
                    ),
                  );
                }),

                // Floating label
                if (selectedHotspot != null)
                  _PositionedLabel(
                    hotspot: selectedHotspot!,
                    avatarOrigin: avatarOrigin,
                    canvasSize: size,
                  ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

// ── Gender toggle bar ─────────────────────────────────────────────────────────
class _GenderToggleBar extends StatelessWidget {
  const _GenderToggleBar({required this.current, required this.onChanged});
  final PatientGender current;
  final ValueChanged<PatientGender> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColors.voidSurface,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: AppColors.panelOutline),
    ),
    padding: const EdgeInsets.all(4),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: PatientGender.values.map((g) {
        final selected = current == g;
        return Expanded(
          child: GestureDetector(
            onTap: () => onChanged(g),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primaryCyan.withOpacity(0.15)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: selected ? AppColors.primaryCyan : Colors.transparent,
                ),
              ),
              child: Text(
                g.label,
                textAlign: TextAlign.center,
                style: GoogleFonts.spaceGrotesk(
                  color: selected
                      ? AppColors.primaryCyan
                      : AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    ),
  );
}

// ── Bio card ──────────────────────────────────────────────────────────────────
class _BioCard extends StatelessWidget {
  const _BioCard({required this.hotspot});
  final OrganHotspot hotspot;

  @override
  Widget build(BuildContext context) {
    final color = hotspot.status.color;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: Container(
        key: ValueKey(hotspot.id),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.voidSurface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.4)),
          boxShadow: [
            BoxShadow(color: color.withOpacity(0.12), blurRadius: 16),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                    boxShadow: [BoxShadow(color: color, blurRadius: 5)],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    hotspot.organName,
                    style: GoogleFonts.spaceGrotesk(
                      color: color,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Text(
                    hotspot.status.label,
                    style: GoogleFonts.spaceGrotesk(
                      color: color,
                      fontSize: 7,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  hotspot.value,
                  style: GoogleFonts.spaceGrotesk(
                    color: color,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (hotspot.unit.isNotEmpty) ...[
                  const SizedBox(width: 4),
                  Text(
                    hotspot.unit,
                    style: GoogleFonts.spaceGrotesk(
                      color: color.withOpacity(0.6),
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
            Text(
              hotspot.systemLabel,
              style: GoogleFonts.spaceGrotesk(
                color: AppColors.textMuted,
                fontSize: 9,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              hotspot.context,
              style: GoogleFonts.spaceGrotesk(
                color: AppColors.textSecondary,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
//  PAINTERS & ANIMATED WIDGETS
// =============================================================================

class _HudGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) => CustomPaint(painter: _GridPainter());
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.gridLine
      ..strokeWidth = 0.5;
    const step = 40.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter _) => false;
}

class _BiologicalAura extends StatefulWidget {
  const _BiologicalAura({required this.center});
  final Offset center;

  @override
  State<_BiologicalAura> createState() => _BiologicalAuraState();
}

class _BiologicalAuraState extends State<_BiologicalAura>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _breathe;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    _breathe = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _breathe,
    builder: (ctx, _) => CustomPaint(
      painter: _AuraPainter(center: widget.center, intensity: _breathe.value),
    ),
  );
}

class _AuraPainter extends CustomPainter {
  const _AuraPainter({required this.center, required this.intensity});
  final Offset center;
  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    const r = kAvatarH * 0.55;
    canvas.drawCircle(
      center,
      r * intensity,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.primaryCyan.withOpacity(0.12 * intensity),
            AppColors.bioViolet.withOpacity(0.06 * intensity),
            Colors.transparent,
          ],
          stops: const [0, 0.5, 1],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );
    canvas.drawCircle(
      center,
      r * 0.72,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..color = AppColors.primaryCyan.withOpacity(0.12 * intensity),
    );
  }

  @override
  bool shouldRepaint(_AuraPainter old) => old.intensity != intensity;
}

class _HotspotDot extends StatefulWidget {
  const _HotspotDot({
    required this.hotspot,
    required this.isSelected,
    required this.onTap,
  });
  final OrganHotspot hotspot;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  State<_HotspotDot> createState() => _HotspotDotState();
}

class _HotspotDotState extends State<_HotspotDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(
        milliseconds: widget.hotspot.status == BioStatus.genetic ? 3000 : 1200,
      ),
    )..repeat(reverse: true);
    _pulse = Tween<double>(
      begin: 0.3,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.hotspot.status.color;
    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 20,
        height: 20,
        child: AnimatedBuilder(
          animation: _pulse,
          builder: (ctx2, _) => CustomPaint(
            painter: _DotPainter(
              color: color,
              pulse: _pulse.value,
              isSelected: widget.isSelected,
            ),
          ),
        ),
      ),
    );
  }
}

class _DotPainter extends CustomPainter {
  const _DotPainter({
    required this.color,
    required this.pulse,
    required this.isSelected,
  });
  final Color color;
  final double pulse;
  final bool isSelected;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(
      c,
      9 * pulse,
      Paint()
        ..color = color.withOpacity(0.18 * pulse)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
    for (var i = 3; i >= 1; i--) {
      canvas.drawCircle(
        c,
        5.0,
        Paint()
          ..color = color.withOpacity(0.10 * i)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3.0 * i.toDouble()),
      );
    }
    canvas.drawCircle(
      c,
      4.0,
      Paint()..color = isSelected ? color : color.withOpacity(0.85),
    );
    if (isSelected) {
      canvas.drawCircle(
        c,
        8.0,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
  }

  @override
  bool shouldRepaint(_DotPainter old) =>
      old.pulse != pulse || old.isSelected != isSelected;
}

class _ConnectorPainter extends CustomPainter {
  const _ConnectorPainter({
    required this.hotspot,
    required this.avatarOrigin,
    required this.canvasSize,
  });
  final OrganHotspot hotspot;
  final Offset avatarOrigin;
  final Size canvasSize;

  @override
  void paint(Canvas canvas, Size size) {
    final color = hotspot.status.color;
    final hotspotAbs = avatarOrigin + hotspot.position;
    final labelPos = _labelPos(hotspotAbs, canvasSize);
    final lineEnd = hotspot.labelOnLeft
        ? Offset(labelPos.dx + kLabelW, labelPos.dy + kLabelH / 2)
        : Offset(labelPos.dx, labelPos.dy + kLabelH / 2);

    for (var layer = 3; layer >= 1; layer--) {
      canvas.drawLine(
        hotspotAbs,
        lineEnd,
        Paint()
          ..color = color.withOpacity(0.06 * layer)
          ..strokeWidth = layer * 3.0
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.drawLine(
      hotspotAbs,
      lineEnd,
      Paint()
        ..color = color.withOpacity(0.75)
        ..strokeWidth = 0.9
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      Offset(lineEnd.dx, lineEnd.dy - 5),
      Offset(lineEnd.dx, lineEnd.dy + 5),
      Paint()
        ..color = color.withOpacity(0.5)
        ..strokeWidth = 0.8,
    );
    canvas.drawCircle(hotspotAbs, 3.0, Paint()..color = color.withOpacity(0.4));
  }

  @override
  bool shouldRepaint(_ConnectorPainter old) =>
      old.hotspot != hotspot || old.avatarOrigin != avatarOrigin;
}

// =============================================================================
//  AVATAR SILHOUETTE (CustomPaint — sin WebView)
// =============================================================================

class _AvatarSilhouette extends StatelessWidget {
  const _AvatarSilhouette({required this.gender});
  final PatientGender gender;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _SilhouettePainter(gender: gender));
}

class _SilhouettePainter extends CustomPainter {
  const _SilhouettePainter({required this.gender});
  final PatientGender gender;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cyan = AppColors.primaryCyan;
    final paint = Paint()
      ..color = cyan.withOpacity(0.18)
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = cyan.withOpacity(0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    // ── Cabeza ────────────────────────────────────────────────────────────────
    final headR = size.width * 0.13;
    final headC = Offset(cx, headR + 8);
    canvas.drawCircle(headC, headR, paint);
    canvas.drawCircle(headC, headR, stroke);

    // ── Cuello ────────────────────────────────────────────────────────────────
    final neckTop = headC.dy + headR;
    final neckBottom = neckTop + size.height * 0.04;
    final neckW = size.width * 0.07;
    final neckPath = Path()
      ..moveTo(cx - neckW, neckTop)
      ..lineTo(cx - neckW, neckBottom)
      ..lineTo(cx + neckW, neckBottom)
      ..lineTo(cx + neckW, neckTop)
      ..close();
    canvas.drawPath(neckPath, paint);
    canvas.drawPath(neckPath, stroke);

    // ── Torso ─────────────────────────────────────────────────────────────────
    final shoulderY = neckBottom;
    final shoulderW = gender == PatientGender.male
        ? size.width * 0.42
        : size.width * 0.36;
    final waistY = shoulderY + size.height * 0.22;
    final waistW = gender == PatientGender.male
        ? size.width * 0.28
        : size.width * 0.24;
    final hipY = waistY + size.height * 0.08;
    final hipW = gender == PatientGender.male
        ? size.width * 0.32
        : size.width * 0.38;

    final torsoPath = Path()
      ..moveTo(cx - shoulderW, shoulderY)
      ..lineTo(cx - waistW, waistY)
      ..lineTo(cx - hipW, hipY)
      ..lineTo(cx + hipW, hipY)
      ..lineTo(cx + waistW, waistY)
      ..lineTo(cx + shoulderW, shoulderY)
      ..close();
    canvas.drawPath(torsoPath, paint);
    canvas.drawPath(torsoPath, stroke);

    // ── Brazos ────────────────────────────────────────────────────────────────
    final armW = size.width * 0.09;
    final armEndY = shoulderY + size.height * 0.28;
    // Izquierdo
    final leftArm = Path()
      ..moveTo(cx - shoulderW, shoulderY)
      ..lineTo(cx - shoulderW - armW, shoulderY + size.height * 0.02)
      ..lineTo(cx - shoulderW - armW, armEndY)
      ..lineTo(cx - shoulderW, armEndY)
      ..close();
    canvas.drawPath(leftArm, paint);
    canvas.drawPath(leftArm, stroke);
    // Derecho
    final rightArm = Path()
      ..moveTo(cx + shoulderW, shoulderY)
      ..lineTo(cx + shoulderW + armW, shoulderY + size.height * 0.02)
      ..lineTo(cx + shoulderW + armW, armEndY)
      ..lineTo(cx + shoulderW, armEndY)
      ..close();
    canvas.drawPath(rightArm, paint);
    canvas.drawPath(rightArm, stroke);

    // ── Piernas ───────────────────────────────────────────────────────────────
    final legW = size.width * 0.14;
    final legEndY = size.height - 12;
    final kneeY = hipY + (legEndY - hipY) * 0.5;
    // Izquierda
    final leftLeg = Path()
      ..moveTo(cx - legW * 0.1, hipY)
      ..lineTo(cx - legW * 1.2, kneeY)
      ..lineTo(cx - legW * 1.2, legEndY)
      ..lineTo(cx - legW * 0.1, legEndY)
      ..close();
    canvas.drawPath(leftLeg, paint);
    canvas.drawPath(leftLeg, stroke);
    // Derecha
    final rightLeg = Path()
      ..moveTo(cx + legW * 0.1, hipY)
      ..lineTo(cx + legW * 1.2, kneeY)
      ..lineTo(cx + legW * 1.2, legEndY)
      ..lineTo(cx + legW * 0.1, legEndY)
      ..close();
    canvas.drawPath(rightLeg, paint);
    canvas.drawPath(rightLeg, stroke);

    // ── Líneas internas (anatomía HUD) ────────────────────────────────────────
    final hudPaint = Paint()
      ..color = cyan.withOpacity(0.12)
      ..strokeWidth = 0.6
      ..style = PaintingStyle.stroke;
    // Columna vertebral
    canvas.drawLine(Offset(cx, neckBottom), Offset(cx, hipY), hudPaint);
    // Clavículas
    canvas.drawLine(
      Offset(cx, shoulderY + 4),
      Offset(cx - shoulderW * 0.8, shoulderY + 4),
      hudPaint,
    );
    canvas.drawLine(
      Offset(cx, shoulderY + 4),
      Offset(cx + shoulderW * 0.8, shoulderY + 4),
      hudPaint,
    );
    // Costillas (3 pares)
    for (var i = 1; i <= 3; i++) {
      final ry = shoulderY + size.height * 0.04 * i;
      final rw = waistW + (shoulderW - waistW) * (1 - i / 4);
      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx, ry), width: rw * 1.6, height: 14),
        math.pi,
        math.pi,
        false,
        hudPaint,
      );
    }

    // ── Glow scan line ────────────────────────────────────────────────────────
    final scanPaint = Paint()
      ..color = cyan.withOpacity(0.06)
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(cx - shoulderW, shoulderY + size.height * 0.12),
      Offset(cx + shoulderW, shoulderY + size.height * 0.12),
      scanPaint,
    );
  }

  @override
  bool shouldRepaint(_SilhouettePainter old) => old.gender != gender;
}

// ── Label position helper ─────────────────────────────────────────────────────
Offset _labelPos(Offset hotspotAbs, Size canvasSize) {
  final x = hotspotAbs.dx < canvasSize.width / 2
      ? (hotspotAbs.dx - kLabelGap - kLabelW).clamp(
          8.0,
          canvasSize.width - kLabelW - 8,
        )
      : (hotspotAbs.dx + kLabelGap).clamp(8.0, canvasSize.width - kLabelW - 8);
  final y = (hotspotAbs.dy - kLabelH / 2).clamp(
    8.0,
    canvasSize.height - kLabelH - 8,
  );
  return Offset(x, y);
}

class _PositionedLabel extends StatelessWidget {
  const _PositionedLabel({
    required this.hotspot,
    required this.avatarOrigin,
    required this.canvasSize,
  });
  final OrganHotspot hotspot;
  final Offset avatarOrigin;
  final Size canvasSize;

  @override
  Widget build(BuildContext context) {
    final abs = avatarOrigin + hotspot.position;
    final pos = _labelPos(abs, canvasSize);
    return Positioned(
      left: pos.dx,
      top: pos.dy,
      child: _FloatingLabel(hotspot: hotspot),
    );
  }
}

class _FloatingLabel extends StatefulWidget {
  const _FloatingLabel({required this.hotspot});
  final OrganHotspot hotspot;

  @override
  State<_FloatingLabel> createState() => _FloatingLabelState();
}

class _FloatingLabelState extends State<_FloatingLabel>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    )..forward();
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: Offset(widget.hotspot.labelOnLeft ? 0.12 : -0.12, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hs = widget.hotspot;
    final color = hs.status.color;
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: Container(
          width: kLabelW,
          height: kLabelH,
          decoration: BoxDecoration(
            color: AppColors.panelElevated.withOpacity(0.95),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: color.withOpacity(0.4), width: 0.8),
            boxShadow: [
              BoxShadow(color: color.withOpacity(0.2), blurRadius: 12),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.10),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(6),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color,
                        boxShadow: [BoxShadow(color: color, blurRadius: 4)],
                      ),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        hs.organName,
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 7.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                          color: color,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(
                        hs.status.label,
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 6,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            hs.value,
                            style: GoogleFonts.spaceGrotesk(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: color,
                            ),
                          ),
                          if (hs.unit.isNotEmpty) ...[
                            const SizedBox(width: 3),
                            Text(
                              hs.unit,
                              style: GoogleFonts.spaceGrotesk(
                                fontSize: 9,
                                color: color.withOpacity(0.6),
                              ),
                            ),
                          ],
                        ],
                      ),
                      Text(
                        hs.context,
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 8.5,
                          letterSpacing: 0.2,
                          color: AppColors.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
