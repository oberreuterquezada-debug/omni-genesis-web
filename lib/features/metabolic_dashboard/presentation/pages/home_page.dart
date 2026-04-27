// =============================================================================
// OMNI-GÉNESIS 37 — Home Page (NODO CERO)
// Dashboard Metabólico B2B. Puente de Transducción activo.
//
// Patente INAPI N° 2026-01041 — Sistema de Transducción Metabólica
// de Bucle Cerrado.
//
// Orquestación:
//   [1] TelemetryStrip .................. Estado del paciente y nodos B2B
//   [2] BiometricSyncButton ............. ⏻ Power Core (BLoC-driven)
//   [3] GeneticPolymorphismPanel ........ Perfil genómico (FTO / MC4R / TCF7L2)
//   [4] Patent footer ................... Matrícula INAPI
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../biometric_sync/presentation/bloc/biometric_sync_bloc.dart';
import '../../../biometric_sync/presentation/bloc/biometric_sync_event.dart';
import '../../../biometric_sync/presentation/bloc/biometric_sync_state.dart';
import '../../../biometric_sync/presentation/widgets/biometric_sync_button.dart';
import '../../../biometric_sync/presentation/widgets/rescue_ticket_sheet.dart';
import '../../../genetic_profile/presentation/widgets/genetic_polymorphism_panel.dart';
import '../widgets/hud_grid_background.dart';
import '../widgets/telemetry_strip.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BiometricSyncBloc(),
      child: const _HomeView(),
    );
  }
}

// =============================================================================
class _HomeView extends StatelessWidget {
  const _HomeView();

  // Traduce el estado del BLoC al estado visual del botón (puramente UI).
  BiometricSyncState _mapBlocToButton(BiometricSyncUiState s) {
    return switch (s) {
      SyncIdle() => BiometricSyncState.idle,
      SyncTransducting() => BiometricSyncState.scanning,
      SyncRescueDispatched() => BiometricSyncState.linked,
      SyncBridgeError() => BiometricSyncState.error,
    };
  }

  void _onPowerTap(BuildContext context, BiometricSyncUiState current) {
    HapticFeedback.mediumImpact();
    if (current is SyncBridgeError) {
      context.read<BiometricSyncBloc>().add(const TransductionReset());
      return;
    }
    if (current is SyncTransducting) return; // ignora dobles tap
    context.read<BiometricSyncBloc>().add(const PowerCorePressed());
  }

