// =============================================================================
// OMNI-GÉNESIS 37 — DigitalTwinCubit
//
// Motor de inferencia del Gemelo Digital. Recibe biométricos del
// MetabolicDashboardBloc y deriva el estado visual de cada órgano:
//   · BioStatus por órgano (colorimetría en tiempo real)
//   · Valores de billboarding para cada hotspot
//   · Selección de género para el asset 3D
//
// Integración:
//   · En la pantalla, un BlocListener<MetabolicDashboardBloc> llama a
//     cubit.updateFromBiometrics(state) en cada MetabolicDashboardActive.
//
// Patente INAPI N° 2026-01041
// =============================================================================

import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/blocs/user/user_state.dart';
import '../bloc/metabolic_dashboard_state.dart';
import 'digital_twin_state.dart';

class DigitalTwinCubit extends Cubit<DigitalTwinState> {
  DigitalTwinCubit() : super(const DigitalTwinInitial()) {
    _initialize();
  }

  final _rng = math.Random();

  // ─── Valores simulados de sensores no BLE ──────────────────────────────────
  // (Reemplazar con datos reales en Núcleo 5)

  double _bpm     = 72.0;
  double _spo2    = 98.0;
  double _stressL = 28.0; // 0–100

  // ─── Arranque ───────────────────────────────────────────────────────────────

  void _initialize() {
    // Inicializar con género por defecto. El MetabolicDashboardScreen
    // debe llamar a setGenderFromUser() después de leer el UserBloc.
    emit(DigitalTwinReady(
      gender:   PatientGender.male,
      hotspots: _buildDefaultHotspots(),
    ));
  }

  /// Actualiza el género desde el UserBloc (llamado por MetabolicDashboardScreen).
  void setGenderFromUser(PatientGender gender) {
    final current = state;
    if (current is! DigitalTwinReady) return;
    if (current.gender == gender) return; // Ya está configurado
    emit(current.copyWith(gender: gender));
  }

  // ─── API pública ─────────────────────────────────────────────────────────────

  /// Cambia el modelo 3D. Dispara una nueva emisión para recargar ModelViewer.
  void setGender(PatientGender gender) {
    final current = state;
    if (current is! DigitalTwinReady) return;
    emit(current.copyWith(gender: gender));
  }

  /// Selecciona un órgano para mostrar su billboarding label.
  /// Si el mismo órgano ya está seleccionado, lo deselecciona (toggle).
  void selectOrgan(OrganSystem system) {
    final current = state;
    if (current is! DigitalTwinReady) return;

    if (current.selectedSystem == system) {
      emit(current.copyWith(clearSelection: true));
    } else {
      emit(current.copyWith(selectedSystem: system));
    }
  }

  /// Deselecciona cualquier órgano activo (tap fuera de un hotspot).
  void deselectOrgan() {
    final current = state;
    if (current is! DigitalTwinReady) return;
    emit(current.copyWith(clearSelection: true));
  }

  /// Recibe biométricos frescos del MetabolicDashboardBloc y deriva
  /// el BioStatus + valores de cada órgano.
  void updateFromBiometrics(MetabolicDashboardActive biometrics) {
    final current = state;
    if (current is! DigitalTwinReady) return;

    // Simular derivados de sensores auxiliares con variación plausible
    _bpm   = (_deriveBpm(biometrics.hrvMs)     + (_rng.nextDouble() - 0.5) * 4).clamp(45, 140);
    _spo2  = (_deriveSpo2(biometrics.hrvMs)    + (_rng.nextDouble() - 0.5) * 0.6).clamp(93, 99.9);
    _stressL = _deriveStress(biometrics.hrvMs, biometrics.sleepQualityScore);

    final newHotspots = _deriveHotspots(biometrics);
    emit(current.copyWith(hotspots: newHotspots));
  }

  // ─── Derivación de BioStatus por órgano ─────────────────────────────────────

  List<OrganHotspot> _deriveHotspots(MetabolicDashboardActive bio) {
    return [
      _buildBrain(bio),
      _buildHeart(),
      _buildLungs(),
      _buildLiver(bio.glucoseMgDl),
      _buildSpine(bio.hormoneData),
      _buildWristLeft(bio.temperatureCelsius),
      _buildWristRight(bio.temperatureCelsius),
      _buildKneeLeft(),
      _buildKneeRight(),
    ];
  }

  OrganHotspot _buildBrain(MetabolicDashboardActive bio) {
    final status = _stressL > 70
        ? BioStatus.alert
        : _stressL > 40
            ? BioStatus.caution
            : BioStatus.optimal;
    final sleepPct = bio.sleepQualityScore != null
        ? '${(bio.sleepQualityScore! * 100).toStringAsFixed(0)}%'
        : 'N/D';
    return OrganHotspot(
      system:  OrganSystem.brain,
      status:  status,
      value:   _stressL.toStringAsFixed(0),
      unit:    '/ 100',
      context: 'Estrés · Sueño $sleepPct',
    );
  }

