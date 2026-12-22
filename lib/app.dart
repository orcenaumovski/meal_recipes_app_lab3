import 'package:meal_recipes_app/controllers/favorites_controller.dart';
import 'package:meal_recipes_app/screens/categories_screen.dart';
import 'package:meal_recipes_app/services/meal_repository.dart';
import 'package:material_ui/material_ui.dart';

class MealRecipesApp extends StatelessWidget {
  MealRecipesApp({
    super.key,
    this.repository,
    FavoritesController? favoritesController,
  }) : favoritesController =
           favoritesController ?? FavoritesController(persistChanges: false);

  final MealRepository? repository;
  final FavoritesController favoritesController;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Рецепти - Лаб 3',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
        scaffoldBackgroundColor: const Color(0xFFF7F8F5),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1B5E20),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: const CardThemeData(elevation: 1, margin: EdgeInsets.zero),
      ),
      home: CategoriesScreen(
        repository: repository,
        favoritesController: favoritesController,
      ),
    );
  }
}
