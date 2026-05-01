// =============================================================================
// OMNI-GÉNESIS — HeroSection
// Sección hero con visor 3D (ModelViewer) + toggle Male/Female
// Patente INAPI N° 2026-01041
// =============================================================================

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/cyberpunk_theme.dart';

class HeroSection extends StatefulWidget {
  const HeroSection({super.key});

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fadeIn;
  late Animation<Offset> _slideUp;

  // ── Toggle state ──────────────────────────────────────────────────────────
  bool _isMale = true;
  bool _modelLoading = true;
  Timer? _loadingTimer;

  String get _modelSrc =>
      _isMale ? 'assets/models/male_body.glb' : 'assets/models/female_body.glb';

  // Oculta el spinner tras 8s (tiempo estimado de carga para ~42-49 MB)
  void _startLoadingTimer() {
    _loadingTimer?.cancel();
    _loadingTimer = Timer(const Duration(seconds: 8), () {
      if (mounted) setState(() => _modelLoading = false);
    });
  }

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));
    _fadeIn = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slideUp = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _ctrl.forward();
    _startLoadingTimer();
  }

  @override
  void dispose() {
    _loadingTimer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  void _switchModel(bool toMale) {
    if (_isMale == toMale) return;
    setState(() {
      _isMale = toMale;
      _modelLoading = true;
    });
    _startLoadingTimer();
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 768;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 24 : 80,
        vertical: 80,
      ),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: CyberpunkTheme.borderCian),
        ),
      ),
      child: isMobile ? _buildMobileLayout() : _buildDesktopLayout(),
    );
  }

  Widget _buildDesktopLayout() => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(flex: 5, child: _buildCopy()),
          const SizedBox(width: 60),
          Expanded(flex: 4, child: _buildAvatarViewer()),
        ],
      );

  Widget _buildMobileLayout() => Column(
        children: [
          _buildAvatarViewer(),
          const SizedBox(height: 40),
          _buildCopy(),
        ],
      );

  // ── Copy / texto izquierdo ─────────────────────────────────────────────────
  Widget _buildCopy() => FadeTransition(
        opacity: _fadeIn,
        child: SlideTransition(
          position: _slideUp,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Eyebrow
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(
                      color: CyberpunkTheme.cian.withOpacity(0.3)),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'SISTEMA DE IA MÉDICA ADAPTATIVA',
                  style: TextStyle(
                    color: CyberpunkTheme.cian,
                    fontSize: 10,
                    letterSpacing: 3,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Título
              RichText(
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w500,
                    height: 1.15,
                    color: CyberpunkTheme.textPrimary,
                  ),
                  children: [
                    const TextSpan(text: 'Tu metabolismo,\n'),
                    TextSpan(
                      text: 'reprogramado con IA',
                      style: TextStyle(color: CyberpunkTheme.cian),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // Subtítulo
              Text(
                'El primer sistema cerrado que une genómica, IoT\ny delivery de precisión para eliminar la obesidad metabólica.',
                style: TextStyle(
                  color: CyberpunkTheme.textSecondary,
                  fontSize: 16,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 36),
              // CTAs
              Row(
                children: [
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CyberpunkTheme.cian,
                      foregroundColor: CyberpunkTheme.bgDeep,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 28, vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Iniciar protocolo',
                      style: TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 15),
                    ),
                  ),
                  const SizedBox(width: 16),
                  OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      foregroundColor: CyberpunkTheme.cian,
                      side: BorderSide(
                          color: CyberpunkTheme.cian.withOpacity(0.5)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 28, vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text(
                      'Ver demostración',
                      style: TextStyle(fontSize: 15),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );

  // ── Avatar viewer + toggle ─────────────────────────────────────────────────
  Widget _buildAvatarViewer() => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Toggle Male / Female ──────────────────────────────────────────
          _buildGenderToggle(),
          const SizedBox(height: 12),
          // ── ModelViewer container ─────────────────────────────────────────
          Container(
            height: 420,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: CyberpunkTheme.cian.withOpacity(0.15)),
              color: CyberpunkTheme.bgCardDim,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                children: [
                  // ModelViewer — key fuerza rebuild al cambiar modelo
                  ModelViewer(
                    key: ValueKey(_modelSrc),
                    src: _modelSrc,
                    alt: _isMale
                        ? 'Cuerpo masculino OMNI-GÉNESIS'
                        : 'Cuerpo femenino OMNI-GÉNESIS',
                    autoRotate: true,
                    autoRotateDelay: 0,
                    rotationPerSecond: '15deg',
                    cameraControls: true,
                    disableZoom: false,
                    backgroundColor: const Color(0xFF050D14),
                    shadowIntensity: 0.5,
                    shadowSoftness: 1,
                    exposure: 1.4,
                    cameraOrbit: '0deg 80deg 2m',
                    relatedJs: '''
                      const mv = document.querySelector('model-viewer');
                      if (mv) {
                        mv.setAttribute('shadow-intensity', '0.5');
                      }
                    ''',
                  ),
                  // Loading overlay — se oculta tras 8s
                  if (_modelLoading)
                    Positioned.fill(
                      child: Container(
                        color: const Color(0xFF050D14),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 48,
                                height: 48,
                                child: CircularProgressIndicator(
                                  color: CyberpunkTheme.cian,
                                  strokeWidth: 2,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Cargando modelo 3D...',
                                style: GoogleFonts.spaceGrotesk(
                                  color: CyberpunkTheme.textSecondary,
                                  fontSize: 13,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      );

  // ── Gender toggle widget ───────────────────────────────────────────────────
  Widget _buildGenderToggle() => Container(
        decoration: BoxDecoration(
          color: CyberpunkTheme.bgCard,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: CyberpunkTheme.cian.withOpacity(0.2)),
        ),
        padding: const EdgeInsets.all(4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _toggleButton(
              label: '♂  Male',
              selected: _isMale,
              onTap: () => _switchModel(true),
            ),
            const SizedBox(width: 4),
            _toggleButton(
              label: '♀  Female',
              selected: !_isMale,
              onTap: () => _switchModel(false),
            ),
          ],
        ),
      );

  Widget _toggleButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) =>
      GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? CyberpunkTheme.cian.withOpacity(0.15)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(
              color: selected ? CyberpunkTheme.cian : Colors.transparent,
              width: 1,
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.spaceGrotesk(
              color: selected
                  ? CyberpunkTheme.cian
                  : CyberpunkTheme.textSecondary,
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              letterSpacing: 0.5,
            ),
          ),
        ),
      );
}
