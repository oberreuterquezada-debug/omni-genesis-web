// =============================================================================
// OMNI-GÉNESIS 37 — MetabolicDashboardBloc
//
// Motor del Quirófano Digital. Orquesta:
//   [1] Simulación de latencia BLE (1.5–3 s → conectado)
//   [2] Ticker de biométricos mock cada 3 s (glucosa + HRV)
//   [3] Derivación automática de BiologicalState
//   [4] Retransmisión del evento de análisis para navegación al Marketplace
//
// DI: crear como factory en injection_container.dart cuando se integre get_it:
//   sl.registerFactory(() => MetabolicDashboardBloc());
//
// Patente INAPI N° 2026-01041
// =============================================================================

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/biological_state.dart';
import 'metabolic_dashboard_event.dart';
import 'metabolic_dashboard_state.dart';

class MetabolicDashboardBloc
    extends Bloc<MetabolicDashboardEvent, MetabolicDashboardUiState> {
  MetabolicDashboardBloc() : super(const MetabolicDashboardInitial()) {
    on<MetabolicDashboardStarted>(_onStarted);
    on<MetabolicDashboardStopped>(_onStopped);
    on<MetabolicDashboardAnalyzeRequested>(_onAnalyzeRequested);
    on<MetabolicDashboardBleChanged>(_onBleChanged);
    on<MetabolicDashboardBiometricsReceived>(_onBiometricsReceived);
  }

  // ─── Timers internos ────────────────────────────────────────────────────────

  Timer? _bleTimer;
  Timer? _biometricsTicker;
  final _rng = math.Random();

  /// Bases fisiológicas del paciente — se derivan al arrancar la sesión.
  late double _glucoseBase;
  late double _hrvBase;

  // ─── Handler: arranque ──────────────────────────────────────────────────────

  Future<void> _onStarted(
    MetabolicDashboardStarted event,
    Emitter<MetabolicDashboardUiState> emit,
  ) async {
    // Bases de simulación plausibles (MVP V1.0 — sin sensor real)
    _glucoseBase = 75 + _rng.nextDouble() * 80;  // 75–155 mg/dL
    _hrvBase     = 38 + _rng.nextDouble() * 42;  // 38–80 ms

    emit(const MetabolicDashboardSearching());

    // Emitir estado "activo buscando" inmediatamente para poblar la UI
    emit(MetabolicDashboardActive(
      bleStatus:       BleStatus.searching,
      glucoseMgDl:     _glucoseBase,
      hrvMs:           _hrvBase,
      biologicalState: BiologicalStateX.fromBiometrics(
        glucoseMgDl: _glucoseBase,
        hrvMs:       _hrvBase,
      ),
    ));

    // Latencia de conexión BLE simulada: 1.5–3.0 s
    final bleDelay = Duration(milliseconds: 1500 + _rng.nextInt(1500));
    _bleTimer = Timer(bleDelay, () {
      if (!isClosed) add(const MetabolicDashboardBleChanged(BleStatus.connected));
    });
  }

  // ─── Handler: conexión BLE ───────────────────────────────────────────────────

  void _onBleChanged(
    MetabolicDashboardBleChanged event,
    Emitter<MetabolicDashboardUiState> emit,
  ) {
    final current = state;
    if (current is! MetabolicDashboardActive) return;

    emit(current.copyWith(bleStatus: event.status));

    // Arrancar el ticker de biométricos una vez conectado
    if (event.status == BleStatus.connected) {
      _biometricsTicker = Timer.periodic(
        const Duration(seconds: 3),
        (_) => _pushMockBiometrics(),
      );
    }
  }

  // ─── Handler: biométricos ────────────────────────────────────────────────────

  void _onBiometricsReceived(
    MetabolicDashboardBiometricsReceived event,
    Emitter<MetabolicDashboardUiState> emit,
  ) {
    final current = state;
    if (current is! MetabolicDashboardActive) return;

    final newBio = BiologicalStateX.fromBiometrics(
      glucoseMgDl: event.glucoseMgDl,
      hrvMs:       event.hrvMs,
    );

    emit(current.copyWith(
      glucoseMgDl:     event.glucoseMgDl,
      hrvMs:           event.hrvMs,
      biologicalState: newBio,
    ));
  }

  // ─── Handler: analizar (navegación) ─────────────────────────────────────────

  /// No muta el estado — la pantalla escucha este evento con BlocListener
  /// y ejecuta Navigator/GoRouter hacia el Marketplace GPS.
  void _onAnalyzeRequested(
    MetabolicDashboardAnalyzeRequested event,
    Emitter<MetabolicDashboardUiState> emit,
  ) {
    // No-op en el BLoC: la navegación la gestiona la presentación.
  }

  // ─── Handler: detención ──────────────────────────────────────────────────────

  Future<void> _onStopped(
    MetabolicDashboardStopped event,
    Emitter<MetabolicDashboardUiState> emit,
  ) async {
    _cancelTimers();
    emit(const MetabolicDashboardInitial());
  }

  // ─── Helpers internos ────────────────────────────────────────────────────────

  /// Genera una lectura mock con oscilación fisiológica suave alrededor
  /// de la base del paciente. Simula variación real de glucosa intersticial.
  void _pushMockBiometrics() {
    if (isClosed) return;

    // Drift lento de la base (±2 mg/dL y ±1 ms por tick)
    _glucoseBase = (_glucoseBase + (_rng.nextDouble() - 0.48) * 4)
        .clamp(50.0, 230.0);
    _hrvBase = (_hrvBase + (_rng.nextDouble() - 0.48) * 2)
        .clamp(18.0, 100.0);

    // Oscilación puntual alrededor de la base
    final glucose = (_glucoseBase + (_rng.nextDouble() - 0.5) * 20)
        .clamp(50.0, 230.0);
    final hrv = (_hrvBase + (_rng.nextDouble() - 0.5) * 10)
        .clamp(18.0, 100.0);

    add(MetabolicDashboardBiometricsReceived(
      glucoseMgDl: double.parse(glucose.toStringAsFixed(1)),
      hrvMs:       double.parse(hrv.toStringAsFixed(1)),
    ));
  }

  void _cancelTimers() {
    _bleTimer?.cancel();
    _biometricsTicker?.cancel();
    _bleTimer         = null;
    _biometricsTicker = null;
  }

  @override
  Future<void> close() {
    _cancelTimers();
    return super.close();
  }
}
