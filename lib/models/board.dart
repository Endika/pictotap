import 'package:flutter/foundation.dart';
import 'package:pictotap/data/pictogram_data.dart';
import 'package:pictotap/models/pictogram.dart';

class Board extends ChangeNotifier {
  final List<Pictogram> _icons = [];
  final int maxIcons;

  Board({this.maxIcons = defaultBoardMaxIcons});

  List<Pictogram> get icons => List.unmodifiable(_icons);
  int get length => _icons.length;
  bool get isEmpty => _icons.isEmpty;
  bool get isFull => _icons.length >= maxIcons;

  List<String> get iconIds => _icons.map((p) => p.id).toList();

  String get shareText => _icons.map((p) => p.displayName).join(' ');

  void add(Pictogram pictogram) {
    if (isFull) return;
    _icons.add(pictogram);
    notifyListeners();
  }

  void addSpace() => add(Pictogram.space);

  Pictogram? removeLast() {
    if (_icons.isEmpty) return null;
    final removed = _icons.removeLast();
    notifyListeners();
    return removed;
  }
}
