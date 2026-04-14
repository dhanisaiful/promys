import '../models/home_data.dart';
import '../models/prompt.dart';

List<Prompt> getPromptsBySection(
    HomeData data,
    String section,
    ) {
  final ids = data.homeSections[section] ?? [];

  return data.prompts
      .where((p) => ids.contains(p.id))
      .toList();
}

Map<String, int> buildCategoryCountMap(List<Prompt> prompts) {
  final map = <String, int>{};

  for (var p in prompts) {
    map[p.categoryId] = (map[p.categoryId] ?? 0) + 1;
  }

  return map;
}