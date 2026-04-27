// =============================================================================
// OMNI-GÉNESIS 37 — Estados del BiometricSyncBloc
// =============================================================================

import 'package:equatable/equatable.dart';
import '../../data/models/rescue_ticket_response.dart';

sealed class BiometricSyncUiState extends Equatable {
  const BiometricSyncUiState();
  @override
  List<Object?> get props => [];
}

/// Sistema apagado, listo para ser encendido.
class SyncIdle extends BiometricSyncUiState {
  const SyncIdle();
}

/// Ingesta en tránsito hacia la bóveda WORM.
class SyncTransducting extends BiometricSyncUiState {
  const SyncTransducting();
}

/// Gemini emitió un ticket de rescate válido.
class SyncRescueDispatched extends BiometricSyncUiState {
  const SyncRescueDispatched(this.ticket);
  final RescueTicketResponse ticket;

  @override
  List<Object?> get props => [ticket.ticketRational];
}

/// Fallo en el puente — UI debe permitir reintento.
class SyncBridgeError extends BiometricSyncUiState {
  const SyncBridgeError(this.message, {this.statusCode});
  final String message;
  final int? statusCode;

  @override
  List<Object?> get props => [message, statusCode];
}
