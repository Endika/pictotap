import 'package:pictotap/models/board.dart';
import 'package:pictotap/models/pictogram.dart';

/// Board edits as the screen animates them: an added pictogram stays marked
/// until its entry animation settles, and a removal only takes effect once
/// its exit animation ends.
class BoardEditor {
  final Board board;
  bool isKeyboardVisible = false;
  int? addingIndex;
  int? removingIndex;

  BoardEditor(this.board);

  void toggleKeyboard() => isKeyboardVisible = !isKeyboardVisible;

  /// Returns the index of the added pictogram, or null when the board is full.
  int? add(String iconId) {
    if (board.isFull) return null;
    final index = board.length;
    board.add(Pictogram.fromId(iconId));
    addingIndex = index;
    return index;
  }

  void settleAdd(int index) {
    if (addingIndex == index) addingIndex = null;
  }

  /// Whether the limit banner should follow an add that left [board] full.
  bool get shouldWarnLimit => isKeyboardVisible && board.isFull;

  /// Returns the index whose exit animation starts, or null when there is
  /// nothing to remove or a removal is still running.
  int? startRemove() {
    if (board.isEmpty || removingIndex != null) return null;
    addingIndex = null;
    return removingIndex = board.length - 1;
  }

  void finishRemove(int index) {
    if (removingIndex != index) return;
    board.removeLast();
    removingIndex = null;
  }
}
