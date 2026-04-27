// =============================================================================
// OMNI-GÉNESIS 37 — Eventos del BiometricSyncBloc
// =============================================================================

import 'package:equatable/equatable.dart';

sealed class BiometricSyncEvent extends Equatable {
  const BiometricSyncEvent();
  @override
  List<Object?> get props => [];
}

/// El operador presionó el ⏻ Power Core.
/// Dispara ingesta biométrica → Bóveda WORM → Ticket de rescate.
class PowerCorePressed extends BiometricSyncEvent {
  const PowerCorePressed();
}

/// Reset manual tras un error.
class TransductionReset extends BiometricSyncEvent {
  const TransductionReset();
}
