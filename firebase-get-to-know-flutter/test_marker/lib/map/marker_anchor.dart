import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MarkerAnchor {
  const MarkerAnchor._();

  static Offset toTopLeft({
    required ScreenCoordinate screenCoordinate,
    required Size overlaySize,
    Alignment anchor = Alignment.bottomCenter,
  }) {
    final anchorX = (anchor.x + 1) / 2;
    final anchorY = (anchor.y + 1) / 2;

    return Offset(
      screenCoordinate.x.toDouble() - (overlaySize.width * anchorX),
      screenCoordinate.y.toDouble() - (overlaySize.height * anchorY),
    );
  }
}

