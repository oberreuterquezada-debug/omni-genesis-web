// =============================================================================
// OMNI-GÉNESIS 37 — UserEvent
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/foundation.dart';
import 'user_state.dart';

@immutable
sealed class UserEvent {
  const UserEvent();
}

final class UserIdentitySubmitted extends UserEvent {
  final String        patientId;
  final String        email;
  final PatientGender gender;

  const UserIdentitySubmitted({
    required this.patientId,
    required this.email,
    required this.gender,
  });
}

final class UserGenderChanged extends UserEvent {
  final PatientGender gender;
  const UserGenderChanged(this.gender);
}

final class UserSessionReset extends UserEvent {
  const UserSessionReset();
}
