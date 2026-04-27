// =============================================================================
// OMNI-GÉNESIS — Genetic Polymorphism Panel
// Captura de genotipos relevantes (FTO, MC4R, TCF7L2) para calibrar el
// algoritmo de transducción metabólica (Cerebro Gemini / BigQuery WORM).
// =============================================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';

/// Genotipos permitidos para el FTO rs9939609 (SNP de referencia).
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

class GeneticPolymorphismPanel extends StatefulWidget {
  const GeneticPolymorphismPanel({super.key, this.initialFto, this.onCommit});

  final GenotypeFto? initialFto;
  final ValueChanged<GeneticProfileDraft>? onCommit;

  @override
  State<GeneticPolymorphismPanel> createState() =>
      _GeneticPolymorphismPanelState();
}

class _GeneticPolymorphismPanelState extends State<GeneticPolymorphismPanel> {
  GenotypeFto? _fto;
  String? _mc4r;
  String? _tcf7l2;

  static const _mc4rOptions = ['CC', 'CT', 'TT'];
  static const _tcf7l2Options = ['CC', 'CT', 'TT'];

  @override
  void initState() {
    super.initState();
    _fto = widget.initialFto;
  }

  void _commit() {
    if (_fto == null) return;
    widget.onCommit?.call(
      GeneticProfileDraft(fto: _fto!, mc4r: _mc4r, tcf7l2: _tcf7l2),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.lg),
      decoration: BoxDecoration(
        color: AppColors.voidSurface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(
          color: AppColors.panelOutline,
          width: AppDimensions.strokeThin,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(),
          const SizedBox(height: AppDimensions.lg),
          _ftoSelector(),
          const SizedBox(height: AppDimensions.lg),
          _dropdownSelector(
            label: AppStrings.mc4rLabel,
            value: _mc4r,
            options: _mc4rOptions,
            onChanged: (v) => setState(() => _mc4r = v),
          ),
          const SizedBox(height: AppDimensions.md),
          _dropdownSelector(
            label: AppStrings.tcf7l2Label,
            value: _tcf7l2,
            options: _tcf7l2Options,
            onChanged: (v) => setState(() => _tcf7l2 = v),
          ),
          const SizedBox(height: AppDimensions.lg),
          _commitButton(),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------
  Widget _header() {
    return Row(
      children: [
        Container(
          width: 4,
          height: 28,
          decoration: const BoxDecoration(gradient: AppColors.gradientCore),
        ),
        const SizedBox(width: AppDimensions.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.geneticHeader,
                style: GoogleFonts.orbitron(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.8,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                AppStrings.geneticSubheader,
                style: GoogleFonts.rajdhani(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  letterSpacing: 1.4,
                ),
              ),
            ],
          ),
        ),
        _hudBadge('SNP v1.0'),
      ],
    );
  }

  Widget _hudBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.primaryCyan.withOpacity(0.6)),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Text(
        label,
        style: GoogleFonts.rajdhani(
          color: AppColors.primaryCyan,
          fontSize: 10,
          letterSpacing: 2.0,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // -------------------------------------------------------------------
  Widget _ftoSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.ftoLabel.toUpperCase(),
          style: GoogleFonts.orbitron(
            color: AppColors.textSecondary,
            fontSize: 10,
            letterSpacing: 2.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppDimensions.sm),
        Row(
          children: GenotypeFto.values.map((g) {
            final selected = _fto == g;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: g == GenotypeFto.aa ? 0 : AppDimensions.sm,
                ),
                child: _GenotypeChip(
                  label: g.code,
                  indicator: g.indicator,
                  selected: selected,
                  onTap: () => setState(() => _fto = g),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: AppDimensions.sm),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: _fto == null
              ? Text(
                  AppStrings.ftoHint,
                  key: const ValueKey('hint'),
                  style: GoogleFonts.rajdhani(
                    color: AppColors.textMuted,
                    fontSize: 12,
                    letterSpacing: 1.0,
                  ),
                )
              : Row(
                  key: ValueKey(_fto),
                  children: [
                    Icon(
                      Icons.biotech_rounded,
                      size: 14,
                      color: _fto!.indicator,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _fto!.phenotype,
                      style: GoogleFonts.rajdhani(
                        color: _fto!.indicator,
                        fontSize: 12,
                        letterSpacing: 1.0,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------------
  Widget _dropdownSelector({
    required String label,
    required String? value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: GoogleFonts.orbitron(
            color: AppColors.textSecondary,
            fontSize: 10,
            letterSpacing: 2.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppDimensions.xs),
        DropdownButtonFormField<String>(
          value: value,
          dropdownColor: AppColors.panelElevated,
          iconEnabledColor: AppColors.primaryCyan,
          style: GoogleFonts.rajdhani(
            color: AppColors.textPrimary,
            fontSize: 14,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w600,
          ),
          decoration: const InputDecoration(
            hintText: '— seleccionar genotipo —',
          ),
          items: options
              .map((o) => DropdownMenuItem<String>(value: o, child: Text(o)))
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  // -------------------------------------------------------------------
  Widget _commitButton() {
    final enabled = _fto != null;
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: enabled ? _commit : null,
        icon: const Icon(Icons.lock_outline_rounded, size: 16),
        label: Text(AppStrings.commitGenomic),
        style: ElevatedButton.styleFrom(
          backgroundColor: enabled
              ? AppColors.primaryCyan
              : AppColors.panelElevated,
          foregroundColor: enabled
              ? AppColors.textOnAccent
              : AppColors.textMuted,
          disabledBackgroundColor: AppColors.panelElevated,
          disabledForegroundColor: AppColors.textMuted,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
class _GenotypeChip extends StatelessWidget {
  const _GenotypeChip({
    required this.label,
    required this.indicator,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color indicator;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: AppDimensions.md),
        decoration: BoxDecoration(
          color: selected
              ? indicator.withOpacity(0.08)
              : AppColors.panelElevated,
          border: Border.all(
            color: selected ? indicator : AppColors.panelOutline,
            width: selected ? 1.5 : 1.0,
          ),
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: indicator.withOpacity(0.25),
                    blurRadius: 12,
                    spreadRadius: 0,
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: indicator,
                boxShadow: [
                  BoxShadow(
                    color: indicator.withOpacity(selected ? 0.9 : 0.3),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: GoogleFonts.orbitron(
                color: selected ? indicator : AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: 3.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
/// DTO — sube al backend (Cerebro Gemini).
class GeneticProfileDraft {
  const GeneticProfileDraft({required this.fto, this.mc4r, this.tcf7l2});

  final GenotypeFto fto;
  final String? mc4r;
  final String? tcf7l2;

  Map<String, dynamic> toJson() => {
    'fto_rs9939609': fto.code,
    'mc4r_rs17782313': mc4r,
    'tcf7l2_rs7903146': tcf7l2,
  };
}
