// =============================================================================
// OMNI-GÉNESIS — LandingPage
// Página principal de aterrizaje: Navbar + Hero + Fases + Footer.
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';
import 'widgets/navbar_widget.dart';
import 'widgets/hero_section.dart';
import 'widgets/fases_section.dart';
import 'widgets/pricing_section.dart';
import 'widgets/footer_widget.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final _heroKey    = GlobalKey();
  final _fasesKey   = GlobalKey();
  final _pricingKey = GlobalKey();
  final _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sections = [
      (label: 'Tecnología', key: _heroKey),
      (label: 'Fases',      key: _fasesKey),
      (label: 'Precios',    key: _pricingKey),
    ];

    return Scaffold(
      body: Column(
        children: [
          NavbarWidget(sections: sections),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollCtrl,
              child: Column(
                children: [
                  HeroSection(key: _heroKey),
                  FasesSection(key: _fasesKey),
                  PricingSection(key: _pricingKey),
                  const FooterWidget(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
