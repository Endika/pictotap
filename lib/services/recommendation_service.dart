import 'package:pictotap/data/pictogram_data.dart';
import 'package:pictotap/data/pictogram_recommendations.dart';
import 'package:pictotap/models/pictogram.dart';

class RecommendationService {
  final List<String> defaults;
  final Map<String, List<String>> nextWords;
  final Map<String, List<String>> fallbacks;
  final int limit;

  const RecommendationService({
    this.defaults = defaultSuggestions,
    this.nextWords = nextWordSuggestions,
    this.fallbacks = categoryFallbacks,
    this.limit = maxRecommendationIcons,
  });

  List<String> suggest(List<String> selectedIconIds) {
    final onBoard = selectedIconIds.toSet();
    bool isNew(String icon) => !onBoard.contains(icon);

    final lastIcon =
        selectedIconIds.where((icon) => icon != spaceIcon).lastOrNull;
    final contextual = {
      ...?nextWords[lastIcon],
      if (lastIcon != null) ...?fallbacks[Pictogram.fromId(lastIcon).category],
    }.where(isNew);
    final picks = contextual.isNotEmpty ? contextual : defaults.where(isNew);
    return picks.take(limit).toList();
  }
}
