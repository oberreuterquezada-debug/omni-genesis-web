// =============================================================================
// OMNI-GÉNESIS — PartnersPage
// Formulario de registro de partners + pantalla de éxito.
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/cyberpunk_theme.dart';
import '../../core/services/partners_service.dart';
import 'models/partner_model.dart';
import 'widgets/ficha_upload_widget.dart';

class PartnersPage extends StatefulWidget {
  const PartnersPage({super.key});

  @override
  State<PartnersPage> createState() => _PartnersPageState();
}

class _PartnersPageState extends State<PartnersPage> {
  final _formKey = GlobalKey<FormState>();
  PartnerModel _data = const PartnerModel();
  bool _loading = false;
  String? _error;
  bool _success = false;
  String _partnerId = '';

  InputDecoration _inputDeco(String hint) => InputDecoration(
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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_data.isComplete) return;
    setState(() { _loading = true; _error = null; });
    try {
      final id = await PartnersService.instance.registerPartner(_data);
      setState(() { _success = true; _partnerId = id; });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 768;

    if (_success) return _buildSuccess(context);

    return Scaffold(
      backgroundColor: CyberpunkTheme.bgDeep,
      appBar: AppBar(
        backgroundColor: CyberpunkTheme.bgDeep,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios,
              color: CyberpunkTheme.cian, size: 18),
          onPressed: () => context.go('/'),
        ),
        title: Text(
          'PROGRAMA PARTNERS',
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
          vertical: 40,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Text(
                  'ÚNETE A LA RED OMNI',
                  style: TextStyle(
                    color: CyberpunkTheme.cian.withOpacity(0.6),
                    fontSize: 10,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Registra tu establecimiento',
                  style: TextStyle(
                    color: CyberpunkTheme.textPrimary,
                    fontSize: 28,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Integra la tecnología OMNI-GÉNESIS en tu restaurante o clínica y ofrece nutrición personalizada por ADN.',
                  style: TextStyle(
                    color: CyberpunkTheme.textSecondary,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 40),

                // Nombre restaurante
                _FieldLabel('NOMBRE DEL ESTABLECIMIENTO'),
                const SizedBox(height: 8),
                TextFormField(
                  style: TextStyle(color: CyberpunkTheme.textPrimary, fontSize: 14),
                  decoration: _inputDeco('Ej: Restaurante La Salud'),
                  onChanged: (v) => setState(() => _data = _data.copyWith(nombreRestaurante: v)),
                  validator: (v) => (v == null || v.isEmpty) ? 'Campo requerido' : null,
                ),
                const SizedBox(height: 20),

                // Nombre contacto
                _FieldLabel('NOMBRE DEL CONTACTO'),
                const SizedBox(height: 8),
                TextFormField(
                  style: TextStyle(color: CyberpunkTheme.textPrimary, fontSize: 14),
                  decoration: _inputDeco('Ej: Carlos Martínez'),
                  onChanged: (v) => setState(() => _data = _data.copyWith(nombreContacto: v)),
                  validator: (v) => (v == null || v.isEmpty) ? 'Campo requerido' : null,
                ),
                const SizedBox(height: 20),

                // Email
                _FieldLabel('EMAIL'),
                const SizedBox(height: 8),
                TextFormField(
                  style: TextStyle(color: CyberpunkTheme.textPrimary, fontSize: 14),
                  decoration: _inputDeco('contacto@restaurante.com'),
                  keyboardType: TextInputType.emailAddress,
                  onChanged: (v) => setState(() => _data = _data.copyWith(email: v)),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Campo requerido';
                    if (!v.contains('@')) return 'Email inválido';
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Teléfono + Ciudad en fila
                isMobile
                    ? Column(
                        children: [
                          _buildTelefono(),
                          const SizedBox(height: 20),
                          _buildCiudad(),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(child: _buildTelefono()),
                          const SizedBox(width: 16),
                          Expanded(child: _buildCiudad()),
                        ],
                      ),
                const SizedBox(height: 20),

                // Tipo de establecimiento
                _FieldLabel('TIPO DE ESTABLECIMIENTO'),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _data.tipoEstablecimiento.isEmpty
                      ? null
                      : _data.tipoEstablecimiento,
                  dropdownColor: CyberpunkTheme.bgCard,
                  style: TextStyle(color: CyberpunkTheme.textPrimary, fontSize: 14),
                  decoration: _inputDeco('Selecciona una opción'),
                  items: tiposEstablecimiento
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setState(
                      () => _data = _data.copyWith(tipoEstablecimiento: v ?? '')),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Selecciona un tipo' : null,
                ),
                const SizedBox(height: 28),

                // Ficha técnica
                FichaUploadWidget(
                  data: _data,
                  onChanged: (d) => setState(() => _data = d),
                ),
                const SizedBox(height: 32),

                // Error
                if (_error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.withOpacity(0.4)),
                    ),
                    child: Text(_error!,
                        style: const TextStyle(
                            color: Colors.redAccent, fontSize: 13)),
                  ),
                  const SizedBox(height: 16),
                ],

                // CTA
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: (_data.isComplete && !_loading) ? _submit : null,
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
                        : const Text(
                            'ENVIAR SOLICITUD',
                            style: TextStyle(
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
      ),
    );
  }

  Widget _buildTelefono() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FieldLabel('TELÉFONO'),
          const SizedBox(height: 8),
          TextFormField(
            style: TextStyle(color: CyberpunkTheme.textPrimary, fontSize: 14),
            decoration: _inputDeco('+56 9 1234 5678'),
            keyboardType: TextInputType.phone,
            onChanged: (v) =>
                setState(() => _data = _data.copyWith(telefono: v)),
          ),
        ],
      );

  Widget _buildCiudad() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FieldLabel('CIUDAD'),
          const SizedBox(height: 8),
          TextFormField(
            style: TextStyle(color: CyberpunkTheme.textPrimary, fontSize: 14),
            decoration: _inputDeco('Ej: Santiago'),
            onChanged: (v) =>
                setState(() => _data = _data.copyWith(ciudad: v)),
            validator: (v) =>
                (v == null || v.isEmpty) ? 'Campo requerido' : null,
          ),
        ],
      );

  Widget _buildSuccess(BuildContext context) => Scaffold(
        backgroundColor: CyberpunkTheme.bgDeep,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: CyberpunkTheme.cian.withOpacity(0.1),
                      border: Border.all(
                          color: CyberpunkTheme.cian.withOpacity(0.4),
                          width: 2),
                    ),
                    child: const Icon(Icons.store_outlined,
                        color: CyberpunkTheme.cian, size: 36),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'SOLICITUD ENVIADA',
                    style: TextStyle(
                      color: CyberpunkTheme.cian,
                      fontSize: 11,
                      letterSpacing: 4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '¡Bienvenido a la red OMNI!',
                    style: TextStyle(
                      color: CyberpunkTheme.textPrimary,
                      fontSize: 26,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Nuestro equipo revisará tu solicitud en 48h. Recibirás acceso al dashboard de partner en tu email.',
                    style: TextStyle(
                      color: CyberpunkTheme.textSecondary,
                      fontSize: 14,
                      height: 1.6,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: CyberpunkTheme.bgCard,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: CyberpunkTheme.cian.withOpacity(0.2)),
                    ),
                    child: Text(
                      'ID: $_partnerId',
                      style: TextStyle(
                        color: CyberpunkTheme.cian,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => context.go('/dashboard'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: CyberpunkTheme.cian,
                        foregroundColor: CyberpunkTheme.bgDeep,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                        elevation: 0,
                      ),
                      child: const Text(
                        'VER DASHBOARD',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => context.go('/'),
                    child: Text(
                      'Volver al inicio',
                      style: TextStyle(
                          color: CyberpunkTheme.textMuted, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: TextStyle(
          color: CyberpunkTheme.cian.withOpacity(0.6),
          fontSize: 10,
          letterSpacing: 3,
        ),
      );
}
