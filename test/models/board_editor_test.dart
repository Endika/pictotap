import 'package:flutter_test/flutter_test.dart';
import 'package:pictotap/models/board.dart';
import 'package:pictotap/models/board_editor.dart';

void main() {
  late Board board;
  late BoardEditor editor;

  setUp(() {
    board = Board(maxIcons: 2);
    editor = BoardEditor(board);
  });

  tearDown(() => board.dispose());

  group('keyboard', () {
    test('starts hidden and toggles', () {
      expect(editor.isKeyboardVisible, false);
      editor.toggleKeyboard();
      expect(editor.isKeyboardVisible, true);
      editor.toggleKeyboard();
      expect(editor.isKeyboardVisible, false);
    });
  });

  group('add', () {
    test('adds the pictogram and marks its index as adding', () {
      expect(editor.add('people:yo'), 0);
      expect(editor.add('verbs:querer'), 1);
      expect(board.iconIds, ['people:yo', 'verbs:querer']);
      expect(editor.addingIndex, 1);
    });

    test('refuses a full board', () {
      editor.add('people:yo');
      editor.add('verbs:querer');
      expect(editor.add('verbs:ir'), isNull);
      expect(board.iconIds, ['people:yo', 'verbs:querer']);
      expect(editor.addingIndex, 1);
    });

    test('settling clears only the latest add', () {
      editor.add('people:yo');
      editor.add('verbs:querer');
      editor.settleAdd(0);
      expect(editor.addingIndex, 1);
      editor.settleAdd(1);
      expect(editor.addingIndex, isNull);
    });
  });

  group('limit warning', () {
    test('warns once the board is full and the keyboard is open', () {
      editor.toggleKeyboard();
      editor.add('people:yo');
      expect(editor.shouldWarnLimit, false);
      editor.add('verbs:querer');
      expect(editor.shouldWarnLimit, true);
    });

    test('stays quiet with the keyboard closed', () {
      editor.add('people:yo');
      editor.add('verbs:querer');
      expect(editor.shouldWarnLimit, false);
    });
  });

  group('remove', () {
    test('does nothing on an empty board', () {
      expect(editor.startRemove(), isNull);
      expect(editor.removingIndex, isNull);
    });

    test('marks the last pictogram and stops the add animation', () {
      editor.add('people:yo');
      editor.add('verbs:querer');
      expect(editor.startRemove(), 1);
      expect(editor.removingIndex, 1);
      expect(editor.addingIndex, isNull);
      expect(board.length, 2);
    });

    test('ignores a second removal while one is running', () {
      editor.add('people:yo');
      editor.add('verbs:querer');
      editor.startRemove();
      expect(editor.startRemove(), isNull);
      expect(editor.removingIndex, 1);
    });

    test('finishing removes the pictogram and frees the next removal', () {
      editor.add('people:yo');
      editor.add('verbs:querer');
      editor.finishRemove(editor.startRemove()!);
      expect(board.iconIds, ['people:yo']);
      expect(editor.removingIndex, isNull);
      expect(editor.startRemove(), 0);
    });

    test('a stale finish leaves the board alone', () {
      editor.add('people:yo');
      editor.add('verbs:querer');
      editor.startRemove();
      editor.finishRemove(0);
      expect(board.length, 2);
      expect(editor.removingIndex, 1);
    });
  });
}
