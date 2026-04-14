import 'prompt.dart';
import 'category.dart';

class HomeData {
  final List<Prompt> prompts;
  final List<Category> categories;
  final Map<String, List<String>> homeSections;

  HomeData({
    required this.prompts,
    required this.categories,
    required this.homeSections,
  });

  factory HomeData.fromJson(Map<String, dynamic> json) {
    return HomeData(
      prompts: (json['prompts'] as List)
          .map((e) => Prompt.fromJson(e))
          .toList(),
      categories: (json['categories'] as List)
          .map((e) => Category.fromJson(e))
          .toList(),
      homeSections: (json['home_sections'] as Map<String, dynamic>)
          .map((key, value) => MapEntry(
        key,
        List<String>.from(value),
      )),
    );
  }
}