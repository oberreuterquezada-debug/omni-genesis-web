// =============================================================================
// OMNI-GÉNESIS — NavbarWidget
// Barra de navegación superior con scroll-to-section y CTA de suscripción.
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';
import '../../../../core/theme/cyberpunk_theme.dart';

class NavbarWidget extends StatelessWidget {
  final List<({String label, GlobalKey key})> sections;

  const NavbarWidget({super.key, required this.sections});

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
      decoration: BoxDecoration(
        color: CyberpunkTheme.bgDeep.withOpacity(0.92),
        border: const Border(
          bottom: BorderSide(color: CyberpunkTheme.borderCian, width: 1),
        ),
      ),
      child: Row(
        children: [
          // Logo
          Text(
            'OMNI',
            style: TextStyle(
              color: CyberpunkTheme.cian,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              letterSpacing: 4,
            ),
          ),
          const Spacer(),
          // Nav links
          ...sections.map((s) => Padding(
                padding: const EdgeInsets.only(left: 24),
                child: GestureDetector(
                  onTap: () => _scrollTo(s.key),
                  child: Text(
                    s.label,
                    style: TextStyle(
                      color: CyberpunkTheme.cian.withOpacity(0.65),
                      fontSize: 13,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              )),
          const SizedBox(width: 24),
          // CTA
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: CyberpunkTheme.cian,
              foregroundColor: CyberpunkTheme.bgDeep,
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6)),
              elevation: 0,
            ),
            child: const Text(
              'Suscribirse',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
