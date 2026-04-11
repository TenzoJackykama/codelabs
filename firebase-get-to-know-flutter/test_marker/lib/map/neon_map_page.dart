import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../markers/neon_glow_marker.dart';
import 'marker_anchor.dart';

class NeonMapPage extends StatefulWidget {
  const NeonMapPage({super.key});

  @override
  State<NeonMapPage> createState() => _NeonMapPageState();
}

class _NeonMapPageState extends State<NeonMapPage> {
  static const LatLng _target = LatLng(45.4642, 9.19);
  static const double _markerSize = 90;
  static const Size _overlaySize = Size(_markerSize * 1.8, _markerSize * 1.8);

  GoogleMapController? _controller;
  Offset? _topLeft;

  Future<void> _updateOverlayPosition() async {
    final controller = _controller;
    if (controller == null) return;

    final screenCoordinate = await controller.getScreenCoordinate(_target);
    if (!mounted) return;

    final topLeft = MarkerAnchor.toTopLeft(
      screenCoordinate: screenCoordinate,
      overlaySize: _overlaySize,
      anchor: Alignment.center,
    );

    setState(() {
      _topLeft = topLeft;
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: const CameraPosition(target: _target, zoom: 15),
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
          onMapCreated: (controller) {
            _controller = controller;
            unawaited(_updateOverlayPosition());
          },
          onCameraMove: (_) {
            unawaited(_updateOverlayPosition());
          },
          onCameraIdle: _updateOverlayPosition,
        ),
        if (_topLeft != null)
          Positioned(
            left: _topLeft!.dx,
            top: _topLeft!.dy,
            child: const IgnorePointer(child: NeonGlowMarker(size: _markerSize)),
          ),
        Positioned(
          left: 12,
          right: 12,
          bottom: 16,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.58),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'Questo e un marker animato live sopra la mappa. Non e una PNG statica.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

