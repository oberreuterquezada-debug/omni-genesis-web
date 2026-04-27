// =============================================================================
// OMNI-GÉNESIS 37 — BiometricSyncBloc
//
// Orquesta el ⏻ Power Core:
//   [1] Evento PowerCorePressed
//   [2] Emite SyncTransducting (UI: modo scanning)
//   [3] Dispara el payload a través del OmniGenesisApiService
//   [4a] Si hay ticket  → SyncRescueDispatched(ticket)
//   [4b] Si falla       → SyncBridgeError(mensaje)
// =============================================================================

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/datasources/omni_genesis_api_service.dart';
import '../../data/models/biometric_ingestion_request.dart';
import 'biometric_sync_event.dart';
import 'biometric_sync_state.dart';

class BiometricSyncBloc extends Bloc<BiometricSyncEvent, BiometricSyncUiState> {
  BiometricSyncBloc({OmniGenesisApiService? apiService})
    : _api = apiService ?? OmniGenesisApiService(),
      super(const SyncIdle()) {
    on<PowerCorePressed>(_onPowerCorePressed);
    on<TransductionReset>(_onReset);
  }

  final OmniGenesisApiService _api;

  Future<void> _onPowerCorePressed(
    PowerCorePressed event,
    Emitter<BiometricSyncUiState> emit,
  ) async {
    emit(const SyncTransducting());

    try {
      // MVP V1.0 — payload simulado (crisis de glucosa).
      // Próxima iteración: obtener lectura real desde flutter_blue_plus.
      final request = BiometricIngestionRequest.simulatedCrisis();
      final ticket = await _api.ingestBiometry(request);
      emit(SyncRescueDispatched(ticket));
    } on OmniApiException catch (e) {
      emit(SyncBridgeError(e.message, statusCode: e.statusCode));
    } catch (e) {
      emit(SyncBridgeError('Fallo inesperado: $e'));
    }
  }

  void _onReset(TransductionReset event, Emitter<BiometricSyncUiState> emit) {
    emit(const SyncIdle());
  }
}
