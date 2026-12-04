import 'package:flutter_test/flutter_test.dart';
import 'package:pictotap/data/pictogram_data.dart';
import 'package:pictotap/data/pictogram_recommendations.dart';

void main() {
  test('recommendation data references only keyboard pictograms', () {
    final keyboardIcons = {
      for (final category in keyboardCategories) ...category.icons,
    };
    final referenced = {
      ...defaultSuggestions,
      ...nextWordSuggestions.keys,
      for (final next in nextWordSuggestions.values) ...next,
      for (final fallback in categoryFallbacks.values) ...fallback,
    };

    expect(referenced.difference(keyboardIcons), isEmpty);
  });

  test('every keyboard category has a fallback', () {
    final categories = {
      for (final category in keyboardCategories)
        category.icons.first.split(':').first,
    };

    expect(categoryFallbacks.keys.toSet(), categories);
  });
}
