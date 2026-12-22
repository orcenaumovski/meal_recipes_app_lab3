import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:meal_recipes_app/models/meal_category.dart';
import 'package:meal_recipes_app/models/meal_summary.dart';
import 'package:meal_recipes_app/models/recipe.dart';
import 'package:meal_recipes_app/services/meal_repository.dart';

class MealDbException implements Exception {
  const MealDbException(this.message);

  final String message;

  @override
  String toString() => message;
}

class MealDbService implements MealRepository {
  MealDbService({http.Client? client}) : _client = client ?? http.Client();

  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';
  static const Duration _requestTimeout = Duration(seconds: 20);

  final http.Client _client;

  @override
  Future<List<MealCategory>> getCategories() async {
    final Map<String, dynamic> data = await _get('/categories.php');
    final List<dynamic> categories =
        data['categories'] as List<dynamic>? ?? <dynamic>[];

    return categories
        .map(
          (dynamic item) => MealCategory.fromJson(item as Map<String, dynamic>),
        )
        .toList(growable: false);
  }

  @override
  Future<List<MealSummary>> getMealsByCategory(String category) async {
    final Map<String, dynamic> data = await _get(
      '/filter.php',
      queryParameters: <String, String>{'c': category},
    );
    return _parseMealSummaries(data);
  }

  @override
  Future<List<MealSummary>> searchMealsInCategory({
    required String query,
    required String category,
  }) async {
    final Map<String, dynamic> data = await _get(
      '/search.php',
      queryParameters: <String, String>{'s': query},
    );
    final String normalizedCategory = category.toLowerCase();

    return _parseMealSummaries(data)
        .where(
          (MealSummary meal) =>
              meal.category?.toLowerCase() == normalizedCategory,
        )
        .toList(growable: false);
  }

  @override
  Future<Recipe> getRecipe(String id) async {
    final Map<String, dynamic> data = await _get(
      '/lookup.php',
      queryParameters: <String, String>{'i': id},
    );
    return _parseSingleRecipe(data);
  }

  @override
  Future<Recipe> getRandomRecipe() async {
    final Map<String, dynamic> data = await _get('/random.php');
    return _parseSingleRecipe(data);
  }

  List<MealSummary> _parseMealSummaries(Map<String, dynamic> data) {
    final List<dynamic> meals = data['meals'] as List<dynamic>? ?? <dynamic>[];
    return meals
        .map(
          (dynamic item) => MealSummary.fromJson(item as Map<String, dynamic>),
        )
        .toList(growable: false);
  }

  Recipe _parseSingleRecipe(Map<String, dynamic> data) {
    final List<dynamic> meals = data['meals'] as List<dynamic>? ?? <dynamic>[];
    if (meals.isEmpty) {
      throw const MealDbException('Рецептот не е пронајден.');
    }
    return Recipe.fromJson(meals.first as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> _get(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    final Uri uri = Uri.parse('$_baseUrl$path')
        .replace(queryParameters: queryParameters);

    try {
      final http.Response response = await _client
          .get(uri)
          .timeout(_requestTimeout);

      if (response.statusCode != 200) {
        throw MealDbException('TheMealDB врати грешка ${response.statusCode}.');
      }

      final Object? decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const MealDbException('TheMealDB врати неочекуван одговор.');
      }
      return decoded;
    } on TimeoutException {
      throw const MealDbException(
        'Барањето траеше предолго. Проверете ја интернет конекцијата.',
      );
    } on http.ClientException {
      throw const MealDbException(
        'Не може да се воспостави врска со TheMealDB.',
      );
    } on FormatException {
      throw const MealDbException('Не може да се прочита одговорот од API-то.');
    }
  }

  @override
  void close() {
    _client.close();
  }
}
