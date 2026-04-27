// =============================================================================
// OMNI-GÉNESIS — OnboardingModel
// Estado y payload del onboarding multi-step con ADN.
// Patente INAPI N° 2026-01041
// =============================================================================

class OnboardingModel {
  final String nombre;
  final int edad;
  final String? dnaFileName;
  final String? dnaFileContent;

  const OnboardingModel({
    this.nombre = '',
    this.edad = 0,
    this.dnaFileName,
    this.dnaFileContent,
  });

  OnboardingModel copyWith({
    String? nombre,
    int? edad,
    String? dnaFileName,
    String? dnaFileContent,
  }) {
    return OnboardingModel(
      nombre: nombre ?? this.nombre,
      edad: edad ?? this.edad,
      dnaFileName: dnaFileName ?? this.dnaFileName,
      dnaFileContent: dnaFileContent ?? this.dnaFileContent,
    );
  }

  bool get isDnaLoaded => dnaFileContent != null && dnaFileContent!.isNotEmpty;
  bool get isPersonalDataComplete => nombre.isNotEmpty && edad > 0;

  Map<String, dynamic> toJson() => {
        'nombre': nombre,
        'edad': edad,
        'dnaFileName': dnaFileName,
        'dnaContent': dnaFileContent,
      };
}