  void _onGenomicCommit(BuildContext context, GeneticProfileDraft draft) {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.panelElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          side: BorderSide(
            color: AppColors.stateNominal.withOpacity(0.6),
            width: 1,
          ),
        ),
        content: Row(
          children: [
            const Icon(
              Icons.verified_rounded,
              color: AppColors.stateNominal,
              size: 18,
            ),
            const SizedBox(width: AppDimensions.sm),
            Expanded(
              child: Text(
                'PERFIL GENÓMICO COMPROMETIDO · FTO=${draft.fto.code}',
                style: GoogleFonts.orbitron(
                  color: AppColors.textPrimary,
                  fontSize: 11,
                  letterSpacing: 2.0,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: HudGridBackground(
        child: SafeArea(
          child: BlocConsumer<BiometricSyncBloc, BiometricSyncUiState>(
            listenWhen: (prev, curr) => prev.runtimeType != curr.runtimeType,
            listener: (context, state) {
              if (state is SyncRescueDispatched) {
                RescueTicketSheet.show(context, state.ticket);
              } else if (state is SyncBridgeError) {
                _showBridgeErrorSnack(context, state);
              }
            },
            builder: (context, state) {
              final buttonState = _mapBlocToButton(state);
              final online = state is SyncRescueDispatched;

              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.lg,
                  vertical: AppDimensions.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: AppDimensions.sm),
                    const TelemetryStrip(
                      patientId: 'OG-0001-A7',
                      rationalOnline: true,
                      iotOnline: true,
                    ),
                    const SizedBox(height: AppDimensions.xl),
                    _buildSectionMarker('01 · NÚCLEO DE ENCENDIDO'),
                    const SizedBox(height: AppDimensions.lg),
                    Center(
                      child: BiometricSyncButton(
                        state: buttonState,
                        onPressed: () => _onPowerTap(context, state),
                      ),
                    ),
                    const SizedBox(height: AppDimensions.lg),
                    _buildSensorChips(online: online),
                    const SizedBox(height: AppDimensions.xxl),
                    _buildSectionMarker('02 · CALIBRACIÓN GENÓMICA'),
                    const SizedBox(height: AppDimensions.lg),
                    GeneticPolymorphismPanel(
                      onCommit: (d) => _onGenomicCommit(context, d),
                    ),
                    const SizedBox(height: AppDimensions.xl),
                    _buildPatentFooter(),
                    const SizedBox(height: AppDimensions.lg),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------
  void _showBridgeErrorSnack(BuildContext context, SyncBridgeError state) {
    HapticFeedback.heavyImpact();
    final code = state.statusCode != null ? ' [${state.statusCode}]' : '';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 5),
        backgroundColor: AppColors.panelElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          side: const BorderSide(color: AppColors.stateCritical, width: 1),
        ),
        content: Row(
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: AppColors.stateCritical,
              size: 18,
            ),
            const SizedBox(width: AppDimensions.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'PUENTE DE TRANSDUCCIÓN CAÍDO$code',
                    style: GoogleFonts.orbitron(
                      color: AppColors.stateCritical,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.0,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    state.message,
                    style: GoogleFonts.rajdhani(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------------
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      toolbarHeight: 68,
      title: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: AppColors.gradientCore,
              borderRadius: BorderRadius.circular(6),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryCyan.withOpacity(0.5),
                  blurRadius: 12,
                ),
              ],
            ),
            child: const Icon(
              Icons.hub_rounded,
              color: AppColors.textOnAccent,
              size: 18,
            ),
          ),
          const SizedBox(width: AppDimensions.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    'OMNI-GÉNESIS',
                    style: GoogleFonts.orbitron(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 4.0,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      gradient: AppColors.gradientCore,
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: Text(
                      '37',
                      style: GoogleFonts.orbitron(
                        color: AppColors.textOnAccent,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                AppStrings.nodeLabel,
                style: GoogleFonts.rajdhani(
                  color: AppColors.primaryCyan,
                  fontSize: 10,
                  letterSpacing: 2.2,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.shield_moon_outlined,
            color: AppColors.primaryCyan,
          ),
          onPressed: () {},
        ),
        const SizedBox(width: AppDimensions.sm),
      ],
    );
  }

  // -------------------------------------------------------------------
  Widget _buildSectionMarker(String text) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 1,
          color: AppColors.primaryCyan.withOpacity(0.6),
        ),
        const SizedBox(width: AppDimensions.sm),
        Text(
          text,
          style: GoogleFonts.orbitron(
            color: AppColors.primaryCyan,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 3.0,
          ),
        ),
        const SizedBox(width: AppDimensions.sm),
        Expanded(child: Container(height: 1, color: AppColors.panelOutline)),
      ],
    );
  }

  // -------------------------------------------------------------------
  Widget _buildSensorChips({required bool online}) {
    return Wrap(
      spacing: AppDimensions.sm,
      runSpacing: AppDimensions.sm,
      alignment: WrapAlignment.center,
      children: [
        _sensorChip(
          'FreeStyle Libre 2',
          Icons.monitor_heart_outlined,
          online: online,
        ),
        _sensorChip(
          'Oura Ring Gen 3',
          Icons.fingerprint_rounded,
          online: online,
        ),
        _sensorChip('Polar H10', Icons.favorite_border_rounded, online: false),
      ],
    );
  }

  Widget _sensorChip(String name, IconData icon, {required bool online}) {
    final color = online ? AppColors.stateNominal : AppColors.stateOffline;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.md,
        vertical: AppDimensions.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.voidSurface.withOpacity(0.6),
        border: Border.all(color: color.withOpacity(0.5), width: 0.8),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 6),
          Text(
            name.toUpperCase(),
            style: GoogleFonts.rajdhani(
              color: AppColors.textPrimary,
              fontSize: 11,
              letterSpacing: 1.6,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------
  Widget _buildPatentFooter() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.md),
      decoration: BoxDecoration(
        color: AppColors.obsidian.withOpacity(0.5),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
        border: Border.all(
          color: AppColors.panelOutline,
          width: AppDimensions.strokeHairline,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.gpp_good_outlined,
            color: AppColors.primaryCyan,
            size: 16,
          ),
          const SizedBox(width: AppDimensions.sm),
          Expanded(
            child: Text(
              'PATENTE ${AppStrings.patentId}  ·  ${AppStrings.systemTagline}',
              style: GoogleFonts.rajdhani(
                color: AppColors.textMuted,
                fontSize: 10,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
