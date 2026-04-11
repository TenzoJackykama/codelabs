import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'markers/marker_bitmap_converter.dart';
import 'markers/neon_glow_marker.dart';

class MarkerPreviewPage extends StatefulWidget {
  const MarkerPreviewPage({super.key});

  @override
  State<MarkerPreviewPage> createState() => _MarkerPreviewPageState();
}

class _MarkerPreviewPageState extends State<MarkerPreviewPage> {
  final GlobalKey _markerKey = GlobalKey();
  Uint8List? _lastBytes;

  Future<void> _generateMarkerBytes() async {
    final bytes = await MarkerBitmapConverter.fromRepaintBoundary(
      _markerKey,
      pixelRatio: 3,
    );

    if (!mounted) return;

    setState(() {
      _lastBytes = bytes;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('PNG generata: ${bytes.length} bytes')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Questo e il marker animato originale. Non e stato cancellato.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            RepaintBoundary(
              key: _markerKey,
              child: const NeonGlowMarker(size: 110),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _generateMarkerBytes,
              icon: const Icon(Icons.download_rounded),
              label: const Text('Genera PNG (opzionale)'),
            ),
            const SizedBox(height: 16),
            if (_lastBytes != null) ...[
              Text('Preview PNG: ${_lastBytes!.length} bytes'),
              const SizedBox(height: 10),
              Image.memory(_lastBytes!, width: 56, height: 56),
            ],
          ],
        ),
      ),
    );
  }
}

