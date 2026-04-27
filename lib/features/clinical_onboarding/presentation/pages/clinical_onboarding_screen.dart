// =============================================================================
// OMNI-GÉNESIS 37 — ClinicalOnboardingScreen
//
// Primera pantalla del sistema. Captura:
//   [1] ID de paciente  (texto libre)
//   [2] Email           (validado)
//   [3] Género biológico (Male / Female) — controla el Gemelo Digital 3D
//
// Al confirmar → escribe en UserBloc → navega a HardwareSyncScreen.
//
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app_router.dart';
import '../../../../core/blocs/user/user_bloc.dart';
import '../../../../core/blocs/user/user_event.dart';
import '../../../../core/blocs/user/user_state.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../metabolic_dashboard/presentation/widgets/hud_grid_background.dart';

class ClinicalOnboardingScreen extends StatefulWidget {
  const ClinicalOnboardingScreen({super.key});

  @override
  State<ClinicalOnboardingScreen> createState() =>
      _ClinicalOnboardingScreenState();
}

class _ClinicalOnboardingScreenState extends State<ClinicalOnboardingScreen>
    with TickerProviderStateMixin {
  // ─── Controllers ────────────────────────────────────────────────────────────
  final _formKey      = GlobalKey<FormState>();
  final _idCtrl       = TextEditingController();
  final _emailCtrl    = TextEditingController();

  PatientGender _selectedGender = PatientGender.male;

  late final AnimationController _pulseCtrl;
  late final AnimationController _scanCtrl;
  late final Animation<double>   _pulseAnim;

  // ─── Lifecycle ──────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _scanCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _pulseAnim = CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _scanCtrl.dispose();
    _idCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  // ─── Actions ─────────────────────────────────────────────────────────────────

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    HapticFeedback.mediumImpact();

    context.read<UserBloc>().add(UserIdentitySubmitted(
          patientId: _idCtrl.text,
          email:     _emailCtrl.text,
          gender:    _selectedGender,
        ));

    Navigator.pushReplacementNamed(context, AppRoutes.hardwareSync);
  }

  // ─── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.obsidian,
      body: HudGridBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.lg,
              vertical:   AppDimensions.xl,
            ),
            child: Column(
              children: [
                const SizedBox(height: AppDimensions.xl),
                _OmniLogo(pulseAnim: _pulseAnim, scanCtrl: _scanCtrl),
                const SizedBox(height: AppDimensions.xl),
                _buildGlassCard(),
                const SizedBox(height: AppDimensions.xl),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Glassmorphism card ───────────────────────────────────────────────────

  Widget _buildGlassCard() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(
          color: AppColors.primaryCyan.withOpacity(0.25),
          width: 1,
        ),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end:   Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.04),
            Colors.white.withOpacity(0.01),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color:       AppColors.primaryCyan.withOpacity(0.08),
            blurRadius:  40,
            spreadRadius: 4,
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppDimensions.xl),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionLabel('IDENTIDAD DEL PACIENTE'),
            const SizedBox(height: AppDimensions.md),
            _CyberTextField(
              controller: _idCtrl,
              label:      'ID PACIENTE',
              hint:       'OG-2026-XXXXX',
              icon:       Icons.fingerprint,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Campo requerido' : null,
            ),
            const SizedBox(height: AppDimensions.md),
            _CyberTextField(
              controller: _emailCtrl,
              label:      'EMAIL CLÍNICO',
              hint:       'paciente@omni.cl',
              icon:       Icons.alternate_email,
              keyboard:   TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Campo requerido';
                if (!v.contains('@') || !v.contains('.')) {
                  return 'Email inválido';
                }
                return null;
              },
            ),
            const SizedBox(height: AppDimensions.xl),
            _SectionLabel('IDENTIDAD BIOLÓGICA'),
            const SizedBox(height: AppDimensions.sm),
            Text(
              'Selecciona tu sexo biológico. Esta información calibra el Gemelo '
              'Digital 3D y los rangos fisiológicos de referencia.',
              style: GoogleFonts.rajdhani(
                fontSize: 12,
                color:    Colors.white38,
                height:   1.5,
              ),
            ),
            const SizedBox(height: AppDimensions.md),
            _GenderSelector(
              selected: _selectedGender,
              onChanged: (g) => setState(() => _selectedGender = g),
            ),
            const SizedBox(height: AppDimensions.xl),
            _CtaButton(onPressed: _submit),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// Sub-widgets
// =============================================================================

// ─── Logo animado ─────────────────────────────────────────────────────────────

class _OmniLogo extends StatelessWidget {
  const _OmniLogo({
    required this.pulseAnim,
    required this.scanCtrl,
  });

