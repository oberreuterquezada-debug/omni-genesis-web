// =============================================================================
// OMNI-GÉNESIS — StepIndicatorWidget
// Indicador visual de progreso multi-step.
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';
import '../../../core/theme/cyberpunk_theme.dart';

class StepIndicatorWidget extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final List<String> labels;

  const StepIndicatorWidget({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalSteps, (i) {
        final isActive = i == currentStep;
        final isDone = i < currentStep;
        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    // Círculo
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDone
                            ? CyberpunkTheme.cian
                            : isActive
                                ? CyberpunkTheme.cian.withOpacity(0.15)
                                : CyberpunkTheme.bgCardDim,
                        border: Border.all(
                          color: (isActive || isDone)
                              ? CyberpunkTheme.cian
                              : CyberpunkTheme.cian.withOpacity(0.2),
                          width: isActive ? 2 : 1,
                        ),
                      ),
                      child: Center(
                        child: isDone
                            ? const Icon(Icons.check,
                                color: Colors.black, size: 16)
                            : Text(
                                '${i + 1}',
                                style: TextStyle(
                                  color: isActive
                                      ? CyberpunkTheme.cian
                                      : CyberpunkTheme.textMuted,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Label
                    Text(
                      labels[i],
                      style: TextStyle(
                        color: isActive
                            ? CyberpunkTheme.cian
                            : isDone
                                ? CyberpunkTheme.textSecondary
                                : CyberpunkTheme.textMuted,
                        fontSize: 10,
                        letterSpacing: 1,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              // Línea conectora (excepto el último)
              if (i < totalSteps - 1)
                Expanded(
                  child: Container(
                    height: 1,
                    margin: const EdgeInsets.only(bottom: 22),
                    color: i < currentStep
                        ? CyberpunkTheme.cian.withOpacity(0.5)
                        : CyberpunkTheme.cian.withOpacity(0.1),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}
