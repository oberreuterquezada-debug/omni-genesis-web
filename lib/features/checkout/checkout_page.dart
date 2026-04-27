// =============================================================================
// OMNI-GÉNESIS — CheckoutPage
// Formulario de checkout: email + hardware + resumen + CTA Stripe.
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/models/plan_model.dart';
import '../../core/theme/cyberpunk_theme.dart';
import '../../core/services/stripe_service.dart';
import 'models/checkout_model.dart';
import 'widgets/hardware_selector_widget.dart';
import 'widgets/order_summary_widget.dart';

class CheckoutPage extends StatefulWidget {
  final PlanModel plan;
  const CheckoutPage({super.key, required this.plan});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  String _hardware = hardwareOptions.first;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });

    try {
      final url = await StripeService.instance.createCheckoutSession(
        stripePriceId: widget.plan.stripePriceId,
        email: _emailCtrl.text.trim(),
        hardwareOption: _hardware,
      );
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        setState(() => _error = 'No se pudo abrir la página de pago.');
      }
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

    return Scaffold(
      backgroundColor: CyberpunkTheme.bgDeep,
      appBar: AppBar(
        backgroundColor: CyberpunkTheme.bgDeep,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: CyberpunkTheme.cian, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'CHECKOUT',
          style: TextStyle(
            color: CyberpunkTheme.cian,
            fontSize: 13,
            letterSpacing: 4,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 24 : 80,
          vertical: 40,
        ),
        child: isMobile
            ? _buildMobileLayout()
            : _buildDesktopLayout(),
      ),
    );
  }

  Widget _buildDesktopLayout() => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 3, child: _buildForm()),
          const SizedBox(width: 40),
          Expanded(
            flex: 2,
            child: OrderSummaryWidget(
              plan: widget.plan,
              hardwareOption: _hardware,
            ),
          ),
        ],
      );

  Widget _buildMobileLayout() => Column(
        children: [
          OrderSummaryWidget(
            plan: widget.plan,
            hardwareOption: _hardware,
          ),
          const SizedBox(height: 32),
          _buildForm(),
        ],
      );

  Widget _buildForm() => Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Título
            Text(
              'Completa tu protocolo',
              style: TextStyle(
                color: CyberpunkTheme.textPrimary,
                fontSize: 24,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Plan ${widget.plan.nombre} · ${widget.plan.precio}${widget.plan.periodo}',
              style: TextStyle(
                color: CyberpunkTheme.cian,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 32),

            // Email
            Text(
              'EMAIL',
              style: TextStyle(
                color: CyberpunkTheme.cian.withOpacity(0.6),
                fontSize: 10,
                letterSpacing: 3,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              style: TextStyle(color: CyberpunkTheme.textPrimary, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'tu@email.com',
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
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Ingresa tu email';
                if (!v.contains('@')) return 'Email inválido';
                return null;
              },
            ),
            const SizedBox(height: 28),

            // Hardware selector
            HardwareSelectorWidget(
              selected: _hardware,
              onChanged: (v) => setState(() => _hardware = v),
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
                child: Text(
                  _error!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // CTA
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: CyberpunkTheme.cian,
                  foregroundColor: CyberpunkTheme.bgDeep,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.black,
                        ),
                      )
                    : Text(
                        widget.plan.ctaLabel.toUpperCase(),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          letterSpacing: 2,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Serás redirigido a Stripe para completar el pago de forma segura.',
              style: TextStyle(
                color: CyberpunkTheme.textMuted,
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
}
