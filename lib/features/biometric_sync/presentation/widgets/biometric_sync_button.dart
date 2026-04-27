// =============================================================================
// OMNI-GÉNESIS 37 — Biometric Sync CTA / Power Core
// Núcleo de encendido del bucle cerrado. Firma visual "G" (Génesis) insinuada
// en el arco luminoso principal del radar. NO es un logo corporativo:
// es la huella HUD del sistema — un radar con forma de G.
// =============================================================================
// Capas del Stack (de abajo hacia arriba):
//   (1) _RadialPulsePainter      — pulsos radiales dinámicos
//   (2) _OrbitalDashedPainter    — anillo secundario giratorio (atmósfera)
//   (3) _GSignaturePainter       — ★ ARCO LUMINOSO PRINCIPAL EN FORMA DE G
//   (4) _RadarSweepPainter       — barrido radar (solo en scanning)
//   (5) Core                     — botón físico con ícono ⏻ Power
// =============================================================================

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';

enum BiometricSyncState { idle, scanning, linked, error }

class BiometricSyncButton extends StatefulWidget {
  const BiometricSyncButton({
    super.key,
    required this.state,
    required this.onPressed,
    this.size = AppDimensions.ctaBiometricSize,
  });

  final BiometricSyncState state;
  final VoidCallback onPressed;
  final double size;

  @override
  State<BiometricSyncButton> createState() => _BiometricSyncButtonState();
}

