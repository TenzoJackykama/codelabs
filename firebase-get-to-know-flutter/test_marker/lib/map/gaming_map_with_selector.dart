import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../markers/neon_glow_marker.dart';

/// Mappa con selector stile per testare diversi tile servers
class GamingMapWithStyleSelector extends StatefulWidget {
  const GamingMapWithStyleSelector({super.key});

  @override
  State<GamingMapWithStyleSelector> createState() => _GamingMapWithStyleSelectorState();
}

class _GamingMapWithStyleSelectorState extends State<GamingMapWithStyleSelector> {
  final MapController _mapController = MapController();
  static const LatLng _center = LatLng(45.4642, 9.1900);
  
  int _selectedStyleIndex = 0;
  
  // DIVERSI TILE SERVERS - prova fino a trovare quello che funziona!
  final List<MapStyle> _mapStyles = [
    MapStyle(
      name: 'Dark Gaming',
      url: 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
      subdomains: ['a', 'b', 'c', 'd'],
      attribution: 'CartoDB Dark',
    ),
    MapStyle(
      name: 'OpenStreetMap',
      url: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      subdomains: [],
      attribution: 'OpenStreetMap',
    ),
    MapStyle(
      name: 'Light (Positron)',
      url: 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
      subdomains: ['a', 'b', 'c', 'd'],
      attribution: 'CartoDB Light',
    ),
    MapStyle(
      name: 'Satellite',
      url: 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
      subdomains: [],
      attribution: 'Esri Satellite',
    ),
    MapStyle(
      name: 'Wikimedia',
      url: 'https://maps.wikimedia.org/osm-intl/{z}/{x}/{y}.png',
      subdomains: [],
      attribution: 'Wikimedia',
    ),
  ];
  
  // Zone gaming
  final List<GameZone> _zones = [
    GameZone(
      name: 'Zona Rossa',
      color: Colors.red.withValues(alpha: 0.3),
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
      color: Colors.blue.withValues(alpha: 0.3),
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
      name: 'Zona Verde',
      color: Colors.green.withValues(alpha: 0.25),
      borderColor: Colors.green,
      points: [
        const LatLng(45.4600, 9.1950),
        const LatLng(45.4650, 9.1950),
        const LatLng(45.4650, 9.2050),
        const LatLng(45.4600, 9.2050),
      ],
      icon: Icons.health_and_safety,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final currentStyle = _mapStyles[_selectedStyleIndex];
    
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _center,
            initialZoom: 14.0,
            minZoom: 10.0,
            maxZoom: 18.0,
          ),
          children: [
            TileLayer(
              urlTemplate: currentStyle.url,
              subdomains: currentStyle.subdomains,
              userAgentPackageName: 'com.example.test_marker',
              maxZoom: 19,
            ),
            
            PolygonLayer(
              polygons: _zones.map((zone) {
                return Polygon(
                  points: zone.points,
                  color: zone.color,
                  borderColor: zone.borderColor,
                  borderStrokeWidth: 3,
                );
              }).toList(),
            ),
            
            CircleLayer(
              circles: [
                CircleMarker(
                  point: const LatLng(45.4670, 9.1880),
                  color: Colors.purple.withValues(alpha: 0.5),
                  borderColor: Colors.purple,
                  borderStrokeWidth: 2,
                  radius: 30,
                ),
                CircleMarker(
                  point: const LatLng(45.4610, 9.1990),
                  color: Colors.cyan.withValues(alpha: 0.5),
                  borderColor: Colors.cyan,
                  borderStrokeWidth: 2,
                  radius: 25,
                ),
              ],
            ),
          ],
        ),
        
        Center(
          child: Transform.translate(
            offset: const Offset(0, -45),
            child: const NeonGlowMarker(size: 70),
          ),
        ),
        
        // Selector stile mappa
        Positioned(
          top: 16,
          right: 16,
          child: _buildStyleSelector(),
        ),
        
        // Legend
        Positioned(
          top: 16,
          left: 16,
          child: _buildGameLegend(),
        ),
        
        // Info
        Positioned(
          bottom: 16,
          left: 16,
          right: 16,
          child: _buildInfo(currentStyle),
        ),
      ],
    );
  }

  Widget _buildStyleSelector() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF00E5FF).withValues(alpha: 0.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'STILE MAPPA',
            style: TextStyle(
              color: Color(0xFF00E5FF),
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ..._mapStyles.asMap().entries.map((entry) {
            final index = entry.key;
            final style = entry.value;
            final isSelected = index == _selectedStyleIndex;
            
            return InkWell(
              onTap: () {
                setState(() {
                  _selectedStyleIndex = index;
                });
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 4),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected 
                      ? const Color(0xFF00E5FF).withValues(alpha: 0.2)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: isSelected 
                        ? const Color(0xFF00E5FF)
                        : Colors.white.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                      color: isSelected ? const Color(0xFF00E5FF) : Colors.white70,
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      style.name,
                      style: TextStyle(
                        color: isSelected ? const Color(0xFF00E5FF) : Colors.white70,
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildGameLegend() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF00E5FF).withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'ZONE',
            style: TextStyle(
              color: Color(0xFF00E5FF),
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),
          ..._zones.map((zone) => Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(zone.icon, color: zone.borderColor, size: 14),
                    const SizedBox(width: 4),
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: zone.color,
                        border: Border.all(color: zone.borderColor),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      zone.name,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildInfo(MapStyle currentStyle) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF00E5FF).withValues(alpha: 0.4)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.layers, color: Color(0xFF00E5FF), size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Stile: ${currentStyle.name}',
                  style: const TextStyle(
                    color: Color(0xFF00E5FF),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Se vedi quadretti, prova un altro stile! Alcuni server possono essere lenti o bloccati.',
            style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.7)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class MapStyle {
  final String name;
  final String url;
  final List<String> subdomains;
  final String attribution;

  MapStyle({
    required this.name,
    required this.url,
    required this.subdomains,
    required this.attribution,
  });
}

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

