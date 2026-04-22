import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:test_marker/markers/marker_bitmap_converter.dart';
import 'package:test_marker/markers/neon_glow_marker.dart';

void main() {
  testWidgets('MarkerBitmapConverter returns PNG bytes', (
    WidgetTester tester,
  ) async {
    final markerKey = GlobalKey();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: RepaintBoundary(
              key: markerKey,
              child: const NeonGlowMarker(size: 96),
            ),
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 100));

    final bytes = await MarkerBitmapConverter.fromRepaintBoundary(
      markerKey,
      pixelRatio: 2,
    );

    expect(bytes.length, greaterThan(100));
    expect(bytes[0], 0x89);
    expect(bytes[1], 0x50);
    expect(bytes[2], 0x4E);
    expect(bytes[3], 0x47);
  });
}

