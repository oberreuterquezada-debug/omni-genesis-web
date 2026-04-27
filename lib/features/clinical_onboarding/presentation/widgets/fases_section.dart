// =============================================================================
// OMNI-GÉNESIS — FasesSection
// Grid animado de las 6 fases del Bucle Cerrado Metabólico.
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../models/fase_model.dart';
import '../../../../core/theme/cyberpunk_theme.dart';

class FasesSection extends StatefulWidget {
  const FasesSection({super.key});

  @override
  State<FasesSection> createState() => _FasesSectionState();
}

class _FasesSectionState extends State<FasesSection> {
  final List<bool> _visible = List.filled(6, false);

  void _reveal(int i) {
    if (_visible[i]) return;
    Future.delayed(Duration(milliseconds: i * 100), () {
      if (mounted) setState(() => _visible[i] = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final crossCount = w < 600 ? 1 : w < 900 ? 2 : 3;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: w < 768 ? 24 : 80,
        vertical: 80,
      ),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: CyberpunkTheme.borderCian)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text(
            'TECNOLOGÍA CENTRAL',
            style: TextStyle(
              color: CyberpunkTheme.cian.withOpacity(0.6),
              fontSize: 11,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'El Bucle Cerrado Metabólico',
            style: TextStyle(
              color: CyberpunkTheme.textPrimary,
              fontSize: 32,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '6 fases que crean un foso defensivo imposible de replicar.',
            style: TextStyle(
              color: CyberpunkTheme.textSecondary,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 48),
          // Grid de fases
          VisibilityDetector(
            key: const Key('fases-grid'),
            onVisibilityChanged: (info) {
              if (info.visibleFraction > 0.1) {
                for (int i = 0; i < 6; i++) _reveal(i);
              }
            },
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossCount,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.4,
              ),
              itemCount: fases.length,
              itemBuilder: (_, i) => AnimatedOpacity(
                duration: const Duration(milliseconds: 500),
                opacity: _visible[i] ? 1.0 : 0.0,
                child: AnimatedSlide(
                  duration: const Duration(milliseconds: 500),
                  offset:
                      _visible[i] ? Offset.zero : const Offset(0, 0.1),
                  child: _FaseCard(fase: fases[i]),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FaseCard extends StatefulWidget {
  final FaseModel fase;
  const _FaseCard({required this.fase});

  @override
  State<_FaseCard> createState() => _FaseCardState();
}

class _FaseCardState extends State<_FaseCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _hovered
              ? CyberpunkTheme.bgCard
              : CyberpunkTheme.bgCard.withOpacity(0.6),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _hovered
                ? CyberpunkTheme.cian.withOpacity(0.5)
                : CyberpunkTheme.cian.withOpacity(0.12),
            width: _hovered ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '0${widget.fase.numero}',
              style: TextStyle(
                color: CyberpunkTheme.cian.withOpacity(0.35),
                fontSize: 22,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.fase.nombre,
              style: const TextStyle(
                color: CyberpunkTheme.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.fase.descripcion,
              style: TextStyle(
                color: CyberpunkTheme.textSecondary,
                fontSize: 12,
                height: 1.5,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
