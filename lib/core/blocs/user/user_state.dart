// =============================================================================
// OMNI-GÉNESIS 37 — UserState
//
// Estado global del paciente. Persiste género e identidad a través de todas
// las pantallas del sistema.
//
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// ─── Enums ────────────────────────────────────────────────────────────────────

enum PatientGender {
  male,
  female;

  String get label => switch (this) {
        PatientGender.male   => 'MASCULINO',
        PatientGender.female => 'FEMENINO',
      };

  String get glyph => switch (this) {
        PatientGender.male   => '♂',
        PatientGender.female => '♀',
      };

  String get modelPath => switch (this) {
        PatientGender.male   => 'assets/models/male_body.glb',
        PatientGender.female => 'assets/models/female_body.glb',
      };

  IconData get icon => switch (this) {
        PatientGender.male   => Icons.male_rounded,
        PatientGender.female => Icons.female_rounded,
      };
}

// ─── States ───────────────────────────────────────────────────────────────────

@immutable
sealed class UserState {
  const UserState();
}

final class UserInitial extends UserState {
  const UserInitial();
}

final class UserIdentified extends UserState {
  final String      patientId;
  final String      email;
  final PatientGender gender;

  const UserIdentified({
    required this.patientId,
    required this.email,
    required this.gender,
  });

  UserIdentified copyWith({
    String?       patientId,
    String?       email,
    PatientGender? gender,
  }) =>
      UserIdentified(
        patientId: patientId ?? this.patientId,
        email:     email     ?? this.email,
        gender:    gender    ?? this.gender,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserIdentified &&
          patientId == other.patientId &&
          email     == other.email &&
          gender    == other.gender;

  @override
  int get hashCode => Object.hash(patientId, email, gender);
}
