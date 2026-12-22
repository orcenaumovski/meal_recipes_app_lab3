import 'package:meal_recipes_app/controllers/favorites_controller.dart';
import 'package:meal_recipes_app/models/ingredient.dart';
import 'package:meal_recipes_app/models/meal_summary.dart';
import 'package:meal_recipes_app/models/recipe.dart';
import 'package:meal_recipes_app/services/meal_repository.dart';
import 'package:meal_recipes_app/widgets/network_meal_image.dart';
import 'package:meal_recipes_app/widgets/state_message.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({
    super.key,
    required this.repository,
    required this.recipeId,
    required this.favoritesController,
    this.initialRecipe,
  });

  final MealRepository repository;
  final String recipeId;
  final FavoritesController favoritesController;
  final Recipe? initialRecipe;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  late Future<Recipe> _recipeFuture;

  @override
  void initState() {
    super.initState();
    _recipeFuture = widget.initialRecipe == null
        ? widget.repository.getRecipe(widget.recipeId)
        : Future<Recipe>.value(widget.initialRecipe);
  }

  void _retry() {
    setState(() {
      _recipeFuture = widget.repository.getRecipe(widget.recipeId);
    });
  }

  Future<void> _openYoutube(String url) async {
    final Uri uri = Uri.parse(url);
    final bool opened = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('YouTube линкот не може да се отвори.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Детален рецепт')),
      body: FutureBuilder<Recipe>(
        future: _recipeFuture,
        builder: (BuildContext context, AsyncSnapshot<Recipe> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }
          if (snapshot.hasError) {
            return StateMessage(
              icon: Icons.cloud_off_outlined,
              title: 'Рецептот не може да се вчита',
              message: snapshot.error.toString(),
              actionLabel: 'Обиди се повторно',
              onAction: _retry,
            );
          }
          final Recipe recipe = snapshot.requireData;
          return AnimatedBuilder(
            animation: widget.favoritesController,
            builder: (BuildContext context, Widget? child) {
              final bool isFavorite = widget.favoritesController.contains(
                recipe.id,
              );
              return _RecipeContent(
                recipe: recipe,
                isFavorite: isFavorite,
                onFavoriteToggle: () => widget.favoritesController.toggle(
                  MealSummary(
                    id: recipe.id,
                    name: recipe.name,
                    imageUrl: recipe.imageUrl,
                    category: recipe.category,
                  ),
                ),
                onYoutube: _openYoutube,
              );
            },
          );
        },
      ),
    );
  }
}

class _RecipeContent extends StatelessWidget {
  const _RecipeContent({
    required this.recipe,
    required this.isFavorite,
    required this.onFavoriteToggle,
    required this.onYoutube,
  });

  final Recipe recipe;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;
  final ValueChanged<String> onYoutube;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: <Widget>[
        AspectRatio(
          aspectRatio: 16 / 8,
          child: NetworkMealImage(url: recipe.imageUrl),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 8, 8),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  recipe.name,
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                onPressed: onFavoriteToggle,
                tooltip: isFavorite
                    ? 'Отстрани од омилени'
                    : 'Додај во омилени',
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.red : null,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              if (recipe.category.isNotEmpty)
                Chip(
                  avatar: const Icon(Icons.category_outlined, size: 18),
                  label: Text(recipe.category),
                ),
              if (recipe.area.isNotEmpty)
                Chip(
                  avatar: const Icon(Icons.public, size: 18),
                  label: Text(recipe.area),
                ),
            ],
          ),
        ),
        _Section(
          title: 'Состојки',
          icon: Icons.shopping_basket_outlined,
          child: Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                for (int index = 0; index < recipe.ingredients.length; index++)
                  _IngredientRow(
                    ingredient: recipe.ingredients[index],
                    showDivider: index < recipe.ingredients.length - 1,
                  ),
              ],
            ),
          ),
        ),
        _Section(
          title: 'Инструкции',
          icon: Icons.menu_book_outlined,
          child: SelectableText(
            recipe.instructions,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.6),
          ),
        ),
        if (recipe.youtubeUrl != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: FilledButton.icon(
              onPressed: () => onYoutube(recipe.youtubeUrl!),
              icon: const Icon(Icons.play_circle_outline),
              label: const Text('Отвори го видеото на YouTube'),
            ),
          ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _IngredientRow extends StatelessWidget {
  const _IngredientRow({required this.ingredient, required this.showDivider});

  final Ingredient ingredient;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        ListTile(
          leading: CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            child: Icon(
              Icons.check,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
              size: 20,
            ),
          ),
          title: Text(ingredient.name),
          trailing: ingredient.measure.isEmpty
              ? null
              : Text(
                  ingredient.measure,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
        ),
        if (showDivider) const Divider(height: 1),
      ],
    );
  }
}
