// =============================================================================
// OMNI-GÉNESIS 37 — AdTechCarousel v3
// Motor Ad-Tech: 4+ Platos con 3 Opciones de Servicio
//
// Opciones: 1) Asesoría Nutricional IA  2) Delivery  3) Recogida
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:url_launcher/url_launcher.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import '../../../../core/services/gemini_medical_service.dart';
import '../../../../core/services/pdf_export_service.dart';

class AdTechCarousel extends StatelessWidget {
  AdTechCarousel({super.key});

  // MOCK EXPANDIDO: 4 PLATOS CON IMÁGENES Y DIAGNÓSTICO GEMINI
  final List<Map<String, String>> metabolicDishes = [
    {
      "name": "Salmón Sincronizado",
      "impact": "Cero Pico Glicémico",
      "eta": "12 min",
      "price": "\$18.50",
      "image": "https://images.unsplash.com/photo-1467003909585-2f8a72700288?auto=format&fit=crop&q=80&w=400",
      "gemini_diagnosis": "Análisis Epigenético (Gemini 2.5): Tu HRV actual indica estrés celular. Este salmón rico en Omega-3 DHA reducirá la inflamación aguda sin alterar tu curva de glucosa. El horno IoT ya está precalentando a 160°C para no degradar los aminoácidos."
    },
    {
      "name": "Keto Bowl Termogénico",
      "impact": "Oxidación de Grasas",
      "eta": "15 min",
      "price": "\$14.20",
      "image": "https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&q=80&w=400",
      "gemini_diagnosis": "Análisis Epigenético (Gemini 2.5): Estás en ventana de autofagia. Este bowl activará la ruta AMPK, forzando a tu cuerpo a utilizar grasa visceral como energía primaria durante las próximas 4 horas."
    },
    {
      "name": "Ramen Óseo Regenerativo",
      "impact": "Reparación Tisular",
      "eta": "20 min",
      "price": "\$16.00",
      "image": "https://images.unsplash.com/photo-1569718212165-3a8278d5f624?auto=format&fit=crop&q=80&w=400",
      "gemini_diagnosis": "Análisis Epigenético (Gemini 2.5): Tu colágeno tipo II está bajo. Este caldo de huesos con glicina y prolina activará la síntesis de matriz extracelular, reparando cartílago y tendones en 72 horas."
    },
    {
      "name": "Aislado Proteico + MCT",
      "impact": "Recuperación Rápida",
      "eta": "8 min",
      "price": "\$9.90",
      "image": "https://images.unsplash.com/photo-1579722821273-0f6c7d44362f?auto=format&fit=crop&q=80&w=400",
      "gemini_diagnosis": "Análisis Epigenético (Gemini 2.5): Post-entrenamiento detectado. Este aislado con MCT Oil activará mTOR para síntesis proteica muscular, mientras las cetonas exógenas mantienen tu claridad mental sin crash de insulina."
    }
  ];

