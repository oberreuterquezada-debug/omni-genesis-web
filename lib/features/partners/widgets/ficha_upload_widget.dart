// =============================================================================
// OMNI-GÉNESIS — FichaUploadWidget
// Picker de ficha técnica del restaurante (PDF/JPG/PNG).
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../models/partner_model.dart';
import '../../../core/theme/cyberpunk_theme.dart';

class FichaUploadWidget extends StatefulWidget {
  final PartnerModel data;
  final ValueChanged<PartnerModel> onChanged;

  const FichaUploadWidget({
    super.key,
    required this.data,
    required this.onChanged,
  });

  @override
  State<FichaUploadWidget> createState() => _FichaUploadWidgetState();
}

class _FichaUploadWidgetState extends State<FichaUploadWidget> {
  bool _loading = false;
  String? _error;

  Future<void> _pickFile() async {
    setState(() { _loading = true; _error = null; });
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        withData: true,
      );
      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        final content = String.fromCharCodes(file.bytes ?? []);
        widget.onChanged(widget.data.copyWith(
          fichaFileName: file.name,
          fichaFileContent: content,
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
    final loaded = widget.data.fichaFileName != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'FICHA TÉCNICA (OPCIONAL)',
          style: TextStyle(
            color: CyberpunkTheme.cian.withOpacity(0.6),
            fontSize: 10,
            letterSpacing: 3,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _loading ? null : _pickFile,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
            decoration: BoxDecoration(
              color: loaded
                  ? CyberpunkTheme.cian.withOpacity(0.05)
                  : CyberpunkTheme.bgCard,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: loaded
                    ? CyberpunkTheme.cian.withOpacity(0.4)
                    : CyberpunkTheme.cian.withOpacity(0.12),
                width: loaded ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                if (_loading)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: CyberpunkTheme.cian),
                  )
                else
                  Icon(
                    loaded ? Icons.attach_file : Icons.upload_file_outlined,
                    color: loaded
                        ? CyberpunkTheme.cian
                        : CyberpunkTheme.cian.withOpacity(0.4),
                    size: 20,
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    loaded
                        ? widget.data.fichaFileName!
                        : 'Subir menú o ficha técnica (PDF, JPG, PNG)',
                    style: TextStyle(
                      color: loaded
                          ? CyberpunkTheme.cian
                          : CyberpunkTheme.textMuted,
                      fontSize: 13,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (loaded)
                  TextButton(
                    onPressed: _pickFile,
                    child: Text(
                      'Cambiar',
                      style: TextStyle(
                        color: CyberpunkTheme.cian.withOpacity(0.6),
                        fontSize: 11,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 6),
          Text(_error!,
              style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
        ],
      ],
    );
  }
}
