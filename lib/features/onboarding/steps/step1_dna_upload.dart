// =============================================================================
// OMNI-GÉNESIS — Step1: DNA Upload
// Picker de archivo .txt/.csv 23andMe para análisis genético.
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../models/onboarding_model.dart';
import '../../../core/theme/cyberpunk_theme.dart';

class Step1DnaUpload extends StatefulWidget {
  final OnboardingModel data;
  final ValueChanged<OnboardingModel> onChanged;

  const Step1DnaUpload({
    super.key,
    required this.data,
    required this.onChanged,
  });

  @override
  State<Step1DnaUpload> createState() => _Step1DnaUploadState();
}

class _Step1DnaUploadState extends State<Step1DnaUpload> {
  bool _loading = false;
  String? _error;

  /// Valida que el archivo tenga formato 23andMe/AncestryDNA:
  /// debe contener líneas con rsID (rs + dígitos) o encabezado reconocido.
  String? _validate23andMe(String content) {
    final lines = content.split('\n').where((l) => l.trim().isNotEmpty).toList();
    if (lines.isEmpty) return 'El archivo está vacío.';
    // Busca al menos 5 líneas con patrón rsXXXXXX
    final rsPattern = RegExp(r'^rs\d+', multiLine: true);
    final matches = rsPattern.allMatches(content).length;
    if (matches < 5) {
      return 'Formato no reconocido. Asegúrate de exportar el archivo desde 23andMe o AncestryDNA.';
    }
    return null; // válido
  }

  Future<void> _pickFile() async {
    setState(() { _loading = true; _error = null; });
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['txt', 'csv'],
        withData: true,
      );
      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        final content = String.fromCharCodes(file.bytes ?? []);
        final validationError = _validate23andMe(content);
        if (validationError != null) {
          setState(() => _error = validationError);
          return;
        }
        widget.onChanged(widget.data.copyWith(
          dnaFileName: file.name,
          dnaFileContent: content,
        ));
      }
    } catch (e) {
      setState(() => _error = 'Error al leer el archivo: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loaded = widget.data.isDnaLoaded;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CARGA TU PERFIL GENÉTICO',
          style: TextStyle(
            color: CyberpunkTheme.cian.withOpacity(0.6),
            fontSize: 10,
            letterSpacing: 3,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Sube tu archivo de datos genéticos',
          style: TextStyle(
            color: CyberpunkTheme.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Compatible con 23andMe, AncestryDNA y otros servicios. Formatos: .txt, .csv',
          style: TextStyle(
            color: CyberpunkTheme.textSecondary,
            fontSize: 14,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 32),

        // Drop zone / upload area
        GestureDetector(
          onTap: _loading ? null : _pickFile,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
            decoration: BoxDecoration(
              color: loaded
                  ? CyberpunkTheme.cian.withOpacity(0.05)
                  : CyberpunkTheme.bgCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: loaded
                    ? CyberpunkTheme.cian.withOpacity(0.5)
                    : CyberpunkTheme.cian.withOpacity(0.15),
                width: loaded ? 1.5 : 1,
              ),
            ),
            child: Column(
              children: [
                if (_loading)
                  const CircularProgressIndicator(color: CyberpunkTheme.cian)
                else if (loaded) ...[
                  const Icon(Icons.check_circle_outline,
                      color: CyberpunkTheme.cian, size: 40),
                  const SizedBox(height: 12),
                  Text(
                    widget.data.dnaFileName ?? '',
                    style: const TextStyle(
                      color: CyberpunkTheme.cian,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${(widget.data.dnaFileContent!.length / 1024).toStringAsFixed(1)} KB cargados',
                    style: TextStyle(
                      color: CyberpunkTheme.textMuted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: _pickFile,
                    child: Text(
                      'Cambiar archivo',
                      style: TextStyle(
                        color: CyberpunkTheme.cian.withOpacity(0.7),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ] else ...[
                  Icon(Icons.upload_file_outlined,
                      color: CyberpunkTheme.cian.withOpacity(0.4), size: 40),
                  const SizedBox(height: 12),
                  Text(
                    'Haz clic para seleccionar tu archivo',
                    style: TextStyle(
                      color: CyberpunkTheme.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '.txt · .csv',
                    style: TextStyle(
                      color: CyberpunkTheme.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),

        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(_error!,
              style: const TextStyle(color: Colors.redAccent, fontSize: 13)),
        ],
      ],
    );
  }
}
