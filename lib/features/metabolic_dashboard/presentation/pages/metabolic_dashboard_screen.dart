// =============================================================================
// OMNI-GÉNESIS 37 — MetabolicDashboardScreen V2.0
// "El Quirófano Digital" — Gemelo 3D con Billboarding de Biomarcadores
//
// Arquitectura de capas (Stack bottom→top):
//   [0] HudGridBackground (fondo persistente)
//   [1] ModelViewer / AvatarPlaceholder (Gemelo 3D)
//   [2] BiologicalAura (aura radial animada según estado metabólico)
//   [3] CustomPaint: ConnectorLines (líneas de billboarding)
//   [4] HotspotDots (puntos interactivos sobre órganos)
//   [5] BiomarkerLabels (cards flotantes — visible al seleccionar)
//   [6] HeaderHUD (superposición top)
//   [7] GenderToggle + FooterCTA (superposición bottom)
//
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';

import '../../../../core/blocs/user/user_bloc.dart';
import '../../../../core/blocs/user/user_state.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/glass_back_button.dart';
import '../../../../core/services/gemini_medical_service.dart';
import '../../../../core/services/pdf_export_service.dart';
import '../../domain/entities/biological_state.dart';
import '../bloc/metabolic_dashboard_bloc.dart';
import '../bloc/metabolic_dashboard_event.dart';
import '../bloc/metabolic_dashboard_state.dart';
import '../cubit/digital_twin_cubit.dart';
import '../cubit/digital_twin_state.dart';
import '../widgets/hud_grid_background.dart';

// ═══════════════════════════════════════════════════════════════════════════════
//  ENTRY POINT
// ═══════════════════════════════════════════════════════════════════════════════

class MetabolicDashboardScreen extends StatelessWidget {
  const MetabolicDashboardScreen({super.key, this.onNavigateToMarketplace});

  final VoidCallback? onNavigateToMarketplace;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              MetabolicDashboardBloc()..add(const MetabolicDashboardStarted()),
        ),
        BlocProvider(create: (_) => DigitalTwinCubit()),
      ],
      child: _QuirofanoView(onNavigateToMarketplace: onNavigateToMarketplace),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  VISTA PRINCIPAL
// ═══════════════════════════════════════════════════════════════════════════════

class _QuirofanoView extends StatefulWidget {
  const _QuirofanoView({this.onNavigateToMarketplace});

  final VoidCallback? onNavigateToMarketplace;

  @override
  State<_QuirofanoView> createState() => _QuirofanoViewState();
}

