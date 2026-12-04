import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:pictotap/services/image_saver.dart';
import 'package:pictotap/services/square_crop.dart';

class BoardShareService {
  static const int _outputSize = 1080;

  const BoardShareService();

  Future<void> share(
    RenderRepaintBoundary boundary,
    String shareText,
  ) async {
    final pngBytes = await _capture(boundary);
    final fileName =
        'pictotap-board-${DateTime.now().millisecondsSinceEpoch}.png';
    await saveAndShareImage(pngBytes, fileName, shareText);
  }

  Future<Uint8List> _capture(RenderRepaintBoundary boundary) async {
    const int out = _outputSize;
    final bSize = boundary.size;
    final pixelRatio = out / math.min(bSize.width, bSize.height);
    final rawImage = await boundary.toImage(pixelRatio: pixelRatio);

    final rawBytes = await rawImage.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    if (rawBytes == null) throw StateError('Failed to capture board pixels');
    final outPixels = cropCenterSquare(
      rawBytes.buffer.asUint8List(),
      rawImage.width,
      rawImage.height,
      out,
    );

    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      outPixels,
      out,
      out,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );
    final outputImage = await completer.future;
    final pngData =
        await outputImage.toByteData(format: ui.ImageByteFormat.png);
    if (pngData == null) throw StateError('Failed to encode PNG');
    return pngData.buffer.asUint8List();
  }
}
