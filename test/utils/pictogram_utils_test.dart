import 'package:flutter_test/flutter_test.dart';
import 'package:pictotap/data/pictogram_data.dart';
import 'package:pictotap/utils/pictogram_utils.dart';

void main() {
  group('displayNameForIcon', () {
    test('returns space for spaceIcon', () {
      expect(displayNameForIcon(spaceIcon), ' ');
    });

    test('strips known prefix and returns name', () {
      expect(displayNameForIcon('descriptive:feliz'), 'feliz');
      expect(displayNameForIcon('verbs:comer'), 'comer');
    });

    test('returns unchanged for unknown prefix', () {
      expect(displayNameForIcon('emoji_smile'), 'emoji_smile');
    });
  });

  group('assetPathForIcon', () {
    test('builds correct asset path', () {
      expect(
        assetPathForIcon('substantive:agua'),
        'assets/keyboard/substantive/agua.png',
      );
    });

    test('returns null for non-asset icon', () {
      expect(assetPathForIcon(spaceIcon), isNull);
    });
  });
}
