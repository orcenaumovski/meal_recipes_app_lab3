class MealSummary {
  const MealSummary({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.category,
  });

  factory MealSummary.fromJson(Map<String, dynamic> json) {
    return MealSummary(
      id: json['idMeal'] as String? ?? '',
      name: json['strMeal'] as String? ?? '',
      imageUrl: json['strMealThumb'] as String? ?? '',
      category: json['strCategory'] as String?,
    );
  }

  factory MealSummary.fromStorageJson(Map<String, dynamic> json) {
    return MealSummary(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      category: json['category'] as String?,
    );
  }

  final String id;
  final String name;
  final String imageUrl;
  final String? category;

  MealSummary copyWith({String? category}) {
    return MealSummary(
      id: id,
      name: name,
      imageUrl: imageUrl,
      category: category ?? this.category,
    );
  }

  Map<String, dynamic> toStorageJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'imageUrl': imageUrl,
      'category': category,
    };
  }
}
