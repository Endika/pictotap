import 'dart:math' as math;
import 'dart:typed_data';

/// Crops the centred square of an RGBA image and scales it to [size]×[size]
/// with nearest-neighbour sampling.
Uint8List cropCenterSquare(Uint8List rgba, int width, int height, int size) {
  final side = math.min(width, height);
  final left = (width - side) ~/ 2;
  final top = (height - side) ~/ 2;

  final out = Uint8List(size * size * 4);
  for (var y = 0; y < size; y++) {
    final sy = top + y * side ~/ size;
    for (var x = 0; x < size; x++) {
      final sx = left + x * side ~/ size;
      final from = (sy * width + sx) * 4;
      out.setRange((y * size + x) * 4, (y * size + x + 1) * 4, rgba, from);
    }
  }
  return out;
}
