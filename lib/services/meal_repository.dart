import 'package:meal_recipes_app/models/meal_category.dart';
import 'package:meal_recipes_app/models/meal_summary.dart';
import 'package:meal_recipes_app/models/recipe.dart';

abstract class MealRepository {
  Future<List<MealCategory>> getCategories();

  Future<List<MealSummary>> getMealsByCategory(String category);

  Future<List<MealSummary>> searchMealsInCategory({
    required String query,
    required String category,
  });

  Future<Recipe> getRecipe(String id);

  Future<Recipe> getRandomRecipe();

  void close();
}
