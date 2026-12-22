import 'package:meal_recipes_app/models/ingredient.dart';

class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.instructions,
    required this.category,
    required this.area,
    required this.ingredients,
    this.youtubeUrl,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    final List<Ingredient> ingredients = <Ingredient>[];

    for (int index = 1; index <= 20; index++) {
      final String name = (json['strIngredient$index'] as String? ?? '').trim();
      final String measure = (json['strMeasure$index'] as String? ?? '').trim();

      if (name.isNotEmpty) {
        ingredients.add(Ingredient(name: name, measure: measure));
      }
    }

    final String youtube = (json['strYoutube'] as String? ?? '').trim();

    return Recipe(
      id: json['idMeal'] as String? ?? '',
      name: json['strMeal'] as String? ?? '',
      imageUrl: json['strMealThumb'] as String? ?? '',
      instructions: json['strInstructions'] as String? ?? '',
      category: json['strCategory'] as String? ?? '',
      area: json['strArea'] as String? ?? '',
      ingredients: ingredients,
      youtubeUrl: youtube.isEmpty ? null : youtube,
    );
  }

  final String id;
  final String name;
  final String imageUrl;
  final String instructions;
  final String category;
  final String area;
  final List<Ingredient> ingredients;
  final String? youtubeUrl;
}
