import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../markers/neon_glow_marker.dart';

/// Mappa stile videogioco con zone colorate customizzabili
class GamingMapPage extends StatefulWidget {
  const GamingMapPage({super.key});

  @override
  State<GamingMapPage> createState() => _GamingMapPageState();
}

class _GamingMapPageState extends State<GamingMapPage> {
  final MapController _mapController = MapController();
  
  // Coordinate Milano centro
  static const LatLng _center = LatLng(45.4642, 9.1900);
  
  // Zone personalizzate stile gaming
  final List<GameZone> _zones = [
    GameZone(
      name: 'Zona Rossa',
      color: Colors.red.withOpacity(0.3),
      borderColor: Colors.red,
      points: [
        const LatLng(45.4700, 9.1850),
        const LatLng(45.4750, 9.1950),
        const LatLng(45.4700, 9.2050),
        const LatLng(45.4650, 9.1950),
      ],
      icon: Icons.dangerous,
    ),
    GameZone(
      name: 'Zona Blu',
      color: Colors.blue.withOpacity(0.3),
      borderColor: Colors.blue,
      points: [
        const LatLng(45.4580, 9.1800),
        const LatLng(45.4620, 9.1800),
        const LatLng(45.4620, 9.1900),
        const LatLng(45.4580, 9.1900),
      ],
      icon: Icons.shield,
    ),
    GameZone(
      name: 'Zona Verde (Safe)',
      color: Colors.green.withOpacity(0.25),
      borderColor: Colors.green,
      points: [
        const LatLng(45.4600, 9.1950),
        const LatLng(45.4650, 9.1950),
        const LatLng(45.4650, 9.2050),
        const LatLng(45.4600, 9.2050),
      ],
      icon: Icons.health_and_safety,
    ),
    GameZone(
      name: 'Zona Gialla (Warning)',
      color: Colors.amber.withOpacity(0.3),
      borderColor: Colors.amber,
      points: [
        const LatLng(45.4550, 9.1950),
        const LatLng(45.4580, 9.2000),
        const LatLng(45.4550, 9.2050),
        const LatLng(45.4520, 9.2000),
      ],
      icon: Icons.warning,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _center,
            initialZoom: 14.0,
            minZoom: 12.0,
            maxZoom: 18.0,
          ),
          children: [
            // Tile layer DARK STYLE - perfetto per gaming
            TileLayer(
              urlTemplate: 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
              subdomains: const ['a', 'b', 'c', 'd'],
              userAgentPackageName: 'com.example.test_marker',
              maxZoom: 19,
              // Alternative tile servers se questo non funziona:
              // Normale: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'
              // Satellite: 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}'
            ),
            
            // Layer zone colorate (poligoni)
            PolygonLayer(
              polygons: _zones.map((zone) {
                return Polygon(
                  points: zone.points,
                  color: zone.color,
                  borderColor: zone.borderColor,
                  borderStrokeWidth: 3,
                  isFilled: true,
                );
              }).toList(),
            ),
            
            // Layer cerchi pulsanti (punti interesse)
            CircleLayer(
              circles: [
                CircleMarker(
                  point: const LatLng(45.4670, 9.1880),
                  color: Colors.purple.withOpacity(0.5),
                  borderColor: Colors.purple,
                  borderStrokeWidth: 2,
                  radius: 30,
                ),
                CircleMarker(
                  point: const LatLng(45.4610, 9.1990),
                  color: Colors.cyan.withOpacity(0.5),
                  borderColor: Colors.cyan,
                  borderStrokeWidth: 2,
                  radius: 25,
                ),
              ],
            ),
          ],
        ),
        
        // Marker neon animato al centro (posizione player)
        Center(
          child: Transform.translate(
            offset: const Offset(0, -45), // Compensa per l'altezza marker
            child: const NeonGlowMarker(size: 70),
          ),
        ),
        
        // HUD stile gaming - Legend
        Positioned(
          top: 16,
          left: 16,
          child: _buildGameLegend(),
        ),
        
        // HUD - Info zona corrente
        Positioned(
          bottom: 16,
          left: 16,
          right: 16,
          child: _buildCurrentZoneInfo(),
        ),
      ],
    );
  }

  Widget _buildGameLegend() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.75),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF00E5FF).withOpacity(0.5),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.map,
                color: const Color(0xFF00E5FF),
                size: 18,
              ),
              const SizedBox(width: 8),
              const Text(
                'ZONE MAP',
                style: TextStyle(
                  color: Color(0xFF00E5FF),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ..._zones.map((zone) => Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(zone.icon, color: zone.borderColor, size: 16),
                    const SizedBox(width: 6),
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: zone.color,
                        border: Border.all(color: zone.borderColor, width: 1),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      zone.name,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildCurrentZoneInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF00E5FF).withOpacity(0.4),
          width: 2,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(
                Icons.my_location,
                color: Color(0xFF00E5FF),
                size: 20,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'PLAYER POSITION',
                  style: TextStyle(
                    color: Color(0xFF00E5FF),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.green),
                ),
                child: const Text(
                  'ONLINE',
                  style: TextStyle(
                    color: Colors.green,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Usa flutter_map per customizzazione completa: aggiungi layer, poligoni, cerchi, linee, immagini custom. Perfetto per mappe stile videogioco!',
            style: TextStyle(fontSize: 12, color: Colors.white70),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Modello zona gaming
class GameZone {
  final String name;
  final Color color;
  final Color borderColor;
  final List<LatLng> points;
  final IconData icon;

  GameZone({
    required this.name,
    required this.color,
    required this.borderColor,
    required this.points,
    required this.icon,
  });
}

