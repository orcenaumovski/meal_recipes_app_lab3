import 'package:meal_recipes_app/controllers/favorites_controller.dart';
import 'package:meal_recipes_app/models/meal_summary.dart';
import 'package:meal_recipes_app/screens/recipe_detail_screen.dart';
import 'package:meal_recipes_app/services/meal_repository.dart';
import 'package:meal_recipes_app/widgets/meal_grid_card.dart';
import 'package:meal_recipes_app/widgets/state_message.dart';
import 'package:material_ui/material_ui.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({
    super.key,
    required this.repository,
    required this.favoritesController,
  });

  final MealRepository repository;
  final FavoritesController favoritesController;

  void _openRecipe(BuildContext context, MealSummary meal) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => RecipeDetailScreen(
          repository: repository,
          recipeId: meal.id,
          favoritesController: favoritesController,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Омилени рецепти')),
      body: AnimatedBuilder(
        animation: favoritesController,
        builder: (BuildContext context, Widget? child) {
          final List<MealSummary> meals = favoritesController.meals;

          if (meals.isEmpty) {
            return const StateMessage(
              icon: Icons.favorite_border,
              title: 'Немате омилени рецепти',
              message:
                  'Притиснете го срцето на картичка за да додадете рецепт.',
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 260,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.82,
            ),
            itemCount: meals.length,
            itemBuilder: (BuildContext context, int index) {
              final MealSummary meal = meals[index];
              return MealGridCard(
                meal: meal,
                isFavorite: true,
                onFavoriteToggle: () => favoritesController.remove(meal.id),
                onTap: () => _openRecipe(context, meal),
              );
            },
          );
        },
      ),
    );
  }
}
