class MealCategory {
  const MealCategory({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.description,
  });

  factory MealCategory.fromJson(Map<String, dynamic> json) {
    return MealCategory(
      id: json['idCategory'] as String? ?? '',
      name: json['strCategory'] as String? ?? '',
      imageUrl: json['strCategoryThumb'] as String? ?? '',
      description: json['strCategoryDescription'] as String? ?? '',
    );
  }

  final String id;
  final String name;
  final String imageUrl;
  final String description;
}
