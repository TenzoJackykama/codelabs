import 'package:flutter/material.dart';

import '../markers/neon_glow_marker.dart';

class DemoMapPage extends StatelessWidget {
  const DemoMapPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Sfondo che simula una mappa
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0xFF1a1a2e),
                const Color(0xFF16213e),
                const Color(0xFF0f3460),
              ],
            ),
          ),
          child: CustomPaint(
            painter: _FakeMapPainter(),
            size: Size.infinite,
          ),
        ),
        // Marker neon animato al centro
        const Center(
          child: NeonGlowMarker(size: 90),
        ),
        // Info overlay
        Positioned(
          left: 12,
          right: 12,
          bottom: 16,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF00E5FF).withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: const Color(0xFF00E5FF),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'DEMO: Marker neon animato',
                          style: TextStyle(
                            color: const Color(0xFF00E5FF),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Questo è il marker con effetto glow pulsante che funziona SENZA API key. Per vederlo su Google Maps vera, configura l\'API key nel manifest.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Coordinate simulate
        Positioned(
          top: 16,
          right: 16,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Text(
                '📍 45.4642°N, 9.1900°E',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FakeMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Disegna griglia stile mappa
    paint.color = Colors.white.withValues(alpha: 0.1);
    
    // Linee verticali
    for (double x = 0; x < size.width; x += 40) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }
    
    // Linee orizzontali
    for (double y = 0; y < size.height; y += 40) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }

    // Disegna alcune "strade" simulate
    paint.color = Colors.white.withValues(alpha: 0.2);
    paint.strokeWidth = 3;
    
    final path1 = Path()
      ..moveTo(0, size.height * 0.3)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.25,
        size.width,
        size.height * 0.35,
      );
    canvas.drawPath(path1, paint);

    final path2 = Path()
      ..moveTo(size.width * 0.4, 0)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.5,
        size.width * 0.5,
        size.height,
      );
    canvas.drawPath(path2, paint);

    // Punti interesse simulati
    paint.style = PaintingStyle.fill;
    paint.color = Colors.white.withValues(alpha: 0.15);
    
    canvas.drawCircle(Offset(size.width * 0.2, size.height * 0.7), 4, paint);
    canvas.drawCircle(Offset(size.width * 0.8, size.height * 0.2), 4, paint);
    canvas.drawCircle(Offset(size.width * 0.7, size.height * 0.8), 4, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

