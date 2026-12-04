import 'package:flutter_test/flutter_test.dart';
import 'package:pictotap/data/pictogram_data.dart';
import 'package:pictotap/models/pictogram.dart';

void main() {
  group('Pictogram', () {
    test('fromId parses category and name', () {
      final p = Pictogram.fromId('verbs:comer');
      expect(p.category, 'verbs');
      expect(p.name, 'comer');
      expect(p.id, 'verbs:comer');
    });

    test('fromId handles space icon', () {
      final p = Pictogram.fromId(spaceIcon);
      expect(p.isSpace, true);
      expect(p.displayName, ' ');
    });

    test('fromId handles unknown prefix gracefully', () {
      final p = Pictogram.fromId('emoji_smile');
      expect(p.category, '');
      expect(p.name, 'emoji_smile');
      expect(p.isAsset, false);
    });

    test('fromId splits on the first separator only', () {
      final p = Pictogram.fromId('a:b:c');
      expect(p.category, 'a');
      expect(p.name, 'b:c');
    });

    test('fromId keeps a leading separator in the name', () {
      final p = Pictogram.fromId(':x');
      expect(p.category, '');
      expect(p.name, ':x');
    });

    test('id round-trips through fromId', () {
      for (final id in ['verbs:comer', 'emoji_smile', ':x', spaceIcon]) {
        expect(Pictogram.fromId(id).id, id);
      }
    });

    test('space has the space id and no category', () {
      expect(Pictogram.space.id, spaceIcon);
      expect(Pictogram.space.category, '');
      expect(Pictogram.space.isSpace, true);
    });

    test('an empty id is not a space', () {
      expect(Pictogram.fromId('').isSpace, false);
    });

    test('every keyboard pictogram is an asset', () {
      for (final category in keyboardCategories) {
        for (final icon in category.icons) {
          expect(Pictogram.fromId(icon).isAsset, true, reason: icon);
        }
      }
    });

    test('isAsset is false for unknown categories', () {
      expect(Pictogram.fromId('unknown:thing').isAsset, false);
      expect(Pictogram.fromId('emoji').isAsset, false);
    });

    test('displayName strips prefix', () {
      expect(Pictogram.fromId('verbs:comer').displayName, 'comer');
      expect(Pictogram.fromId('descriptive:feliz').displayName, 'feliz');
    });

    test('assetPath builds correct path', () {
      expect(
        Pictogram.fromId('substantive:agua').assetPath,
        'assets/keyboard/substantive/agua.png',
      );
    });

    test('assetPath is null for non-asset', () {
      expect(Pictogram.fromId('emoji').assetPath, isNull);
      expect(Pictogram.space.assetPath, isNull);
    });

    test('equality by id', () {
      final a = Pictogram.fromId('verbs:comer');
      final b = Pictogram.fromId('verbs:comer');
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
    });

    test('space parses to a pictogram equal to the space constant', () {
      expect(Pictogram.fromId(spaceIcon), equals(Pictogram.space));
    });

    test('toString shows the id', () {
      expect(
          Pictogram.fromId('verbs:comer').toString(), 'Pictogram(verbs:comer)');
    });
  });
}
