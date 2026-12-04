import 'package:flutter_test/flutter_test.dart';
import 'package:pictotap/data/pictogram_data.dart';
import 'package:pictotap/data/pictogram_recommendations.dart';
import 'package:pictotap/services/recommendation_service.dart';

void main() {
  const service = RecommendationService(
    defaults: ['some:hola', 'people:yo', 'verbs:querer', 'descriptive:si'],
    nextWords: {
      'people:yo': ['verbs:querer', 'verbs:ir', 'verbs:comer', 'verbs:jugar'],
      'some:adios': ['people:mama'],
      'some:gracias': [],
    },
    fallbacks: {
      'people': ['verbs:estar', 'verbs:ir', 'verbs:hacer'],
      'some': ['people:papa', 'people:mama'],
      'verbs': ['substantive:agua', 'substantive:pan'],
    },
    limit: 3,
  );

  group('RecommendationService', () {
    test('suggests the first defaults on an empty board', () {
      expect(
        service.suggest([]),
        ['some:hola', 'people:yo', 'verbs:querer'],
      );
    });

    test('treats a board of spaces as empty', () {
      expect(
        service.suggest([spaceIcon, spaceIcon]),
        ['some:hola', 'people:yo', 'verbs:querer'],
      );
    });

    test('follows the last icon before trailing spaces', () {
      expect(
        service.suggest(['some:adios', 'people:yo', spaceIcon]),
        ['verbs:querer', 'verbs:ir', 'verbs:comer'],
      );
    });

    test('skips next words already on the board', () {
      expect(
        service.suggest(['verbs:ir', 'people:yo']),
        ['verbs:querer', 'verbs:comer', 'verbs:jugar'],
      );
    });

    test('completes short next words with the category fallback', () {
      expect(
        service.suggest(['some:adios']),
        ['people:mama', 'people:papa'],
      );
    });

    test('uses the category fallback when next words are empty', () {
      expect(
        service.suggest(['some:gracias']),
        ['people:papa', 'people:mama'],
      );
    });

    test('uses the category fallback for icons without next words', () {
      expect(
        service.suggest(['people:mama', 'verbs:beber']),
        ['substantive:agua', 'substantive:pan'],
      );
    });

    test('falls back to unused defaults when nothing contextual is left', () {
      expect(
        service.suggest(
          ['people:yo', 'substantive:agua', 'substantive:pan', 'verbs:otro'],
        ),
        ['some:hola', 'verbs:querer', 'descriptive:si'],
      );
    });

    test('falls back to defaults for icons without a category', () {
      expect(
        service.suggest(['emoji']),
        ['some:hola', 'people:yo', 'verbs:querer'],
      );
    });

    test('defaults to the bundled data and its limit', () {
      const bundled = RecommendationService();
      expect(bundled.suggest([]), defaultSuggestions.take(6).toList());
      expect(bundled.suggest(['people:yo']), hasLength(6));
    });
  });
}