  final Animation<double> pulseAnim;
  final AnimationController scanCtrl;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimatedBuilder(
          animation: pulseAnim,
          builder: (_, __) => CustomPaint(
            size:    const Size(90, 90),
            painter: _LogoRingPainter(pulseAnim.value),
          ),
        ),
        const SizedBox(height: AppDimensions.md),
        Text(
          'OMNI-GÉNESIS 37',
          style: GoogleFonts.orbitron(
            fontSize:   22,
            fontWeight: FontWeight.w900,
            color:      AppColors.primaryCyan,
            letterSpacing: 4,
          ),
        ),
        const SizedBox(height: AppDimensions.xs),
        Text(
          'SISTEMA DE TRANSDUCCIÓN METABÓLICA DE BUCLE CERRADO',
          textAlign: TextAlign.center,
          style: GoogleFonts.rajdhani(
            fontSize:    11,
            color:       Colors.white38,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }
}

class _LogoRingPainter extends CustomPainter {
  final double t;
  _LogoRingPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    for (var i = 0; i < 3; i++) {
      final radius  = 24.0 + i * 14.0;
      final opacity = (0.6 - i * 0.15) * (0.5 + 0.5 * (i.isEven ? t : 1 - t));
      canvas.drawCircle(
        Offset(cx, cy),
        radius,
        Paint()
          ..color  = AppColors.primaryCyan.withOpacity(opacity)
          ..style  = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }

    // Core dot
    canvas.drawCircle(
      Offset(cx, cy),
      8,
      Paint()
        ..color = AppColors.primaryCyan
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(
      Offset(cx, cy),
      5,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_LogoRingPainter old) => old.t != t;
}

// ─── Section label ────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 3, height: 14,
          decoration: BoxDecoration(
            color:        AppColors.primaryCyan,
            borderRadius: BorderRadius.circular(2),
            boxShadow: [
              BoxShadow(
                color:      AppColors.primaryCyan.withOpacity(0.5),
                blurRadius: 6,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppDimensions.sm),
        Text(
          text,
          style: GoogleFonts.orbitron(
            fontSize:    11,
            fontWeight:  FontWeight.w700,
            color:       AppColors.primaryCyan,
            letterSpacing: 2.5,
          ),
        ),
      ],
    );
  }
}

// ─── Cyber TextField ──────────────────────────────────────────────────────────

class _CyberTextField extends StatelessWidget {
  const _CyberTextField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.keyboard = TextInputType.text,
    this.validator,
  });

  final TextEditingController controller;
  final String                label;
  final String                hint;
  final IconData              icon;
  final TextInputType         keyboard;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller:  controller,
      keyboardType: keyboard,
      validator:   validator,
      style: GoogleFonts.rajdhani(
        color:      Colors.white,
        fontSize:   16,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        labelText:   label,
        hintText:    hint,
        prefixIcon:  Icon(icon, color: AppColors.primaryCyan, size: 20),
        labelStyle:  GoogleFonts.rajdhani(
          color: AppColors.primaryCyan.withOpacity(0.7),
          fontSize: 12,
          letterSpacing: 1.5,
          fontWeight: FontWeight.w600,
        ),
        hintStyle: GoogleFonts.rajdhani(
          color: Colors.white24,
          fontSize: 14,
        ),
        filled:      true,
        fillColor:   Colors.white.withOpacity(0.04),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          borderSide:   BorderSide(color: AppColors.primaryCyan.withOpacity(0.2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          borderSide:   BorderSide(color: AppColors.primaryCyan.withOpacity(0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          borderSide:   BorderSide(color: AppColors.primaryCyan, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          borderSide:   const BorderSide(color: Color(0xFFFF3366)),
        ),
        errorStyle: GoogleFonts.rajdhani(color: const Color(0xFFFF3366)),
      ),
    );
  }
}

// ─── Gender Selector ──────────────────────────────────────────────────────────

class _GenderSelector extends StatelessWidget {
  const _GenderSelector({
    required this.selected,
    required this.onChanged,
  });

  final PatientGender              selected;
  final ValueChanged<PatientGender> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: PatientGender.values.map((g) {
        final isSelected = g == selected;
        return Expanded(
          child: GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              onChanged(g);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve:    Curves.easeOutCubic,
              margin: EdgeInsets.only(
                right: g == PatientGender.male ? AppDimensions.sm : 0,
                left:  g == PatientGender.female ? AppDimensions.sm : 0,
              ),
              padding: const EdgeInsets.symmetric(
                vertical:   AppDimensions.md,
                horizontal: AppDimensions.sm,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primaryCyan
                      : AppColors.primaryCyan.withOpacity(0.18),
                  width: isSelected ? 1.5 : 1,
                ),
                color: isSelected
                    ? AppColors.primaryCyan.withOpacity(0.12)
                    : Colors.white.withOpacity(0.03),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color:       AppColors.primaryCyan.withOpacity(0.25),
                          blurRadius:  20,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
              ),
              child: Column(
                children: [
                  Text(
                    g.glyph,
                    style: TextStyle(
                      fontSize: 28,
                      color: isSelected
                          ? AppColors.primaryCyan
                          : Colors.white38,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.xs),
                  Text(
                    g.label,
                    style: GoogleFonts.orbitron(
                      fontSize:   10,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? AppColors.primaryCyan
                          : Colors.white38,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ─── CTA Button ───────────────────────────────────────────────────────────────

class _CtaButton extends StatelessWidget {
  const _CtaButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width:  double.infinity,
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          gradient: const LinearGradient(
            colors: [Color(0xFF00E5FF), Color(0xFF0088AA)],
          ),
          boxShadow: [
            BoxShadow(
              color:       AppColors.primaryCyan.withOpacity(0.4),
              blurRadius:  24,
              spreadRadius: 2,
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor:     Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.biotech, color: AppColors.obsidian, size: 20),
              const SizedBox(width: AppDimensions.sm),
              Text(
                'INICIAR SESIÓN CLÍNICA',
                style: GoogleFonts.orbitron(
                  fontSize:    13,
                  fontWeight:  FontWeight.w900,
                  color:       AppColors.obsidian,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
