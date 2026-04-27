// =============================================================================
// OMNI-GÉNESIS — Entrypoint
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'firebase_options.dart'; // TODO: Generar con `flutterfire configure`
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // -------- Carga de variables de entorno (.env) --------
  await dotenv.load(fileName: ".env");

  // -------- Firebase Initialization (V2.0) --------
  // TODO: Ejecutar `flutterfire configure` para generar firebase_options.dart
  // Una vez generado, descomentar las siguientes líneas:
  // await Firebase.initializeApp(
  //   options: DefaultFirebaseOptions.currentPlatform,
  // );

  // -------- Bloqueo de orientación — UI clínica en portrait-primary --------
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // -------- Overlay transparente para HUD inmersivo --------
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF05070D),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const OmniGenesisApp());
}
