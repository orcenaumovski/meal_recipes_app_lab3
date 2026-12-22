import 'dart:convert';

import 'package:meal_recipes_app/models/meal_summary.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesController extends ChangeNotifier {
  FavoritesController({
    SharedPreferencesAsync? preferences,
    this.persistChanges = true,
  }) : _preferences =
           preferences ?? (persistChanges ? SharedPreferencesAsync() : null);

  static const String _storageKey = 'favorite_recipes';

  final SharedPreferencesAsync? _preferences;
  final bool persistChanges;
  final Map<String, MealSummary> _favorites = <String, MealSummary>{};

  List<MealSummary> get meals {
    final List<MealSummary> result = _favorites.values.toList(growable: false);
    result.sort(
      (MealSummary first, MealSummary second) =>
          first.name.toLowerCase().compareTo(second.name.toLowerCase()),
    );
    return result;
  }

  int get count => _favorites.length;

  bool contains(String mealId) => _favorites.containsKey(mealId);

  Future<void> load() async {
    if (!persistChanges) {
      return;
    }

    final List<String> saved =
        await _preferences!.getStringList(_storageKey) ?? <String>[];
    _favorites.clear();

    for (final String encodedMeal in saved) {
      try {
        final Object? decoded = jsonDecode(encodedMeal);
        if (decoded is Map<String, dynamic>) {
          final MealSummary meal = MealSummary.fromStorageJson(decoded);
          if (meal.id.isNotEmpty) {
            _favorites[meal.id] = meal;
          }
        }
      } on FormatException {
        // Ignore a damaged saved item and keep loading the remaining favorites.
      }
    }

    notifyListeners();
  }

  Future<void> toggle(MealSummary meal) async {
    if (_favorites.containsKey(meal.id)) {
      _favorites.remove(meal.id);
    } else {
      _favorites[meal.id] = meal;
    }

    notifyListeners();
    await _save();
  }

  Future<void> remove(String mealId) async {
    if (_favorites.remove(mealId) == null) {
      return;
    }

    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    if (!persistChanges) {
      return;
    }

    final List<String> encodedMeals = _favorites.values
        .map((MealSummary meal) => jsonEncode(meal.toStorageJson()))
        .toList(growable: false);
    await _preferences!.setStringList(_storageKey, encodedMeals);
  }
}