class _BiometricSyncButtonState extends State<BiometricSyncButton>
    with TickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final AnimationController _rotateCtrl;
  late final AnimationController _scanCtrl;
  late final AnimationController _gGlowCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
    _rotateCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 28),
    )..repeat();
    _scanCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
    _gGlowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _rotateCtrl.dispose();
    _scanCtrl.dispose();
    _gGlowCtrl.dispose();
    super.dispose();
  }

  Color _stateColor() {
    switch (widget.state) {
      case BiometricSyncState.idle:
        return AppColors.primaryCyan;
      case BiometricSyncState.scanning:
        return AppColors.bioViolet;
      case BiometricSyncState.linked:
        return AppColors.stateNominal;
      case BiometricSyncState.error:
        return AppColors.stateCritical;
    }
  }

  String _stateLabel() {
    switch (widget.state) {
      case BiometricSyncState.idle:
        return AppStrings.ctaPowerLabel;
      case BiometricSyncState.scanning:
        return AppStrings.sensorStatusScan;
      case BiometricSyncState.linked:
        return AppStrings.ctaPowerLabelOn;
      case BiometricSyncState.error:
        return 'ERROR · REINICIAR';
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _stateColor();
    return Semantics(
      button: true,
      label: 'Encender sistema OMNI-GÉNESIS 37 y vincular biometría',
      child: GestureDetector(
        onTap: widget.onPressed,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // (1) Pulso radial exterior
              AnimatedBuilder(
                animation: _pulseCtrl,
                builder: (_, __) => CustomPaint(
                  size: Size.square(widget.size),
                  painter: _RadialPulsePainter(
                    progress: _pulseCtrl.value,
                    color: color,
                  ),
                ),
              ),
              // (2) Anillo dashed secundario rotando — atmósfera radar
              AnimatedBuilder(
                animation: _rotateCtrl,
                builder: (_, __) => Transform.rotate(
                  angle: _rotateCtrl.value * 2 * math.pi,
                  child: CustomPaint(
                    size: Size.square(widget.size * 0.98),
                    painter: _OrbitalDashedPainter(color: color),
                  ),
                ),
              ),
              // (3) Firma G — ARCO LUMINOSO PRINCIPAL (static, legible)
              AnimatedBuilder(
                animation: _gGlowCtrl,
                builder: (_, __) => CustomPaint(
                  size: Size.square(widget.size * 0.92),
                  painter: _GSignaturePainter(
                    color: color,
                    glow: _gGlowCtrl.value,
                  ),
                ),
              ),
              // (4) Barrido radar (solo escaneando)
              if (widget.state == BiometricSyncState.scanning)
                AnimatedBuilder(
                  animation: _scanCtrl,
                  builder: (_, __) => Transform.rotate(
                    angle: _scanCtrl.value * 2 * math.pi,
                    child: CustomPaint(
                      size: Size.square(widget.size * 0.82),
                      painter: _RadarSweepPainter(color: color),
                    ),
                  ),
                ),
              // (5) Core — botón físico con ícono ⏻
              _buildCore(color),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCore(Color color) {
    final isOn = widget.state == BiometricSyncState.linked;
    return Container(
      width: AppDimensions.ctaBiometricInnerSize,
      height: AppDimensions.ctaBiometricInnerSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            AppColors.panelElevated,
            AppColors.voidSurface,
            AppColors.deepSpace,
          ],
          stops: const [0.0, 0.7, 1.0],
        ),
        border: Border.all(color: color, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(isOn ? 0.55 : 0.35),
            blurRadius: 28,
            spreadRadius: 2,
          ),
          BoxShadow(
            color: color.withOpacity(0.12),
            blurRadius: 60,
            spreadRadius: 10,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Ícono Power ⏻ — universal ON/OFF
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color.withOpacity(0.6), width: 1.2),
            ),
            child: Icon(
              Icons.power_settings_new_rounded,
              color: color,
              size: 38,
            ),
          ),
          const SizedBox(height: AppDimensions.sm),
          Text(
            AppStrings.appName,
            textAlign: TextAlign.center,
            style: GoogleFonts.orbitron(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 3.0,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            AppStrings.ctaSyncSecondary,
            textAlign: TextAlign.center,
            style: GoogleFonts.rajdhani(
              color: AppColors.textSecondary,
              fontSize: 10,
              letterSpacing: 2.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppDimensions.md),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              border: Border.all(color: color.withOpacity(0.6), width: 0.8),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Text(
              _stateLabel(),
              style: GoogleFonts.rajdhani(
                color: color,
                fontSize: 9,
                letterSpacing: 2.0,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// PAINTERS
// =============================================================================

// -----------------------------------------------------------------------------
// _RadialPulsePainter — pulsos concéntricos que se expanden desde el núcleo.
// -----------------------------------------------------------------------------
class _RadialPulsePainter extends CustomPainter {
  _RadialPulsePainter({required this.progress, required this.color});
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final maxR = size.width / 2;
    for (int i = 0; i < 3; i++) {
      final t = (progress + i / 3) % 1.0;
      final r = maxR * (0.55 + 0.45 * t);
      final alpha = (1 - t).clamp(0.0, 1.0);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = color.withOpacity(alpha * 0.55);
      canvas.drawCircle(center, r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RadialPulsePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

// -----------------------------------------------------------------------------
// _OrbitalDashedPainter — anillo dashed atmosférico. Gira lentamente.
// -----------------------------------------------------------------------------
class _OrbitalDashedPainter extends CustomPainter {
  _OrbitalDashedPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width / 2;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = color.withOpacity(0.22);

    const dashCount = 72;
    final gap = (2 * math.pi) / dashCount;
    final dash = gap * 0.45;
    for (int i = 0; i < dashCount; i++) {
      final start = i * gap;
      final path = Path()
        ..addArc(Rect.fromCircle(center: center, radius: r), start, dash);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _OrbitalDashedPainter oldDelegate) =>
      oldDelegate.color != color;
}

// -----------------------------------------------------------------------------
// _GSignaturePainter — FIRMA GÉNESIS
//
// Traza la letra "G" de manera muy sutil y futurista:
//
//   · Arco luminoso (≈320°) con apertura angular en el costado derecho.
//   · Un "bar" horizontal interno que emerge desde el extremo inferior del
//     arco hacia el centro — la característica inconfundible de una G serifada.
//   · Tres puntos diana (endpoints) marcan los vértices con estética HUD.
//   · Pulso de brillo suave (controlado desde fuera vía [glow] ∈ [0, 1]).
//
// NO es un logo cerrado tipo Google: es un radar cuyo trazo principal
// adopta la silueta de la G de Génesis.
// -----------------------------------------------------------------------------
class _GSignaturePainter extends CustomPainter {
  _GSignaturePainter({required this.color, required this.glow});
  final Color color;
  final double glow; // 0..1 — modula intensidad del brillo

  // Ángulos en radianes. Sistema: 0 rad = eje +X (3 en punto), +CW.
  static const double _gapHalf = 22 * math.pi / 180; // 22° → gap total 44°

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width / 2;
    final rect = Rect.fromCircle(center: center, radius: r);

    final pulse = 0.75 + 0.25 * glow; // 0.75 .. 1.00
    final baseCyan = color;

    // -------- capa (a): halo exterior difuso (simula bloom láser) ----------
    final haloPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7.0
      ..strokeCap = StrokeCap.round
      ..color = baseCyan.withOpacity(0.22 * pulse)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);

    // -------- capa (b): trazo medio — firmeza del arco ---------------------
    final midPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..color = baseCyan.withOpacity(0.55 * pulse)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    // -------- capa (c): trazo nítido — línea quirúrgica --------------------
    final sharpPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..color = baseCyan.withOpacity(0.95);

    // ---- Arco principal de la G (apertura a la derecha) -------------------
    // Empieza en +gapHalf (un poco debajo del eje X), barre CW casi 360°,
    // y termina en -gapHalf (un poco encima del eje X).
    const startAngle = _gapHalf;
    const sweepAngle = 2 * math.pi - 2 * _gapHalf;
    for (final p in [haloPaint, midPaint, sharpPaint]) {
      canvas.drawArc(rect, startAngle, sweepAngle, false, p);
    }

    // ---- "Bar" horizontal interno (la característica de la G) --------------
    // Emerge desde cerca del endpoint INFERIOR del arco y apunta al centro.
    // Se detiene a ~38% del radio → línea clara pero no invasiva.
    final barEndOuter = Offset(
      center.dx + r * math.cos(_gapHalf) - 2,
      center.dy + r * math.sin(_gapHalf),
    );
    // Alineamos verticalmente el inicio del bar con un offset fino para que
    // parezca surgir desde la parte interior del arco, no desde su borde.
    final barY = center.dy + r * math.sin(_gapHalf) * 0.18;
    final barInner = Offset(center.dx + r * 0.38, barY);
    final barOuter = Offset(barEndOuter.dx * 0.94 + center.dx * 0.06, barY);

    for (final p in [haloPaint, midPaint, sharpPaint]) {
      canvas.drawLine(barInner, barOuter, p);
    }

    // ---- Endpoint caps — puntos diana HUD ---------------------------------
    final capPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = baseCyan;
    final capGlow = Paint()
      ..style = PaintingStyle.fill
      ..color = baseCyan.withOpacity(0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final topEnd = Offset(
      center.dx + r * math.cos(-_gapHalf),
      center.dy + r * math.sin(-_gapHalf),
    );
    final botEnd = Offset(
      center.dx + r * math.cos(_gapHalf),
      center.dy + r * math.sin(_gapHalf),
    );

    for (final o in [topEnd, botEnd, barInner]) {
      canvas.drawCircle(o, 5.5, capGlow);
      canvas.drawCircle(o, 2.4, capPaint);
    }

    // ---- Tick radial sutil entre los endpoints (hint de "apertura G") -----
    // Marca el eje de la G: pequeña línea horizontal externa entre los dos
    // extremos del arco, como la costilla de un blaster médico.
    final tickPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = baseCyan.withOpacity(0.35);
    canvas.drawLine(
      Offset(topEnd.dx + 4, topEnd.dy),
      Offset(botEnd.dx + 4, botEnd.dy),
      tickPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GSignaturePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.glow != glow;
}

// -----------------------------------------------------------------------------
// _RadarSweepPainter — barrido angular tipo radar, solo en modo scanning.
// -----------------------------------------------------------------------------
class _RadarSweepPainter extends CustomPainter {
  _RadarSweepPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width / 2;
    final rect = Rect.fromCircle(center: center, radius: r);

    final paint = Paint()
      ..shader = SweepGradient(
        colors: [
          color.withOpacity(0.0),
          color.withOpacity(0.0),
          color.withOpacity(0.55),
        ],
        stops: const [0.0, 0.85, 1.0],
      ).createShader(rect);

    canvas.drawArc(rect, 0, 2 * math.pi, true, paint);
  }

  @override
  bool shouldRepaint(covariant _RadarSweepPainter oldDelegate) =>
      oldDelegate.color != color;
}
