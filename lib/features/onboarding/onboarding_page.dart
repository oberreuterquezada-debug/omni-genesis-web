// =============================================================================
// OMNI-GÉNESIS — OnboardingPage
// Controlador multi-step: ADN → Datos personales → Confirmación → Envío.
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/cyberpunk_theme.dart';
import '../../core/services/genetic_service.dart';
import 'models/onboarding_model.dart';
import 'widgets/step_indicator_widget.dart';
import 'steps/step1_dna_upload.dart';
import 'steps/step2_personal_data.dart';
import 'steps/step3_confirm.dart';

class OnboardingPage extends StatefulWidget {
  final String sessionId;
  const OnboardingPage({super.key, this.sessionId = ''});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  int _step = 0;
  OnboardingModel _data = const OnboardingModel();
  bool _loading = false;
  String? _error;

  static const _labels = ['ADN', 'Datos', 'Confirmar'];

  bool get _canAdvance {
    switch (_step) {
      case 0:
        return _data.isDnaLoaded;
      case 1:
        return _data.isPersonalDataComplete;
      case 2:
        return true;
      default:
        return false;
    }
  }

  Future<void> _next() async {
    if (_step < 2) {
      setState(() => _step++);
      return;
    }
    // Step 3 → enviar
    setState(() { _loading = true; _error = null; });
    try {
      final profileId = await GeneticService.instance.submitOnboarding(_data);
      if (mounted) {
        context.pushReplacement('/onboarding-success', extra: profileId);
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _back() {
    if (_step > 0) setState(() => _step--);
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 768;

    return Scaffold(
      backgroundColor: CyberpunkTheme.bgDeep,
      appBar: AppBar(
        backgroundColor: CyberpunkTheme.bgDeep,
        elevation: 0,
        leading: _step > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios,
                    color: CyberpunkTheme.cian, size: 18),
                onPressed: _back,
              )
            : IconButton(
                icon: const Icon(Icons.close,
                    color: CyberpunkTheme.textMuted, size: 20),
                onPressed: () => context.go('/'),
              ),
        title: Text(
          'PROTOCOLO GENÉTICO',
          style: TextStyle(
            color: CyberpunkTheme.cian,
            fontSize: 12,
            letterSpacing: 4,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 24 : 120,
          vertical: 32,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Step indicator
              StepIndicatorWidget(
                currentStep: _step,
                totalSteps: 3,
                labels: _labels,
              ),
              const SizedBox(height: 48),

              // Contenido del step actual
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: KeyedSubtree(
                  key: ValueKey(_step),
                  child: _buildStep(),
                ),
              ),
              const SizedBox(height: 40),

              // Error
              if (_error != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.withOpacity(0.4)),
                  ),
                  child: Text(
                    _error!,
                    style: const TextStyle(
                        color: Colors.redAccent, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Botón siguiente / enviar
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: (_canAdvance && !_loading) ? _next : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CyberpunkTheme.cian,
                    foregroundColor: CyberpunkTheme.bgDeep,
                    disabledBackgroundColor:
                        CyberpunkTheme.cian.withOpacity(0.2),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.black),
                        )
                      : Text(
                          _step < 2 ? 'CONTINUAR' : 'INICIAR ANÁLISIS',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            letterSpacing: 2,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep() {
    switch (_step) {
      case 0:
        return Step1DnaUpload(
          data: _data,
          onChanged: (d) => setState(() => _data = d),
        );
      case 1:
        return Step2PersonalData(
          data: _data,
          onChanged: (d) => setState(() => _data = d),
        );
      case 2:
        return Step3Confirm(data: _data);
      default:
        return const SizedBox.shrink();
    }
  }
}
