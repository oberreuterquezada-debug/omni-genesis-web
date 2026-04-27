// =============================================================================
// OMNI-GÉNESIS — HeroSection
// Sección hero con visor 3D (ModelViewer) y copy animado.
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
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

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));
    _fadeIn = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slideUp = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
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

  Widget _buildAvatarViewer() => Container(
        height: 420,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: CyberpunkTheme.cian.withOpacity(0.15)),
          color: CyberpunkTheme.bgCardDim,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: ModelViewer(
            // ⚠️ Cambia esta ruta si usas URL pública
            src: 'assets/models/avatar.glb',
            alt: 'Avatar dron OMNI',
            autoRotate: true,
            autoRotateDelay: 0,
            rotationPerSecond: '20deg',
            cameraControls: true,
            disableZoom: false,
            backgroundColor: const Color(0xFF061820),
            shadowIntensity: 0,
            exposure: 1.2,
          ),
        ),
      );
}
