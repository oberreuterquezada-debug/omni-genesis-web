// =============================================================================
// OMNI-GÉNESIS 37 — HardwareSyncScreen
// "CAPA 1: NÚCLEO DE ENCENDIDO - NODO CERO"
//
// Gateway de Telemetría de Cuerpo Completo
// Matriz de 6 vías de entrada de datos hardware-agnóstico:
//   [1] Metabólico ........... CGM (Glucosa)
//   [2] Cardiovascular ....... PPG (HRV, BPM, SpO2)
//   [3] Termodinámica ........ Sensor NTC (Temperatura)
//   [4] Cinemática ........... Acelerómetro/Giroscopio (Sueño)
//   [5] Fluidos & Hormonas ... IoT Saliva / Orina Inteligente
//   [6] Genómica ............. Carga de ADN (Archivo estático)
//
// Patente INAPI N° 2026-01041
// =============================================================================

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/glass_back_button.dart';
import '../../../metabolic_dashboard/presentation/widgets/hud_grid_background.dart';

// =============================================================================
//  ENTRY POINT
// =============================================================================

class HardwareSyncScreen extends StatefulWidget {
  const HardwareSyncScreen({super.key});

  @override
  State<HardwareSyncScreen> createState() => _HardwareSyncScreenState();
}

class _HardwareSyncScreenState extends State<HardwareSyncScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  bool _isScanning = false;
  Timer? _scanTimer;

  // Estado de conexión de cada vía de telemetría
  final Map<String, HardwareStatus> _hardwareStatus = {
    'metabolic': HardwareStatus.offline,
    'cardiovascular': HardwareStatus.offline,
    'thermodynamic': HardwareStatus.offline,
    'kinematic': HardwareStatus.offline,
    'fluids': HardwareStatus.offline,
    'genomic': HardwareStatus.offline,
  };

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _scanTimer?.cancel();
    super.dispose();
  }

  void _startScan() {
    if (_isScanning) return;

    HapticFeedback.heavyImpact();
    setState(() => _isScanning = true);

    // Simular escaneo progresivo de hardware
    int index = 0;
    final keys = _hardwareStatus.keys.toList();

    _scanTimer = Timer.periodic(const Duration(milliseconds: 400), (timer) {
      if (index < keys.length) {
        setState(() {
          _hardwareStatus[keys[index]] = HardwareStatus.connecting;
        });

        // Después de 300ms, marcar como online
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) {
            setState(() {
              _hardwareStatus[keys[index]] = HardwareStatus.online;
            });
          }
        });

        index++;
      } else {
        timer.cancel();
        // Después de completar el escaneo, navegar a Layer 2
        Future.delayed(const Duration(milliseconds: 800), () {
          if (mounted) {
            Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard);
          }
        });
      }
    });
  }

  void _manualOverride() {
    HapticFeedback.mediumImpact();
    // Marcar todos como online inmediatamente
    setState(() {
      for (var key in _hardwareStatus.keys) {
        _hardwareStatus[key] = HardwareStatus.online;
      }
    });

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          HudGridBackground(
            child: SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: AppDimensions.xl),

                  // Título principal
                  _buildTitle(),

                  const SizedBox(height: AppDimensions.xxl),

                  // Radar central (botón de encendido)
                  Expanded(
                    child: Center(
                      child: _buildCentralRadar(),
                    ),
                  ),

                  const SizedBox(height: AppDimensions.lg),

                  // Matriz de telemetría (6 vías)
                  _buildTelemetryMatrix(),

                  const SizedBox(height: AppDimensions.xl),

                  // Botón de override manual
                  _buildManualOverrideButton(),

                  const SizedBox(height: AppDimensions.lg),
                ],
              ),
            ),
          ),

          // Botón de retroceso glassmorphism
          const GlassBackButton(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      toolbarHeight: 64,
      title: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              gradient: AppColors.gradientCore,
              borderRadius: BorderRadius.circular(6),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryCyan.withOpacity(0.5),
                  blurRadius: 10,
                ),
              ],
            ),
            child: const Icon(
              Icons.power_settings_new_rounded,
              color: AppColors.textOnAccent,
              size: 16,
            ),
          ),
          const SizedBox(width: AppDimensions.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'NÚCLEO DE ENCENDIDO',
                style: GoogleFonts.orbitron(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 3.5,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                'CAPA 1 — GATEWAY TELEMETRÍA',
                style: GoogleFonts.rajdhani(
                  color: AppColors.primaryCyan,
                  fontSize: 9,
                  letterSpacing: 2.2,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: AppDimensions.md),
          child: Center(
            child: Text(
              'INAPI',
              style: GoogleFonts.orbitron(
                color: AppColors.textMuted,
                fontSize: 9,
                letterSpacing: 2,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTitle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.md),
      child: Column(
        children: [
          Text(
            '01 NÚCLEO DE ENCENDIDO',
            style: GoogleFonts.orbitron(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              letterSpacing: 4.0,
              color: AppColors.primaryCyan,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimensions.xs),
          Text(
            AppStrings.nodeLabel,
            style: GoogleFonts.rajdhani(
              fontSize: 12,
              letterSpacing: 2.5,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCentralRadar() {
    return GestureDetector(
      onTap: _isScanning ? null : _startScan,
      child: AnimatedBuilder(
        animation: _pulseAnim,
        builder: (context, child) {
          return Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.primaryCyan.withOpacity(0.15 * _pulseAnim.value),
                  AppColors.bioViolet.withOpacity(0.08 * _pulseAnim.value),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Anillo exterior pulsante
                Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primaryCyan
                          .withOpacity(0.4 * _pulseAnim.value),
                      width: AppDimensions.strokeMedium,
                    ),
                  ),
                ),

                // Anillo medio
                Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primaryCyan
                          .withOpacity(0.25 * _pulseAnim.value),
                      width: AppDimensions.strokeThin,
                    ),
                  ),
                ),

                // Núcleo central
                Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.gradientCore,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryCyan
                            .withOpacity(0.6 * _pulseAnim.value),
                        blurRadius: 30 * _pulseAnim.value,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Center(
                    child: _isScanning
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 3,
                          )
                        : Icon(
                            Icons.power_settings_new_rounded,
                            size: 80,
                            color: Colors.white.withOpacity(0.95),
                          ),
                  ),
                ),

                // Texto central
                if (!_isScanning)
                  Positioned(
                    bottom: 40,
                    child: Text(
                      'INICIAR',
                      style: GoogleFonts.orbitron(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 3.0,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTelemetryMatrix() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'MATRIZ DE TELEMETRÍA',
            style: GoogleFonts.orbitron(
              fontSize: 10,
              letterSpacing: 2.5,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppDimensions.sm),
          Wrap(
            spacing: AppDimensions.sm,
            runSpacing: AppDimensions.sm,
            children: [
              _buildHardwareChip(
                label: 'METABÓLICO',
                sublabel: 'CGM (Glucosa)',
                status: _hardwareStatus['metabolic']!,
                icon: Icons.water_drop_outlined,
              ),
              _buildHardwareChip(
                label: 'CARDIOVASCULAR',
                sublabel: 'PPG (HRV, BPM, SpO2)',
                status: _hardwareStatus['cardiovascular']!,
                icon: Icons.favorite_border_rounded,
              ),
              _buildHardwareChip(
                label: 'TERMODINÁMICA',
                sublabel: 'Sensor NTC (Temp)',
                status: _hardwareStatus['thermodynamic']!,
                icon: Icons.thermostat_outlined,
              ),
              _buildHardwareChip(
                label: 'CINEMÁTICA',
                sublabel: 'Accel/Gyro (Sueño)',
                status: _hardwareStatus['kinematic']!,
                icon: Icons.bedtime_outlined,
              ),
              _buildHardwareChip(
                label: 'FLUIDOS',
                sublabel: 'IoT Saliva/Orina',
                status: _hardwareStatus['fluids']!,
                icon: Icons.science_outlined,
              ),
              _buildHardwareChip(
                label: 'GENÓMICA',
                sublabel: 'Carga ADN',
                status: _hardwareStatus['genomic']!,
                icon: Icons.biotech_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHardwareChip({
    required String label,
    required String sublabel,
    required HardwareStatus status,
    required IconData icon,
  }) {
    final color = status.color;
    final width = (MediaQuery.of(context).size.width - AppDimensions.md * 3) / 2;

    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.sm,
        vertical: AppDimensions.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.panelElevated,
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
        border: Border.all(
          color: color.withOpacity(0.4),
          width: AppDimensions.strokeThin,
        ),
      ),
      child: Row(
        children: [
          // Icono
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              icon,
              size: 16,
              color: color,
            ),
          ),
          const SizedBox(width: AppDimensions.sm),

          // Textos
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.orbitron(
                    fontSize: 8,
                    letterSpacing: 1.5,
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  sublabel,
                  style: GoogleFonts.rajdhani(
                    fontSize: 9,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // Indicador de estado
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: status == HardwareStatus.online
                  ? [
                      BoxShadow(
                        color: color.withOpacity(0.6),
                        blurRadius: 6,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManualOverrideButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.md),
      child: GestureDetector(
        onTap: _isScanning ? null : _manualOverride,
        child: Container(
          width: double.infinity,
          height: 50,
          decoration: BoxDecoration(
            color: AppColors.panelElevated,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            border: Border.all(
              color: AppColors.stateWatch.withOpacity(0.5),
              width: AppDimensions.strokeThin,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.edit_outlined,
                color: AppColors.stateWatch,
                size: 16,
              ),
              const SizedBox(width: AppDimensions.sm),
              Text(
                'INGRESO MANUAL (Override)',
                style: GoogleFonts.orbitron(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  color: AppColors.stateWatch,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
//  ENUM: Hardware Status
// =============================================================================

enum HardwareStatus {
  offline,
  connecting,
  online;

  Color get color => switch (this) {
        HardwareStatus.offline => AppColors.stateOffline,
        HardwareStatus.connecting => AppColors.stateWatch,
        HardwareStatus.online => AppColors.stateNominal,
      };

  String get label => switch (this) {
        HardwareStatus.offline => 'OFFLINE',
        HardwareStatus.connecting => 'CONECTANDO...',
        HardwareStatus.online => 'ONLINE',
      };
}