  OrganHotspot _buildHeart() {
    final status = _bpm > 110
        ? BioStatus.alert
        : _bpm > 90 || _bpm < 55
            ? BioStatus.caution
            : BioStatus.optimal;
    return OrganHotspot(
      system:  OrganSystem.heart,
      status:  status,
      value:   _bpm.toStringAsFixed(0),
      unit:    'BPM',
      context: _bpm > 100 ? 'Taquicardia leve' : 'Ritmo sinusal',
    );
  }

  OrganHotspot _buildLungs() {
    final status = _spo2 < 94
        ? BioStatus.alert
        : _spo2 < 97
            ? BioStatus.caution
            : BioStatus.optimal;
    return OrganHotspot(
      system:  OrganSystem.lungs,
      status:  status,
      value:   _spo2.toStringAsFixed(1),
      unit:    '% SpO₂',
      context: _spo2 >= 97 ? 'Saturación nominal' : 'Revisar oxigenación',
    );
  }

  OrganHotspot _buildLiver(double glucoseMgDl) {
    // El hígado tiene glow dorado si glucosa > 100 (CGM activo en zona de alerta)
    final status = glucoseMgDl < 55 || glucoseMgDl > 160
        ? BioStatus.alert
        : glucoseMgDl > 100
            ? BioStatus.caution  // ← GOLDEN GLOW: pico glucémico
            : BioStatus.optimal;
    return OrganHotspot(
      system:  OrganSystem.liver,
      status:  status,
      value:   glucoseMgDl.toStringAsFixed(1),
      unit:    'mg/dL',
      context: _glucoseContext(glucoseMgDl),
    );
  }

  OrganHotspot _buildSpine(Map<String, double>? hormoneData) {
    // ADN/Genómica: siempre cian, estático
    final cortisol = hormoneData?['cortisol'];
    final context  = cortisol != null
        ? 'Cortisol: ${cortisol.toStringAsFixed(1)} μg/dL'
        : 'FTO · MC4R · TCF7L2';
    return OrganHotspot(
      system:  OrganSystem.spine,
      status:  BioStatus.genetic,
      value:   'ADN',
      unit:    '',
      context: context,
    );
  }

  OrganHotspot _buildWristLeft(double? tempC) {
    final temp = tempC ?? 36.5;
    return OrganHotspot(
      system:  OrganSystem.wristLeft,
      status:  BioStatus.genetic,
      value:   temp.toStringAsFixed(1),
      unit:    '°C',
      context: 'Termodinámica · Cian',
    );
  }

  OrganHotspot _buildWristRight(double? tempC) {
    final temp = tempC ?? 36.5;
    return OrganHotspot(
      system:  OrganSystem.wristRight,
      status:  BioStatus.genetic,
      value:   temp.toStringAsFixed(1),
      unit:    '°C',
      context: 'Cinemática · Cian',
    );
  }

  OrganHotspot _buildKneeLeft() => const OrganHotspot(
        system:  OrganSystem.kneeLeft,
        status:  BioStatus.genetic,
        value:   'OK',
        unit:    '',
        context: 'Articulación nominal',
      );

  OrganHotspot _buildKneeRight() => const OrganHotspot(
        system:  OrganSystem.kneeRight,
        status:  BioStatus.genetic,
        value:   'OK',
        unit:    '',
        context: 'Articulación nominal',
      );

  // ─── Helpers de derivación fisiológica ──────────────────────────────────────

  /// BPM inverso al HRV (relación aproximada, no clínica).
  double _deriveBpm(double hrv) => (85 - hrv * 0.28).clamp(50, 130);

  /// SpO2 correlaciona levemente con HRV en reposo.
  double _deriveSpo2(double hrv) => (94.5 + hrv * 0.045).clamp(93, 99.5);

  /// Nivel de estrés: HRV bajo = estrés alto.
  double _deriveStress(double hrv, double? sleepScore) {
    double stress = ((100 - hrv) * 0.7).clamp(0, 100);
    if (sleepScore != null) stress *= (1.2 - sleepScore); // sueño malo → +estrés
    return stress.clamp(0, 100);
  }

  String _glucoseContext(double g) {
    if (g < 55)  return '⚠ HIPOGLUCEMIA SEVERA';
    if (g < 70)  return 'Hipoglucemia leve';
    if (g <= 100) return 'Rango nominal';
    if (g <= 140) return 'Pico posprandial';
    if (g <= 180) return '⚠ Hiperglucemia';
    return '⚠ HIPERGLUCEMIA SEVERA';
  }

  // ─── Hotspots por defecto (sin biométricos aún) ───────────────────────────

  List<OrganHotspot> _buildDefaultHotspots() {
    return OrganSystem.values.map((system) => OrganHotspot(
      system:  system,
      status:  system.defaultStatus,
      value:   '--',
      unit:    '',
      context: 'Esperando sensor BLE...',
    )).toList();
  }
}
