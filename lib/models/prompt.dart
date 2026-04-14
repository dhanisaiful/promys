class Prompt {
  final String id;
  final String title;
  final String description;
  final String categoryId;
  final bool isNew;
  final bool isPopular;

  Prompt({
    required this.id,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.isNew,
    required this.isPopular,
  });

  factory Prompt.fromJson(Map<String, dynamic> json) {
    return Prompt(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      categoryId: json['category_id'],
      isNew: json['is_new'] ?? false,
      isPopular: json['is_popular'] ?? false,
    );
  }
}