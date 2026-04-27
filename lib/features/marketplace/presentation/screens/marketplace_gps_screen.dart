// =============================================================================
// OMNI-GÉNESIS 37 — MarketplaceGpsScreen
// CAPA 3: MARKETPLACE GEOLOCALIZADO
//
// Radar Físico + Motor Ad-Tech + Válvula de Escape
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/widgets/glass_back_button.dart';
import '../widgets/ad_tech_carousel.dart';

class MarketplaceGpsScreen extends StatefulWidget {
  const MarketplaceGpsScreen({super.key});

  @override
  State<MarketplaceGpsScreen> createState() => _MarketplaceGpsScreenState();
}

class _MarketplaceGpsScreenState extends State<MarketplaceGpsScreen> {
  late GoogleMapController mapController;
  
  // Coordenadas tácticas iniciales (Santiago, Chile)
  final LatLng _center = const LatLng(-33.4569, -70.6483); 

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
    // INYECCIÓN DE DARK MODE METABÓLICO
    String darkMapStyle = '''
    [
      {"elementType": "geometry", "stylers": [{"color": "#212121"}]},
      {"elementType": "labels.icon", "stylers": [{"visibility": "off"}]},
      {"elementType": "labels.text.fill", "stylers": [{"color": "#757575"}]},
      {"elementType": "labels.text.stroke", "stylers": [{"color": "#212121"}]},
      {"featureType": "administrative", "elementType": "geometry", "stylers": [{"color": "#757575"}]},
      {"featureType": "administrative.country", "elementType": "labels.text.fill", "stylers": [{"color": "#9e9e9e"}]},
      {"featureType": "administrative.land_parcel", "stylers": [{"visibility": "off"}]},
      {"featureType": "administrative.locality", "elementType": "labels.text.fill", "stylers": [{"color": "#bdbdbd"}]},
      {"featureType": "poi", "elementType": "labels.text.fill", "stylers": [{"color": "#757575"}]},
      {"featureType": "poi.park", "elementType": "geometry", "stylers": [{"color": "#181818"}]},
      {"featureType": "poi.park", "elementType": "labels.text.fill", "stylers": [{"color": "#616161"}]},
      {"featureType": "poi.park", "elementType": "labels.text.stroke", "stylers": [{"color": "#1b1b1b"}]},
      {"featureType": "road", "elementType": "geometry.fill", "stylers": [{"color": "#2c2c2c"}]},
      {"featureType": "road", "elementType": "labels.text.fill", "stylers": [{"color": "#8a8a8a"}]},
      {"featureType": "road.arterial", "elementType": "geometry", "stylers": [{"color": "#373737"}]},
      {"featureType": "road.highway", "elementType": "geometry", "stylers": [{"color": "#3c3c3c"}]},
      {"featureType": "road.highway.controlled_access", "elementType": "geometry", "stylers": [{"color": "#4e4e4e"}]},
      {"featureType": "road.local", "elementType": "labels.text.fill", "stylers": [{"color": "#616161"}]},
      {"featureType": "transit", "elementType": "labels.text.fill", "stylers": [{"color": "#757575"}]},
      {"featureType": "water", "elementType": "geometry", "stylers": [{"color": "#000000"}]},
      {"featureType": "water", "elementType": "labels.text.fill", "stylers": [{"color": "#3d3d3d"}]}
    ]
    ''';
    mapController.setMapStyle(darkMapStyle);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Z-INDEX 0: Radar Físico (Google Maps)
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              target: _center,
              zoom: 14.0,
            ),
            myLocationEnabled: true, // Requiere los permisos en Info.plist
            myLocationButtonEnabled: false,
            compassEnabled: false,
            mapToolbarEnabled: false,
            zoomControlsEnabled: false,
          ),
          
          // Z-INDEX 1: Válvula de Escape (Back Button)
          const GlassBackButton(),
          
          // Z-INDEX 2: Motor de Sugerencia Metabólica
          AdTechCarousel(),
        ],
      ),
    );
  }
}
