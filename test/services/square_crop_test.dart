import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pictotap/services/square_crop.dart';

/// One RGBA pixel per value, every channel set to that value.
Uint8List image(List<int> values) => Uint8List.fromList([
      for (final v in values) ...[v, v, v, v]
    ]);

List<int> values(Uint8List rgba) => [
      for (var i = 0; i < rgba.length; i += 4) rgba[i],
    ];

void main() {
  test('keeps every channel of each pixel', () {
    final rgba = Uint8List.fromList([1, 2, 3, 4]);
    expect(cropCenterSquare(rgba, 1, 1, 1), [1, 2, 3, 4]);
  });

  test('crops the centre of a wide image', () {
    final wide = image([
      1, 2, 3, 4, //
      5, 6, 7, 8,
    ]);
    expect(values(cropCenterSquare(wide, 4, 2, 2)), [2, 3, 6, 7]);
  });

  test('crops the centre of a tall image', () {
    final tall = image([
      1, 2, //
      3, 4,
      5, 6,
      7, 8,
    ]);
    expect(values(cropCenterSquare(tall, 2, 4, 2)), [3, 4, 5, 6]);
  });

  test('scales up by repeating the nearest pixel', () {
    final square = image([
      1, 2, //
      3, 4,
    ]);
    expect(values(cropCenterSquare(square, 2, 2, 4)), [
      1, 1, 2, 2, //
      1, 1, 2, 2,
      3, 3, 4, 4,
      3, 3, 4, 4,
    ]);
  });

  test('scales down by sampling the top-left of each block', () {
    final square = image([
      1, 2, 3, //
      4, 5, 6,
      7, 8, 9,
    ]);
    expect(values(cropCenterSquare(square, 3, 3, 2)), [1, 2, 4, 5]);
  });
}
