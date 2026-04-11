import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

class MarkerBitmapConverter {
  const MarkerBitmapConverter._();

  static Future<Uint8List> fromRepaintBoundary(
    GlobalKey boundaryKey, {
    double pixelRatio = 3,
  }) async {
    final context = boundaryKey.currentContext;
    if (context == null) {
      throw StateError('RepaintBoundary non disponibile nel tree.');
    }

    final renderObject = context.findRenderObject();
    if (renderObject is! RenderRepaintBoundary) {
      throw StateError('La key deve puntare a un RepaintBoundary.');
    }

    // Ensure at least one frame is rendered before grabbing pixels.
    if (renderObject.debugNeedsPaint) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }

    final ui.Image image = await renderObject.toImage(pixelRatio: pixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw StateError('Conversione marker in PNG fallita.');
    }

    return byteData.buffer.asUint8List();
  }
}

