// =============================================================================
// OMNI-GÉNESIS — HardwareSelectorWidget
// Selector de opción de hardware IoT para el checkout.
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';
import '../models/checkout_model.dart';
import '../../../core/theme/cyberpunk_theme.dart';

class HardwareSelectorWidget extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const HardwareSelectorWidget({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'HARDWARE IOT',
          style: TextStyle(
            color: CyberpunkTheme.cian.withOpacity(0.6),
            fontSize: 10,
            letterSpacing: 3,
          ),
        ),
        const SizedBox(height: 12),
        ...hardwareOptions.map((option) => _HardwareOption(
              label: option,
              isSelected: selected == option,
              onTap: () => onChanged(option),
            )),
      ],
    );
  }
}

class _HardwareOption extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _HardwareOption({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? CyberpunkTheme.cian.withOpacity(0.08)
              : CyberpunkTheme.bgCardDim,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? CyberpunkTheme.cian.withOpacity(0.6)
                : CyberpunkTheme.cian.withOpacity(0.12),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? CyberpunkTheme.cian
                      : CyberpunkTheme.cian.withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: CyberpunkTheme.cian,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? CyberpunkTheme.textPrimary
                    : CyberpunkTheme.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
