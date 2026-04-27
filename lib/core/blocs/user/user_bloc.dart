// =============================================================================
// OMNI-GÉNESIS 37 — UserBloc
//
// BLoC global (provisto en la raíz de la app). Gestiona identidad del paciente
// y género biológico para el Gemelo Digital y el sistema de personalización.
//
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter_bloc/flutter_bloc.dart';
import 'user_event.dart';
import 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  UserBloc() : super(const UserInitial()) {
    on<UserIdentitySubmitted>(_onIdentitySubmitted);
    on<UserGenderChanged>(_onGenderChanged);
    on<UserSessionReset>(_onReset);
  }

  void _onIdentitySubmitted(
    UserIdentitySubmitted event,
    Emitter<UserState> emit,
  ) {
    emit(UserIdentified(
      patientId: event.patientId.trim(),
      email:     event.email.trim().toLowerCase(),
      gender:    event.gender,
    ));
  }

  void _onGenderChanged(
    UserGenderChanged event,
    Emitter<UserState> emit,
  ) {
    final s = state;
    if (s is UserIdentified) emit(s.copyWith(gender: event.gender));
  }

  void _onReset(UserSessionReset event, Emitter<UserState> emit) =>
      emit(const UserInitial());
}
