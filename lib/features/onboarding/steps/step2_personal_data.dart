// =============================================================================
// OMNI-GÉNESIS — Step2: Personal Data
// Formulario de nombre y edad del paciente.
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/onboarding_model.dart';
import '../../../core/theme/cyberpunk_theme.dart';

class Step2PersonalData extends StatefulWidget {
  final OnboardingModel data;
  final ValueChanged<OnboardingModel> onChanged;

  const Step2PersonalData({
    super.key,
    required this.data,
    required this.onChanged,
  });

  @override
  State<Step2PersonalData> createState() => _Step2PersonalDataState();
}

class _Step2PersonalDataState extends State<Step2PersonalData> {
  late final TextEditingController _nombreCtrl;
  late final TextEditingController _edadCtrl;

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController(text: widget.data.nombre);
    _edadCtrl = TextEditingController(
        text: widget.data.edad > 0 ? widget.data.edad.toString() : '');
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _edadCtrl.dispose();
    super.dispose();
  }

  void _notify() {
    widget.onChanged(widget.data.copyWith(
      nombre: _nombreCtrl.text.trim(),
      edad: int.tryParse(_edadCtrl.text.trim()) ?? 0,
    ));
  }

  InputDecoration _inputDecoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: CyberpunkTheme.textMuted),
        filled: true,
        fillColor: CyberpunkTheme.bgCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: CyberpunkTheme.cian.withOpacity(0.2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: CyberpunkTheme.cian.withOpacity(0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: CyberpunkTheme.cian, width: 1.5),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'DATOS PERSONALES',
          style: TextStyle(
            color: CyberpunkTheme.cian.withOpacity(0.6),
            fontSize: 10,
            letterSpacing: 3,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Cuéntanos sobre ti',
          style: TextStyle(
            color: CyberpunkTheme.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Esta información personaliza tu protocolo metabólico OMNI-GÉNESIS.',
          style: TextStyle(
            color: CyberpunkTheme.textSecondary,
            fontSize: 14,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 32),

        // Nombre
        Text(
          'NOMBRE COMPLETO',
          style: TextStyle(
            color: CyberpunkTheme.cian.withOpacity(0.6),
            fontSize: 10,
            letterSpacing: 3,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _nombreCtrl,
          onChanged: (_) => _notify(),
          style: TextStyle(color: CyberpunkTheme.textPrimary, fontSize: 14),
          decoration: _inputDecoration('Ej: María González'),
        ),
        const SizedBox(height: 24),

        // Edad
        Text(
          'EDAD',
          style: TextStyle(
            color: CyberpunkTheme.cian.withOpacity(0.6),
            fontSize: 10,
            letterSpacing: 3,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _edadCtrl,
          onChanged: (_) => _notify(),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: TextStyle(color: CyberpunkTheme.textPrimary, fontSize: 14),
          decoration: _inputDecoration('Ej: 35'),
        ),
      ],
    );
  }
}