class _QuirofanoViewState extends State<_QuirofanoView> {
  @override
  void initState() {
    super.initState();
    // Sincronizar género desde UserBloc al DigitalTwinCubit
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userState = context.read<UserBloc>().state;
      if (userState is UserIdentified) {
        context.read<DigitalTwinCubit>().setGenderFromUser(userState.gender);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MetabolicDashboardBloc, MetabolicDashboardUiState>(
      listener: (context, state) {
        // Puente: biométricos BLoC → DigitalTwinCubit
        if (state is MetabolicDashboardActive) {
          context.read<DigitalTwinCubit>().updateFromBiometrics(state);
        }
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: AppColors.obsidian,
        appBar: _buildAppBar(),
        body: Stack(
          children: [
            HudGridBackground(
              child: SafeArea(
                child: BlocBuilder<MetabolicDashboardBloc, MetabolicDashboardUiState>(
                  builder: (context, bioState) => Column(
                    children: [
                      // ── Header BLE ──────────────────────────────────────────────
                      if (bioState is MetabolicDashboardActive)
                        _BleStatusHeader(state: bioState),

                      // ── Canvas del Gemelo Digital ───────────────────────────────
                      Expanded(
                        child: GestureDetector(
                          onTap: () =>
                              context.read<DigitalTwinCubit>().deselectOrgan(),
                          child: _DigitalTwinCanvas(bioState: bioState),
                        ),
                      ),

                      // ── Selector de género + CTA ────────────────────────────────
                      _BottomControlBar(
                        bioState: bioState,
                        onAnalyze: _onAnalyze,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Botón de retroceso glassmorphism
            const GlassBackButton(),
          ],
        ),
      ),
    );
  }

  void _onAnalyze() {
    HapticFeedback.mediumImpact();
    context
        .read<MetabolicDashboardBloc>()
        .add(const MetabolicDashboardAnalyzeRequested());
    widget.onNavigateToMarketplace?.call();
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      toolbarHeight: 60,
      title: Row(
        children: [
          Container(
            width: 28, height: 28,
            decoration: BoxDecoration(
              gradient: AppColors.gradientCore,
              borderRadius: BorderRadius.circular(6),
              boxShadow: [
                BoxShadow(color: AppColors.primaryCyan.withOpacity(0.5), blurRadius: 10),
              ],
            ),
            child: const Icon(Icons.biotech_rounded,
                color: AppColors.textOnAccent, size: 15),
          ),
          const SizedBox(width: AppDimensions.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('GEMELO DIGITAL · V2.0',
                  style: GoogleFonts.orbitron(
                    color: AppColors.textPrimary, fontSize: 12,
                    fontWeight: FontWeight.w800, letterSpacing: 3.0,
                  )),
              Text(AppStrings.nodeLabel,
                  style: GoogleFonts.rajdhani(
                    color: AppColors.primaryCyan, fontSize: 9, letterSpacing: 2.2,
                  )),
            ],
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: AppDimensions.md),
          child: Center(
            child: Text('INAPI',
                style: GoogleFonts.orbitron(
                    color: AppColors.textMuted, fontSize: 9, letterSpacing: 2)),
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  CANVAS DEL GEMELO DIGITAL
// ═══════════════════════════════════════════════════════════════════════════════

class _DigitalTwinCanvas extends StatelessWidget {
  const _DigitalTwinCanvas({required this.bioState});

  final MetabolicDashboardUiState bioState;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DigitalTwinCubit, DigitalTwinState>(
      builder: (context, twinState) {
        final ready = twinState is DigitalTwinReady ? twinState : null;
        final bioActive = bioState is MetabolicDashboardActive
            ? bioState as MetabolicDashboardActive
            : null;

        return LayoutBuilder(
          builder: (context, constraints) {
            final canvasSize = Size(constraints.maxWidth, constraints.maxHeight);
            final avatarTopLeft = Offset(
              (canvasSize.width - kAvatarWidth) / 2,
              (canvasSize.height - kAvatarHeight) / 2,
            );

            return Stack(
              clipBehavior: Clip.none,
              children: [
                // [1] Aura biológica detrás del avatar
                if (bioActive != null)
                  Positioned.fill(
                    child: _BiologicalAuraLayer(
                      biologicalState: bioActive.biologicalState,
                      avatarCenter: avatarTopLeft +
                          const Offset(kAvatarWidth / 2, kAvatarHeight / 2),
                    ),
                  ),

                // [2] Avatar 3D (ModelViewer) o Placeholder holográfico
                Positioned(
                  left: avatarTopLeft.dx,
                  top:  avatarTopLeft.dy,
                  width:  kAvatarWidth,
                  height: kAvatarHeight,
                  child: ready != null
                      ? _AvatarLayer(gender: ready.gender)
                      : const _AvatarLayer(gender: PatientGender.male),
                ),

                // [3] Líneas de conector (CustomPaint sobre canvas completo)
                if (ready != null && ready.selectedSystem != null)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _ConnectorLinePainter(
                          hotspot:      ready.selectedHotspot!,
                          avatarOrigin: avatarTopLeft,
                          canvasSize:   canvasSize,
                        ),
                      ),
                    ),
                  ),

                // [4] Hotspot dots (interactivos)
                if (ready != null)
                  ...ready.hotspots.map((hs) {
                    final absPos = avatarTopLeft + hs.position;
                    return Positioned(
                      left: absPos.dx - 10,
                      top:  absPos.dy - 10,
                      child: _HotspotDot(
                        hotspot:    hs,
                        isSelected: ready.selectedSystem == hs.system,
                        onTap: () {
                          HapticFeedback.lightImpact();
                          context.read<DigitalTwinCubit>().selectOrgan(hs.system);
                        },
                      ),
                    );
                  }),

                // [5] BiomarkerLabel (billboarding flotante)
                if (ready?.selectedHotspot != null)
                  _PositionedBiomarkerLabel(
                    hotspot:      ready!.selectedHotspot!,
                    avatarOrigin: avatarTopLeft,
                    canvasSize:   canvasSize,
                  ),

                // [6] Overlay de estado si no hay datos
                if (bioState is MetabolicDashboardSearching ||
                    bioState is MetabolicDashboardInitial)
                  Positioned.fill(child: _ScanningOverlay()),
              ],
            );
          },
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  CAPA DEL AVATAR (ModelViewer + Placeholder holográfico)
// ═══════════════════════════════════════════════════════════════════════════════

class _AvatarLayer extends StatelessWidget {
  const _AvatarLayer({required this.gender});

  final PatientGender gender;

  @override
  Widget build(BuildContext context) {
    return ModelViewer(
      src: gender.modelPath,
      alt: 'Gemelo Digital OMNI-GÉNESIS 37',
      autoRotate: false,
      cameraControls: true,
      backgroundColor: const Color(0x00000000),
      shadowIntensity: 0,
      ar: false,
      disableZoom: false,
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  AURA BIOLÓGICA (detrás del avatar)
// ═══════════════════════════════════════════════════════════════════════════════

class _BiologicalAuraLayer extends StatefulWidget {
  const _BiologicalAuraLayer({
    required this.biologicalState,
    required this.avatarCenter,
  });

  final BiologicalState biologicalState;
  final Offset          avatarCenter;

  @override
  State<_BiologicalAuraLayer> createState() => _BiologicalAuraLayerState();
}

class _BiologicalAuraLayerState extends State<_BiologicalAuraLayer>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double>   _breathe;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2400))
      ..repeat(reverse: true);
    _breathe = Tween<double>(begin: 0.50, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _breathe,
      builder: (_, __) => CustomPaint(
        painter: _AuraPainter(
          center:    widget.avatarCenter,
          primary:   widget.biologicalState.auraColor,
          secondary: widget.biologicalState.auraColorDeep,
          intensity: _breathe.value,
        ),
      ),
    );
  }
}

class _AuraPainter extends CustomPainter {
  const _AuraPainter({
    required this.center,
    required this.primary,
    required this.secondary,
    required this.intensity,
  });

  final Offset center;
  final Color  primary, secondary;
  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    const r = kAvatarHeight * 0.62;
    canvas.drawCircle(
      center, r * intensity,
      Paint()
        ..shader = RadialGradient(colors: [
          primary.withOpacity(0.18 * intensity),
          secondary.withOpacity(0.08 * intensity),
          Colors.transparent,
        ], stops: const [0, 0.5, 1]).createShader(
            Rect.fromCircle(center: center, radius: r)));

    canvas.drawCircle(
      center, r * 0.48 * intensity,
      Paint()
        ..shader = RadialGradient(
            colors: [primary.withOpacity(0.28 * intensity), Colors.transparent])
            .createShader(Rect.fromCircle(center: center, radius: r * 0.48)));

    canvas.drawCircle(
      center, r * 0.78,
      Paint()
        ..style       = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color       = primary.withOpacity(0.15 * intensity));
  }

  @override
  bool shouldRepaint(_AuraPainter old) =>
      old.intensity != intensity || old.primary != primary;
}

// ═══════════════════════════════════════════════════════════════════════════════
//  HOTSPOT DOT — Punto interactivo sobre el órgano
// ═══════════════════════════════════════════════════════════════════════════════

class _HotspotDot extends StatefulWidget {
  const _HotspotDot({
    required this.hotspot,
    required this.isSelected,
    required this.onTap,
  });

  final OrganHotspot hotspot;
  final bool         isSelected;
  final VoidCallback onTap;

  @override
  State<_HotspotDot> createState() => _HotspotDotState();
}

class _HotspotDotState extends State<_HotspotDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double>   _pulse;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.hotspot.status == BioStatus.genetic
          ? 3000 : 1200),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.3, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color  = widget.hotspot.status.color;
    final isGene = widget.hotspot.status == BioStatus.genetic;

    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 20, height: 20,
        child: AnimatedBuilder(
          animation: _pulse,
          builder: (_, __) => CustomPaint(
            painter: _HotspotDotPainter(
              color:      color,
              pulse:      _pulse.value,
              isSelected: widget.isSelected,
              isGenetic:  isGene,
            ),
          ),
        ),
      ),
    );
  }
}

class _HotspotDotPainter extends CustomPainter {
  const _HotspotDotPainter({
    required this.color,
    required this.pulse,
    required this.isSelected,
    required this.isGenetic,
  });

  final Color  color;
  final double pulse;
  final bool   isSelected, isGenetic;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);

    // Anillo exterior pulsante
    canvas.drawCircle(
      c, 9 * pulse,
      Paint()
        ..color      = color.withOpacity(isGenetic ? 0.12 : 0.20 * pulse)
        ..style      = PaintingStyle.stroke
        ..strokeWidth = 0.8);

    // Glow del punto central
    for (var i = 3; i >= 1; i--) {
      canvas.drawCircle(
        c, 5.0,
        Paint()..color = color.withOpacity(0.10 * i)
               ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3.0 * i));
    }

    // Punto sólido interior
    canvas.drawCircle(c, 4.0,
        Paint()..color = isSelected ? color : color.withOpacity(0.85));

    // Anillo de selección
    if (isSelected) {
      canvas.drawCircle(
        c, 8.0,
        Paint()
          ..color      = color
          ..style      = PaintingStyle.stroke
          ..strokeWidth = 1.5);
    }
  }

  @override
  bool shouldRepaint(_HotspotDotPainter old) =>
      old.pulse != pulse || old.isSelected != isSelected;
}

// ═══════════════════════════════════════════════════════════════════════════════
//  CONNECTOR LINE PAINTER — Línea fina del billboarding
// ═══════════════════════════════════════════════════════════════════════════════

class _ConnectorLinePainter extends CustomPainter {
  const _ConnectorLinePainter({
    required this.hotspot,
    required this.avatarOrigin,
    required this.canvasSize,
  });

  final OrganHotspot hotspot;
  final Offset       avatarOrigin;
  final Size         canvasSize;

  @override
  void paint(Canvas canvas, Size size) {
    final color      = hotspot.status.color;
    final hotspotAbs = avatarOrigin + hotspot.position;
    final labelPos   = _computeLabelPosition(hotspotAbs, canvasSize);

    // Punto de conexión en el borde del label
    final lineEnd = hotspot.labelOnLeft
        ? Offset(labelPos.dx + kLabelWidth, labelPos.dy + kLabelHeight / 2)
        : Offset(labelPos.dx,               labelPos.dy + kLabelHeight / 2);

    // ── Glow en capas (más exterior = más difuso) ────────────────────────────
    for (var layer = 3; layer >= 1; layer--) {
      canvas.drawLine(
        hotspotAbs, lineEnd,
        Paint()
          ..color       = color.withOpacity(0.06 * layer)
          ..strokeWidth = layer * 3.0
          ..strokeCap   = StrokeCap.round);
    }

    // ── Línea principal ──────────────────────────────────────────────────────
    canvas.drawLine(
      hotspotAbs, lineEnd,
      Paint()
        ..color       = color.withOpacity(0.75)
        ..strokeWidth = 0.9
        ..strokeCap   = StrokeCap.round);

    // ── Tick horizontal en el extremo del label ──────────────────────────────
    canvas.drawLine(
      Offset(lineEnd.dx, lineEnd.dy - 5),
      Offset(lineEnd.dx, lineEnd.dy + 5),
      Paint()
        ..color       = color.withOpacity(0.5)
        ..strokeWidth = 0.8);

    // ── Círculo en el hotspot ────────────────────────────────────────────────
    canvas.drawCircle(hotspotAbs, 3.0,
        Paint()..color = color.withOpacity(0.4));
  }

  @override
  bool shouldRepaint(_ConnectorLinePainter old) =>
      old.hotspot != hotspot || old.avatarOrigin != avatarOrigin;
}

// ═══════════════════════════════════════════════════════════════════════════════
//  BIOMARKER LABEL — Card flotante de billboarding
// ═══════════════════════════════════════════════════════════════════════════════

class _PositionedBiomarkerLabel extends StatelessWidget {
  const _PositionedBiomarkerLabel({
    required this.hotspot,
    required this.avatarOrigin,
    required this.canvasSize,
  });

  final OrganHotspot hotspot;
  final Offset       avatarOrigin;
  final Size         canvasSize;

  @override
  Widget build(BuildContext context) {
    final hotspotAbs = avatarOrigin + hotspot.position;
    final pos        = _computeLabelPosition(hotspotAbs, canvasSize);

    return Positioned(
      left: pos.dx,
      top:  pos.dy,
      child: _BiomarkerLabel(hotspot: hotspot),
    );
  }
}

Offset _computeLabelPosition(Offset hotspotAbs, Size canvasSize) {
  final x = hotspotAbs.dx < canvasSize.width / 2
      // Label a la IZQUIERDA del hotspot
      ? (hotspotAbs.dx - kLabelGap - kLabelWidth)
            .clamp(8.0, canvasSize.width - kLabelWidth - 8)
      // Label a la DERECHA del hotspot
      : (hotspotAbs.dx + kLabelGap)
            .clamp(8.0, canvasSize.width - kLabelWidth - 8);

  final y = (hotspotAbs.dy - kLabelHeight / 2)
      .clamp(8.0, canvasSize.height - kLabelHeight - 8);

  return Offset(x, y);
}

class _BiomarkerLabel extends StatefulWidget {
  const _BiomarkerLabel({required this.hotspot});
  final OrganHotspot hotspot;

  @override
  State<_BiomarkerLabel> createState() => _BiomarkerLabelState();
}

class _BiomarkerLabelState extends State<_BiomarkerLabel>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double>   _fade;
  late Animation<Offset>   _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 280))
      ..forward();
    _fade  = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: Offset(widget.hotspot.labelOnLeft ? 0.15 : -0.15, 0),
      end:   Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hs    = widget.hotspot;
    final color = hs.status.color;

    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: Container(
          width: kLabelWidth,
          height: kLabelHeight,
          decoration: BoxDecoration(
            color:        AppColors.panelElevated.withOpacity(0.92),
            borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
            border:       Border.all(color: color.withOpacity(0.45), width: 0.8),
            boxShadow: [
              BoxShadow(
                color:       color.withOpacity(0.25),
                blurRadius:  14,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header del card ──────────────────────────────────────────────
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color:        color.withOpacity(0.10),
                  borderRadius: const BorderRadius.only(
                    topLeft:  Radius.circular(AppDimensions.radiusSm),
                    topRight: Radius.circular(AppDimensions.radiusSm),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 5, height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color,
                        boxShadow: [BoxShadow(color: color, blurRadius: 4)],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        hs.system.anatomicalName,
                        style: GoogleFonts.orbitron(
                          fontSize: 8.5, fontWeight: FontWeight.w700,
                          letterSpacing: 1.8, color: color,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(
                        hs.status.label,
                        style: GoogleFonts.orbitron(
                          fontSize: 6, fontWeight: FontWeight.w700,
                          letterSpacing: 1, color: color,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Cuerpo del card ──────────────────────────────────────────────
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Valor principal
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            hs.value,
                            style: GoogleFonts.orbitron(
                              fontSize: 20, fontWeight: FontWeight.w700,
                              color: color,
                            ),
                          ),
                          if (hs.unit.isNotEmpty) ...[
                            const SizedBox(width: 4),
                            Text(
                              hs.unit,
                              style: GoogleFonts.rajdhani(
                                fontSize: 10, color: color.withOpacity(0.65),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      // Subsistema
                      Text(
                        hs.system.systemLabel,
                        style: GoogleFonts.rajdhani(
                          fontSize: 8.5, letterSpacing: 0.8,
                          color: AppColors.textMuted,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 1),
                      // Contexto clínico
                      Text(
                        hs.context,
                        style: GoogleFonts.rajdhani(
                          fontSize: 9.5, letterSpacing: 0.3,
                          fontWeight: FontWeight.w600,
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

// ═══════════════════════════════════════════════════════════════════════════════
//  HEADER BLE (lecturas en tiempo real)
// ═══════════════════════════════════════════════════════════════════════════════

class _BleStatusHeader extends StatelessWidget {
  const _BleStatusHeader({required this.state});
  final MetabolicDashboardActive state;

  @override
  Widget build(BuildContext context) {
    final bio = state.biologicalState;
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.md, vertical: 8),
      color: AppColors.obsidian.withOpacity(0.80),
      child: Row(
        children: [
          _ReadingChip(
            label: 'GLUCOSA',
            value: state.glucoseMgDl.toStringAsFixed(1),
            unit:  'mg/dL',
            color: bio.auraColor,
          ),
          const SizedBox(width: 8),
          _ReadingChip(
            label: 'HRV',
            value: state.hrvMs.toStringAsFixed(0),
            unit:  'ms',
            color: bio.auraColor,
          ),
          const Spacer(),
          _BlePulseDot(status: state.bleStatus),
        ],
      ),
    );
  }
}

class _ReadingChip extends StatelessWidget {
  const _ReadingChip({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  final String label, value, unit;
  final Color  color;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color:        color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
        border:       Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(label,
              style: GoogleFonts.orbitron(
                fontSize: 6.5, letterSpacing: 1.6,
                color: color.withOpacity(0.7))),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value,
                  style: GoogleFonts.orbitron(
                    fontSize: 17, fontWeight: FontWeight.w700, color: color)),
              const SizedBox(width: 2),
              Text(unit,
                  style: GoogleFonts.rajdhani(
                    fontSize: 8, color: color.withOpacity(0.6))),
            ],
          ),
        ],
      ),
    );
  }
}

class _BlePulseDot extends StatefulWidget {
  const _BlePulseDot({required this.status});
  final BleStatus status;

  @override
  State<_BlePulseDot> createState() => _BlePulseDotState();
}

class _BlePulseDotState extends State<_BlePulseDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double>   _p;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800))
      ..repeat(reverse: true);
    _p = Tween<double>(begin: 0.3, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.status.isConnected
        ? AppColors.stateNominal
        : AppColors.stateWatch;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _p,
          builder: (_, __) => Container(
            width: 9, height: 9,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(
                  widget.status.isConnected ? 1.0 : _p.value),
              boxShadow: [
                BoxShadow(
                  color:     color.withOpacity(0.6),
                  blurRadius: widget.status.isConnected ? 6 : _p.value * 10),
              ],
            ),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          widget.status.isConnected ? 'BLE ●' : 'BLE ○',
          style: GoogleFonts.orbitron(
            fontSize: 6.5, letterSpacing: 1.2,
            color: color.withOpacity(0.85))),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  BOTTOM CONTROL BAR (Gender Toggle + CTA)
// ═══════════════════════════════════════════════════════════════════════════════

class _BottomControlBar extends StatelessWidget {
  const _BottomControlBar({
    required this.bioState,
    required this.onAnalyze,
  });

  final MetabolicDashboardUiState bioState;
  final VoidCallback onAnalyze;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DigitalTwinCubit, DigitalTwinState>(
      builder: (context, twinState) {
        final ready = twinState is DigitalTwinReady ? twinState : null;
        return Container(
          padding: const EdgeInsets.fromLTRB(
              AppDimensions.md, AppDimensions.sm,
              AppDimensions.md, AppDimensions.md),
          color: AppColors.obsidian.withOpacity(0.80),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── GENESIS PROTOCOLO Button ─────────────────────────────────────
              _GenesisProtocoloButton(
                onPressed: () => _showDigitalTwinReport(context, bioState),
              ),
              const SizedBox(height: AppDimensions.sm),

              // ── CTA Marketplace ───────────────────────────────────────────────
              if (bioState is MetabolicDashboardActive)
                _AnalyzeCtaButton(
                  bio:       (bioState as MetabolicDashboardActive).biologicalState,
                  onPressed: onAnalyze,
                ),
            ],
          ),
        );
      },
    );
  }
}

// ─── Gender Toggle ────────────────────────────────────────────────────────────

class _GenderToggle extends StatelessWidget {
  const _GenderToggle({required this.selected, required this.onSelect});

  final PatientGender selected;
  final void Function(PatientGender) onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: PatientGender.values.map((g) {
        final isSelected = g == selected;
        return GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            onSelect(g);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 6),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color:        isSelected
                  ? AppColors.primaryCyan.withOpacity(0.15)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
              border: Border.all(
                color:  isSelected
                    ? AppColors.primaryCyan.withOpacity(0.6)
                    : AppColors.panelOutline,
                width: isSelected ? 1.0 : 0.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(g.icon,
                    size: 14,
                    color: isSelected
                        ? AppColors.primaryCyan
                        : AppColors.textMuted),
                const SizedBox(width: 6),
                Text(
                  g.label,
                  style: GoogleFonts.orbitron(
                    fontSize: 8,
                    letterSpacing: 1.8,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                    color: isSelected
                        ? AppColors.primaryCyan
                        : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ─── CTA Analizar ─────────────────────────────────────────────────────────────

class _AnalyzeCtaButton extends StatefulWidget {
  const _AnalyzeCtaButton({required this.bio, required this.onPressed});

  final BiologicalState bio;
  final VoidCallback    onPressed;

  @override
  State<_AnalyzeCtaButton> createState() => _AnalyzeCtaButtonState();
}

class _AnalyzeCtaButtonState extends State<_AnalyzeCtaButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double>   _shimmer;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2200))
      ..repeat();
    _shimmer = Tween<double>(begin: -2.0, end: 3.0).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onPressed,
      child: AnimatedBuilder(
        animation: _shimmer,
        builder: (_, __) => AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          width: double.infinity,
          height: 50,
          decoration: BoxDecoration(
            gradient:     widget.bio.ctaGradient,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            boxShadow: [
              BoxShadow(
                color:        widget.bio.auraColor.withOpacity(0.40),
                blurRadius:   16,
                spreadRadius: 1,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                child: CustomPaint(
                  painter: _ShimmerSweep(progress: _shimmer.value),
                  child: const SizedBox.expand(),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.document_scanner_rounded,
                      color: Colors.white, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'ANALIZAR REQUERIMIENTO BIOMÉDICO',
                    style: GoogleFonts.orbitron(
                      color: Colors.white, fontSize: 10,
                      fontWeight: FontWeight.w700, letterSpacing: 1.2),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShimmerSweep extends CustomPainter {
  const _ShimmerSweep({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width * ((progress + 2.0) / 5.0);
    canvas.drawRect(
      Rect.fromLTWH(x - 70, 0, 140, size.height),
      Paint()
        ..shader = LinearGradient(colors: [
          Colors.transparent,
          Colors.white.withOpacity(0.09),
          Colors.transparent,
        ], stops: const [0, 0.5, 1]).createShader(
            Rect.fromLTWH(x - 70, 0, 140, size.height)));
  }

  @override
  bool shouldRepaint(_ShimmerSweep old) => old.progress != progress;
}

// ═══════════════════════════════════════════════════════════════════════════════
//  OVERLAYS AUXILIARES
// ═══════════════════════════════════════════════════════════════════════════════

class _ScanningOverlay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.obsidian.withOpacity(0.55),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 28, height: 28,
            child: CircularProgressIndicator(
                strokeWidth: 1.5, color: AppColors.primaryCyan)),
          const SizedBox(height: 14),
          Text('INICIALIZANDO SENSORES...',
              style: GoogleFonts.orbitron(
                fontSize: 10, letterSpacing: 2.5,
                color: AppColors.textMuted)),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  GENESIS PROTOCOLO BUTTON
// ═══════════════════════════════════════════════════════════════════════════════

class _GenesisProtocoloButton extends StatelessWidget {
  const _GenesisProtocoloButton({required this.onPressed});
  
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primaryCyan.withOpacity(0.2),
              AppColors.primaryCyan.withOpacity(0.1),
            ],
          ),
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          border: Border.all(color: AppColors.primaryCyan.withOpacity(0.5), width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.analytics_outlined, color: AppColors.primaryCyan, size: 18),
            const SizedBox(width: 10),
            Text(
              'GENESIS PROTOCOLO',
              style: GoogleFonts.orbitron(
                color: AppColors.primaryCyan,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 2.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  DIGITAL TWIN REPORT VIEWER
// ═══════════════════════════════════════════════════════════════════════════════

void _showDigitalTwinReport(BuildContext context, MetabolicDashboardUiState bioState) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => _DigitalTwinReportPanel(bioState: bioState),
  );
}

class _DigitalTwinReportPanel extends StatefulWidget {
  const _DigitalTwinReportPanel({required this.bioState});
  
  final MetabolicDashboardUiState bioState;

  @override
  State<_DigitalTwinReportPanel> createState() => _DigitalTwinReportPanelState();
}

class _DigitalTwinReportPanelState extends State<_DigitalTwinReportPanel> {
  final GeminiMedicalService _aiService = GeminiMedicalService();
  String _genesisReport = "";
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _generateGenesisReport();
  }

  Future<void> _generateGenesisReport() async {
    // Extraer datos biométricos del estado actual
    final bioActive = widget.bioState is MetabolicDashboardActive
        ? widget.bioState as MetabolicDashboardActive
        : null;

    // MATRIZ BIOMÉTRICA COMPLETA
    final Map<String, dynamic> biometricMatrix = {
      'cerebro': bioActive != null 
          ? 'HRV ${bioActive.hrvMs.toStringAsFixed(0)} ms - ${_getHrvStatus(bioActive.hrvMs)}'
          : 'Estrés moderado, ciclos REM incompletos (Alerta Amarilla)',
      'corazon': '72 BPM estables (Verde)',
      'pulmones': 'SpO2 98% (Verde)',
      'pancreas': bioActive != null
          ? 'Glucosa ${bioActive.glucoseMgDl.toStringAsFixed(1)} mg/dL - ${_getGlucoseStatus(bioActive.glucoseMgDl)}'
          : 'Glucosa 118 mg/dL post-estrés (Amarilla)',
      'rinones': 'pH 6.5, trazas de cetonas (Verde)',
      'glandulas': 'Pico de Cortisol detectado (Rojo)',
      'musculos': 'Tensión cervical alta (Amarilla)',
      'piel': '36.8°C Termodinámica estable (Verde)'
    };

    final report = await _aiService.generateGenesisProtocol(
      biometricMatrix: biometricMatrix,
      targetDish: "Análisis Completo del Gemelo Digital",
    );
    
    setState(() {
      _genesisReport = report;
      _isLoading = false;
    });
  }

  String _getHrvStatus(double hrv) {
    if (hrv > 60) return 'Óptimo (Verde)';
    if (hrv > 40) return 'Moderado (Amarillo)';
    return 'Estrés Alto (Rojo)';
  }

  String _getHeartStatus(int bpm) {
    if (bpm >= 60 && bpm <= 80) return 'Óptimo (Verde)';
    if (bpm > 80 && bpm <= 100) return 'Elevado (Amarillo)';
    return 'Alerta (Rojo)';
  }

  String _getGlucoseStatus(double glucose) {
    if (glucose >= 70 && glucose <= 100) return 'Óptimo (Verde)';
    if (glucose > 100 && glucose <= 125) return 'Pre-diabético (Amarillo)';
    return 'Alerta (Rojo)';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: AppColors.obsidian.withOpacity(0.95),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: AppColors.primaryCyan.withOpacity(0.3), width: 1),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.primaryCyan.withOpacity(0.2))),
            ),
            child: Row(
              children: [
                const Icon(Icons.analytics, color: AppColors.primaryCyan, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'INFORME GÉNESIS PROTOCOLO',
                    style: GoogleFonts.orbitron(
                      color: AppColors.primaryCyan,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.0,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.textMuted),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          
          // Content
          Expanded(
            child: _isLoading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // INYECCIÓN DEL AVATAR .GLB ROTATORIO
                        SizedBox(
                          height: 180,
                          width: 180,
                          child: ModelViewer(
                            src: 'assets/models/avatar_omni.glb',
                            alt: 'Avatar Omni Genesis',
                            autoRotate: true,
                            rotationPerSecond: '30deg',
                            cameraControls: false,
                            disableZoom: true,
                            interactionPrompt: InteractionPrompt.none,
                            backgroundColor: Colors.transparent,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Sintetizando variables a través de Omni Genesis 37...',
                          style: GoogleFonts.orbitron(
                            color: AppColors.primaryCyan,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Informe generado por Gemini
                        Text(
                          _genesisReport,
                          style: GoogleFonts.rajdhani(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                            height: 1.6,
                          ),
                        ),
                        
                        const SizedBox(height: 32),
                        
                        // Opciones de descarga
                        Text(
                          'DESCARGAR INFORME',
                          style: GoogleFonts.orbitron(
                            color: AppColors.textPrimary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.8,
                          ),
                        ),
                        const SizedBox(height: 12),
                        
                        _DownloadOptionButton(
                          icon: Icons.picture_as_pdf,
                          label: 'PDF',
                          color: Colors.red,
                          onTap: () async {
                            if (_genesisReport.isNotEmpty) {
                              await PdfExportService.generateAndShareClinicalReport(_genesisReport);
                            }
                          },
                        ),
                        const SizedBox(height: 8),
                        _DownloadOptionButton(
                          icon: Icons.code,
                          label: 'JSON',
                          color: Colors.orange,
                          onTap: () => debugPrint('TODO: Generar JSON'),
                        ),
                        const SizedBox(height: 8),
                        _DownloadOptionButton(
                          icon: Icons.table_chart,
                          label: 'CSV',
                          color: Colors.green,
                          onTap: () => debugPrint('TODO: Generar CSV'),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _DownloadOptionButton extends StatelessWidget {
  const _DownloadOptionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
  
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Text(
              'DESCARGAR COMO $label',
              style: GoogleFonts.orbitron(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
              ),
            ),
            const Spacer(),
            Icon(Icons.download, color: color.withOpacity(0.7), size: 18),
          ],
        ),
      ),
    );
  }
}
