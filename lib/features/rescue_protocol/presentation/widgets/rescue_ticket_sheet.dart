// =============================================================================
// OMNI-GÉNESIS 37 — Rescue Ticket Sheet
// Modal bottom-sheet clínico que presenta la respuesta del Cerebro Gemini:
//   · Ticket Rational
//   · Justificación médica
//   · Acciones IoT (dispensador, horno) si existen
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/models/rescue_ticket_response.dart';

class RescueTicketSheet extends StatelessWidget {
  const RescueTicketSheet({super.key, required this.ticket});
  final RescueTicketResponse ticket;

  static Future<void> show(BuildContext context, RescueTicketResponse ticket) {
    HapticFeedback.heavyImpact();
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      barrierColor: Colors.black.withOpacity(0.72),
      builder: (_) => RescueTicketSheet(ticket: ticket),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.62,
      maxChildSize: 0.92,
      minChildSize: 0.40,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.voidSurface,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppDimensions.radiusLg),
            ),
            border: Border(
              top: BorderSide(color: AppColors.stateNominal, width: 2.0),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.stateNominal,
                blurRadius: 40,
                spreadRadius: -10,
              ),
            ],
          ),
          child: Column(
            children: [
              _handle(),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(
                    AppDimensions.lg,
                    AppDimensions.md,
                    AppDimensions.lg,
                    AppDimensions.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _header(),
                      const SizedBox(height: AppDimensions.lg),
                      _ticketBlock(),
                      const SizedBox(height: AppDimensions.lg),
                      _justificationBlock(),
                      if (ticket.accionesIoT != null &&
                          ticket.accionesIoT!.isNotEmpty) ...[
                        const SizedBox(height: AppDimensions.lg),
                        _iotBlock(),
                      ],
                      const SizedBox(height: AppDimensions.lg),
                      _footerMeta(),
                      const SizedBox(height: AppDimensions.lg),
                      _closeButton(context),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _handle() => Container(
    margin: const EdgeInsets.symmetric(vertical: AppDimensions.sm),
    width: 46,
    height: 4,
    decoration: BoxDecoration(
      color: AppColors.panelOutline,
      borderRadius: BorderRadius.circular(2),
    ),
  );

  Widget _header() => Row(
    children: [
      Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.stateNominal.withOpacity(0.15),
          border: Border.all(color: AppColors.stateNominal, width: 1.5),
        ),
        child: const Icon(
          Icons.verified_rounded,
          color: AppColors.stateNominal,
          size: 22,
        ),
      ),
      const SizedBox(width: AppDimensions.md),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'PROTOCOLO DE RESCATE DISPARADO',
              style: GoogleFonts.orbitron(
                color: AppColors.stateNominal,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 2.5,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Cerebro Gemini · Bóveda WORM sellada',
              style: GoogleFonts.rajdhani(
                color: AppColors.textSecondary,
                fontSize: 11,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _ticketBlock() => Container(
    padding: const EdgeInsets.all(AppDimensions.md),
    decoration: BoxDecoration(
      color: AppColors.obsidian,
      borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
      border: Border.all(
        color: AppColors.primaryCyan.withOpacity(0.55),
        width: 0.8,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.receipt_long_rounded,
              color: AppColors.primaryCyan,
              size: 14,
            ),
            const SizedBox(width: 6),
            Text(
              'TICKET RATIONAL · B2B',
              style: GoogleFonts.orbitron(
                color: AppColors.primaryCyan,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 2.5,
              ),
            ),
            if (ticket.severidad != null) ...[
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.stateAlert.withOpacity(0.15),
                  border: Border.all(
                    color: AppColors.stateAlert.withOpacity(0.7),
                    width: 0.8,
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Text(
                  ticket.severidad!.toUpperCase(),
                  style: GoogleFonts.rajdhani(
                    color: AppColors.stateAlert,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppDimensions.sm),
        SelectableText(
          ticket.ticketRational,
          style: GoogleFonts.orbitron(
            color: AppColors.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: 3.0,
          ),
        ),
      ],
    ),
  );

  Widget _justificationBlock() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          const Icon(
            Icons.medical_information_outlined,
            color: AppColors.bioViolet,
            size: 14,
          ),
          const SizedBox(width: 6),
          Text(
            'JUSTIFICACIÓN MÉDICA · GEMINI',
            style: GoogleFonts.orbitron(
              color: AppColors.bioViolet,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 2.5,
            ),
          ),
        ],
      ),
      const SizedBox(height: AppDimensions.sm),
      Container(
        padding: const EdgeInsets.all(AppDimensions.md),
        decoration: BoxDecoration(
          color: AppColors.panelElevated,
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          border: Border.all(
            color: AppColors.bioViolet.withOpacity(0.35),
            width: 0.8,
          ),
        ),
        child: SelectableText(
          ticket.justificacionMedica,
          style: GoogleFonts.rajdhani(
            color: AppColors.textPrimary,
            fontSize: 14,
            height: 1.5,
            letterSpacing: 0.3,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ],
  );

  Widget _iotBlock() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'ACCIONES IoT · NODOS B2B',
        style: GoogleFonts.orbitron(
          color: AppColors.stateNominal,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 2.5,
        ),
      ),
      const SizedBox(height: AppDimensions.sm),
      ...ticket.accionesIoT!.map(
        (a) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 5, right: 8),
                child: Icon(
                  Icons.bolt_rounded,
                  color: AppColors.stateNominal,
                  size: 12,
                ),
              ),
              Expanded(
                child: Text(
                  a,
                  style: GoogleFonts.rajdhani(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _footerMeta() {
    final parts = <String>[];
    if (ticket.pacienteId != null) parts.add('PACIENTE ${ticket.pacienteId}');
    if (ticket.wormRef != null) parts.add('WORM ${ticket.wormRef}');
    parts.add('INAPI 2026-01041');

    return Container(
      padding: const EdgeInsets.all(AppDimensions.sm),
      decoration: BoxDecoration(
        color: AppColors.obsidian.withOpacity(0.4),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
        border: Border.all(color: AppColors.panelOutline, width: 0.5),
      ),
      child: Text(
        parts.join('  ·  '),
        textAlign: TextAlign.center,
        style: GoogleFonts.rajdhani(
          color: AppColors.textMuted,
          fontSize: 10,
          letterSpacing: 1.5,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _closeButton(BuildContext context) => SizedBox(
    width: double.infinity,
    child: OutlinedButton.icon(
      onPressed: () => Navigator.of(context).pop(),
      icon: const Icon(Icons.check_rounded, size: 16),
      label: const Text('ACUSAR RECIBO'),
    ),
  );
}