  void _showGeminiDiagnosis(BuildContext context, Map<String, String> dish) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _GeminiDiagnosisPanel(dish: dish),
    );
  }

  void _handleDelivery(BuildContext context, String dishName) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _DeliveryOptionsPanel(dishName: dishName),
    );
  }

  void _handlePickup(BuildContext context, String dishName) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _PickupNavigationPanel(dishName: dishName),
    );
  }

  Future<void> _handleMetaverse(BuildContext context, String dishName) async {
    debugPrint("🌐 Abriendo Metaverso para: $dishName");
    final Uri webUri = Uri.parse("https://www.doctor-restaurant.com");
    
    try {
      if (await canLaunchUrl(webUri)) {
        await launchUrl(webUri, mode: LaunchMode.externalApplication);
      } else {
        debugPrint("❌ No se puede abrir el navegador");
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("No se puede abrir el navegador web")),
          );
        }
      }
    } catch (e) {
      debugPrint("❌ Error al abrir navegador: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 30.0,
      left: 0,
      right: 0,
      height: 420.0, // Altura aumentada para proporción visual óptima en iPhone
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: metabolicDishes.length,
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        itemBuilder: (context, index) {
          final dish = metabolicDishes[index];
          return Container(
            width: 320.0,
            margin: const EdgeInsets.only(right: 16.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16.0),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    border: Border.all(color: Colors.cyanAccent.withOpacity(0.3)),
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // IMAGEN EXPANDIDA (Ocupará toda la parte superior disponible)
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(16.0)),
                            image: DecorationImage(
                              image: NetworkImage(dish["image"]!),
                              fit: BoxFit.cover, // Mantiene la foto completa y apetitosa
                            ),
                          ),
                        ),
                      ),
                      // ZONA DE TEXTOS Y BOTONES
                      Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // NOMBRE Y PRECIO
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    dish["name"]!,
                                    style: const TextStyle(color: Colors.white, fontSize: 15.0, fontWeight: FontWeight.bold),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(dish["price"]!, style: const TextStyle(color: Colors.cyanAccent, fontSize: 16.0, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            const SizedBox(height: 4.0),
                            // ETIQUETA DE IMPACTO
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
                              decoration: BoxDecoration(
                                color: Colors.cyan.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(4.0),
                              ),
                              child: Text(
                                dish["impact"]!.toUpperCase(),
                                style: const TextStyle(color: Colors.cyanAccent, fontSize: 9.0, letterSpacing: 0.8),
                              ),
                            ),
                            const SizedBox(height: 10.0),
                            // FILA 1: 2 BOTONES
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // BOTÓN 1: ASESORÍA NUTRICIONAL IA
                                Expanded(
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.cyanAccent,
                                      side: const BorderSide(color: Colors.cyanAccent, width: 1.5),
                                      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                                    ),
                                    onPressed: () => _showGeminiDiagnosis(context, dish),
                                    child: const Column(
                                      children: [
                                        Icon(Icons.psychology, size: 16),
                                        SizedBox(height: 2),
                                        Text("IA MÉDICA", style: TextStyle(fontSize: 7, fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6.0),
                                // BOTÓN 2: DELIVERY
                                Expanded(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.orange,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                                    ),
                                    onPressed: () => _handleDelivery(context, dish["name"]!),
                                    child: const Column(
                                      children: [
                                        Icon(Icons.delivery_dining, size: 16),
                                        SizedBox(height: 2),
                                        Text("DELIVERY", style: TextStyle(fontSize: 7, fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6.0),
                            // FILA 2: 2 BOTONES
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // BOTÓN 3: RECOGIDA
                                Expanded(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.cyan,
                                      foregroundColor: Colors.black,
                                      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                                    ),
                                    onPressed: () => _handlePickup(context, dish["name"]!),
                                    child: const Column(
                                      children: [
                                        Icon(Icons.directions_walk, size: 16),
                                        SizedBox(height: 2),
                                        Text("RECOGIDA", style: TextStyle(fontSize: 7, fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6.0),
                                // BOTÓN 4: METAVERSO
                                Expanded(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.purple,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                                    ),
                                    onPressed: () => _handleMetaverse(context, dish["name"]!),
                                    child: const Column(
                                      children: [
                                        Icon(Icons.language, size: 16),
                                        SizedBox(height: 2),
                                        Text("METAVERSO", style: TextStyle(fontSize: 7, fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// PANEL EMERGENTE GEMINI (BOTTOM SHEET) - CON GENERACIÓN EN TIEMPO REAL
class _GeminiDiagnosisPanel extends StatefulWidget {
  final Map<String, String> dish;
  const _GeminiDiagnosisPanel({required this.dish});

  @override
  State<_GeminiDiagnosisPanel> createState() => _GeminiDiagnosisPanelState();
}

class _GeminiDiagnosisPanelState extends State<_GeminiDiagnosisPanel> {
  final GeminiMedicalService _aiService = GeminiMedicalService();
  String _clinicalReport = "";
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _generateRealTimeAudit();
  }

  Future<void> _generateRealTimeAudit() async {
    // MATRIZ BIOMÉTRICA SIMULADA (Próximamente conectada a la Capa 2 / Puntos de Luz 3D)
    final Map<String, dynamic> currentMatrix = {
      'cerebro': 'Estrés moderado, ciclos REM incompletos (Alerta Amarilla)',
      'corazon': '72 BPM estables (Verde)',
      'pulmones': 'SpO2 98% (Verde)',
      'pancreas': 'Glucosa 118 mg/dL post-estrés (Amarilla)',
      'rinones': 'pH 6.5, trazas de cetonas (Verde)',
      'glandulas': 'Pico de Cortisol detectado (Rojo)',
      'musculos': 'Tensión cervical alta (Amarilla)',
      'piel': '36.8°C Termodinámica estable (Verde)'
    };

    final report = await _aiService.generateGenesisProtocol(
      biometricMatrix: currentMatrix,
      targetDish: widget.dish["name"]!,
    );
    
    setState(() {
      _clinicalReport = report;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
        child: Container(
          padding: const EdgeInsets.all(24.0),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.85),
            border: Border(top: BorderSide(color: Colors.cyanAccent.withOpacity(0.5), width: 2)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.auto_awesome, color: Colors.cyanAccent, size: 28),
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: Text(
                      "INFORME GÉNESIS PROTOCOLO",
                      style: TextStyle(
                        color: Colors.cyanAccent.withOpacity(0.9),
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20.0),
              Text(
                widget.dish["name"]!.toUpperCase(),
                style: const TextStyle(color: Colors.white, fontSize: 24.0, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16.0),
              
              // ZONA DE CARGA CON HOLOGRAMA 3D
              Expanded(
                child: _isLoading 
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // INYECCIÓN DEL AVATAR .GLB ROTATORIO
                          SizedBox(
                            height: 180,
                            width: 180,
                            child: ModelViewer(
                              src: 'assets/models/avatar_omni.glb',
                              alt: 'Avatar Omni Genesis',
                              autoRotate: true,
                              rotationPerSecond: '30deg',
                              cameraControls: false,
                              disableZoom: true,
                              interactionPrompt: InteractionPrompt.none,
                              backgroundColor: Colors.transparent,
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            "Sintetizando variables a través de Omni Genesis 37...", 
                            style: TextStyle(
                              color: Colors.cyanAccent, 
                              fontSize: 14, 
                              letterSpacing: 1.2, 
                              fontWeight: FontWeight.bold
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      )
                    )
                  : SingleChildScrollView(
                      child: Text(
                        _clinicalReport,
                        style: const TextStyle(color: Colors.grey, fontSize: 14.0, height: 1.6),
                      ),
                    ),
              ),
              
              const SizedBox(height: 28.0),
              
              // BOTÓN EXPORTAR PDF
              if (!_isLoading)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16.0),
                    ),
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text("DESCARGAR COMO PDF", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    onPressed: () async {
                      try {
                        await PdfExportService.generateAndShareClinicalReport(_clinicalReport);
                      } catch (e) {
                        debugPrint("❌ Error al generar PDF: $e");
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("Error al generar PDF: ${e.toString()}"),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
                  ),
                ),
              
              const SizedBox(height: 12.0),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.cyan,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("ENTENDIDO - CERRAR REPORTE", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

// PANEL DE OPCIONES DE DELIVERY
class _DeliveryOptionsPanel extends StatelessWidget {
  final String dishName;
  const _DeliveryOptionsPanel({required this.dishName});

  Future<void> _openDeliveryApp(BuildContext context, String app, String url) async {
    debugPrint("🚗 Abriendo $app para: $dishName");
    final Uri uri = Uri.parse(url);
    
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (context.mounted) Navigator.pop(context);
      } else {
        debugPrint("❌ No se puede abrir $app");
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("$app no está instalado en este dispositivo")),
          );
        }
      }
    } catch (e) {
      debugPrint("❌ Error al abrir $app: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
        child: Container(
          padding: const EdgeInsets.all(24.0),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.85),
            border: Border(top: BorderSide(color: Colors.orange.withOpacity(0.5), width: 2)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.delivery_dining, color: Colors.orange, size: 28),
                  const SizedBox(width: 12.0),
                  const Expanded(
                    child: Text(
                      "OPCIONES DE DELIVERY",
                      style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, letterSpacing: 1.2, fontSize: 14),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20.0),
              Text(
                dishName.toUpperCase(),
                style: const TextStyle(color: Colors.white, fontSize: 20.0, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20.0),
              // BOTÓN PEDIDOS YA
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                  ),
                  icon: const Icon(Icons.restaurant),
                  label: const Text("PEDIR EN PEDIDOS YA", style: TextStyle(fontWeight: FontWeight.bold)),
                  onPressed: () => _openDeliveryApp(context, "Pedidos Ya", "pedidosya://"),
                ),
              ),
              const SizedBox(height: 12.0),
              // BOTÓN UBER EATS
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                  ),
                  icon: const Icon(Icons.fastfood),
                  label: const Text("PEDIR EN UBER EATS", style: TextStyle(fontWeight: FontWeight.bold)),
                  onPressed: () => _openDeliveryApp(context, "Uber Eats", "ubereats://"),
                ),
              ),
              const SizedBox(height: 12.0),
              // BOTÓN RAPPI
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                  ),
                  icon: const Icon(Icons.shopping_bag),
                  label: const Text("PEDIR EN RAPPI", style: TextStyle(fontWeight: FontWeight.bold)),
                  onPressed: () => _openDeliveryApp(context, "Rappi", "rappi://"),
                ),
              ),
              const SizedBox(height: 12.0),
              // BOTÓN PÁGINA WEB PROPIA
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                  ),
                  icon: const Icon(Icons.language),
                  label: const Text("PEDIR EN DOCTOR-RESTAURANT.COM", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  onPressed: () => _openDeliveryApp(context, "Doctor Restaurant", "https://www.doctor-restaurant.com"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// PANEL DE NAVEGACIÓN PARA RECOGIDA
class _PickupNavigationPanel extends StatelessWidget {
  final String dishName;
  const _PickupNavigationPanel({required this.dishName});

  Future<void> _openMapsNavigation(BuildContext context) async {
    // Coordenadas de Dark Kitchen OMNI-GÉNESIS (ejemplo: Santiago Centro)
    const double lat = -33.4372;
    const double lng = -70.6506;
    const String address = "Dark Kitchen OMNI-GÉNESIS, Santiago Centro";
    
    debugPrint("📍 Abriendo navegación GPS hacia: $address");
    
    // Intentar abrir Apple Maps primero (iOS), luego Google Maps
    final Uri appleMapsUri = Uri.parse("maps://?daddr=$lat,$lng");
    final Uri googleMapsUri = Uri.parse("https://www.google.com/maps/dir/?api=1&destination=$lat,$lng");
    
    try {
      // Intentar Apple Maps primero (nativo en iOS)
      if (await canLaunchUrl(appleMapsUri)) {
        await launchUrl(appleMapsUri, mode: LaunchMode.externalApplication);
        if (context.mounted) Navigator.pop(context);
      } 
      // Si no funciona, intentar Google Maps
      else if (await canLaunchUrl(googleMapsUri)) {
        await launchUrl(googleMapsUri, mode: LaunchMode.externalApplication);
        if (context.mounted) Navigator.pop(context);
      } else {
        debugPrint("❌ No se puede abrir ninguna app de mapas");
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("No se puede abrir la navegación GPS")),
          );
        }
      }
    } catch (e) {
      debugPrint("❌ Error al abrir navegación: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
        child: Container(
          padding: const EdgeInsets.all(24.0),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.85),
            border: Border(top: BorderSide(color: Colors.cyan.withOpacity(0.5), width: 2)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.location_on, color: Colors.cyan, size: 28),
                  const SizedBox(width: 12.0),
                  const Expanded(
                    child: Text(
                      "NAVEGACIÓN GPS - RECOGIDA",
                      style: TextStyle(color: Colors.cyan, fontWeight: FontWeight.bold, letterSpacing: 1.2, fontSize: 14),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20.0),
              Text(
                dishName.toUpperCase(),
                style: const TextStyle(color: Colors.white, fontSize: 20.0, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16.0),
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.cyan.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.0),
                  border: Border.all(color: Colors.cyan.withOpacity(0.3)),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.store, color: Colors.cyan, size: 20),
                        SizedBox(width: 8),
                        Text("Dark Kitchen OMNI-GÉNESIS", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text("📍 Santiago Centro, Chile", style: TextStyle(color: Colors.grey, fontSize: 14)),
                    SizedBox(height: 4),
                    Text("⏱️ Tiempo estimado: 12 min", style: TextStyle(color: Colors.grey, fontSize: 14)),
                    SizedBox(height: 4),
                    Text("🚗 Distancia: 3.2 km", style: TextStyle(color: Colors.grey, fontSize: 14)),
                  ],
                ),
              ),
              const SizedBox(height: 20.0),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.cyan,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                  ),
                  icon: const Icon(Icons.navigation, size: 24),
                  label: const Text("INICIAR NAVEGACIÓN GPS", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  onPressed: () => _openMapsNavigation(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
