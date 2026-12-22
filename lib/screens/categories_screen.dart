import 'package:meal_recipes_app/controllers/favorites_controller.dart';
import 'package:meal_recipes_app/models/meal_category.dart';
import 'package:meal_recipes_app/models/recipe.dart';
import 'package:meal_recipes_app/screens/favorites_screen.dart';
import 'package:meal_recipes_app/screens/meals_screen.dart';
import 'package:meal_recipes_app/screens/recipe_detail_screen.dart';
import 'package:meal_recipes_app/services/meal_db_service.dart';
import 'package:meal_recipes_app/services/meal_repository.dart';
import 'package:meal_recipes_app/widgets/category_card.dart';
import 'package:meal_recipes_app/widgets/search_box.dart';
import 'package:meal_recipes_app/widgets/state_message.dart';
import 'package:material_ui/material_ui.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({
    super.key,
    this.repository,
    required this.favoritesController,
  });

  final MealRepository? repository;
  final FavoritesController favoritesController;

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final TextEditingController _searchController = TextEditingController();

  late final MealRepository _repository;
  late final bool _ownsRepository;
  late Future<List<MealCategory>> _categoriesFuture;
  String _query = '';
  bool _loadingRandomRecipe = false;

  @override
  void initState() {
    super.initState();
    _ownsRepository = widget.repository == null;
    _repository = widget.repository ?? MealDbService();
    _categoriesFuture = _repository.getCategories();
  }

  @override
  void dispose() {
    _searchController.dispose();
    if (_ownsRepository) {
      _repository.close();
    }
    super.dispose();
  }

  void _retry() {
    setState(() {
      _categoriesFuture = _repository.getCategories();
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  Future<void> _openRandomRecipe() async {
    if (_loadingRandomRecipe) {
      return;
    }

    setState(() => _loadingRandomRecipe = true);
    try {
      final Recipe recipe = await _repository.getRandomRecipe();
      if (!mounted) {
        return;
      }
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => RecipeDetailScreen(
            repository: _repository,
            recipeId: recipe.id,
            initialRecipe: recipe,
            favoritesController: widget.favoritesController,
          ),
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) {
        setState(() => _loadingRandomRecipe = false);
      }
    }
  }

  void _openCategory(MealCategory category) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => MealsScreen(
          categoryName: category.name,
          repository: _repository,
          favoritesController: widget.favoritesController,
        ),
      ),
    );
  }

  void _openFavorites() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => FavoritesScreen(
          repository: _repository,
          favoritesController: widget.favoritesController,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Категории на рецепти'),
        actions: <Widget>[
          AnimatedBuilder(
            animation: widget.favoritesController,
            builder: (BuildContext context, Widget? child) {
              return Badge(
                isLabelVisible: widget.favoritesController.count > 0,
                label: Text('${widget.favoritesController.count}'),
                child: IconButton(
                  onPressed: _openFavorites,
                  tooltip: 'Омилени рецепти',
                  icon: const Icon(Icons.favorite),
                ),
              );
            },
          ),
          IconButton(
            onPressed: _loadingRandomRecipe ? null : _openRandomRecipe,
            tooltip: 'Рандом рецепт на денот',
            icon: _loadingRandomRecipe
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                  )
                : const Icon(Icons.casino_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: FutureBuilder<List<MealCategory>>(
        future: _categoriesFuture,
        builder:
            (BuildContext context, AsyncSnapshot<List<MealCategory>> snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator.adaptive(),
                );
              }
              if (snapshot.hasError) {
                return StateMessage(
                  icon: Icons.cloud_off_outlined,
                  title: 'Категориите не може да се вчитаат',
                  message: snapshot.error.toString(),
                  actionLabel: 'Обиди се повторно',
                  onAction: _retry,
                );
              }

              final List<MealCategory> categories =
                  snapshot.data ?? <MealCategory>[];
              final String normalizedQuery = _query.trim().toLowerCase();
              final List<MealCategory> filteredCategories = categories
                  .where(
                    (MealCategory category) =>
                        normalizedQuery.isEmpty ||
                        category.name.toLowerCase().contains(normalizedQuery),
                  )
                  .toList(growable: false);

              return Column(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: SearchBox(
                      controller: _searchController,
                      hintText: 'Пребарај категорија...',
                      onChanged: (String value) =>
                          setState(() => _query = value),
                      onClear: _clearSearch,
                    ),
                  ),
                  Expanded(
                    child: filteredCategories.isEmpty
                        ? const StateMessage(
                            icon: Icons.search_off,
                            title: 'Нема пронајдени категории',
                            message: 'Обидете се со друг збор за пребарување.',
                          )
                        : RefreshIndicator(
                            onRefresh: () async {
                              _retry();
                              await _categoriesFuture;
                            },
                            child: ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                              itemCount: filteredCategories.length,
                              separatorBuilder: (
                                BuildContext context,
                                int index,
                              ) => const SizedBox(height: 14),
                              itemBuilder: (BuildContext context, int index) {
                                final MealCategory category =
                                    filteredCategories[index];
                                return CategoryCard(
                                  category: category,
                                  onTap: () => _openCategory(category),
                                );
                              },
                            ),
                          ),
                  ),
                ],
              );
            },
      ),
    );
  }
}
