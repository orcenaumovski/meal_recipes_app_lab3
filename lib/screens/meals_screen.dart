import 'dart:async';

import 'package:meal_recipes_app/controllers/favorites_controller.dart';
import 'package:meal_recipes_app/models/meal_summary.dart';
import 'package:meal_recipes_app/screens/recipe_detail_screen.dart';
import 'package:meal_recipes_app/services/meal_repository.dart';
import 'package:meal_recipes_app/widgets/meal_grid_card.dart';
import 'package:meal_recipes_app/widgets/search_box.dart';
import 'package:meal_recipes_app/widgets/state_message.dart';
import 'package:material_ui/material_ui.dart';

class MealsScreen extends StatefulWidget {
  const MealsScreen({
    super.key,
    required this.categoryName,
    required this.repository,
    required this.favoritesController,
  });

  final String categoryName;
  final MealRepository repository;
  final FavoritesController favoritesController;

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final TextEditingController _searchController = TextEditingController();

  Timer? _debounce;
  List<MealSummary> _meals = <MealSummary>[];
  bool _loading = true;
  String? _error;
  int _requestSerial = 0;

  @override
  void initState() {
    super.initState();
    _loadMeals();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMeals({String? query}) async {
    final int request = ++_requestSerial;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final List<MealSummary> result = query == null || query.trim().isEmpty
          ? await widget.repository.getMealsByCategory(widget.categoryName)
          : await widget.repository.searchMealsInCategory(
              query: query.trim(),
              category: widget.categoryName,
            );
      if (mounted && request == _requestSerial) {
        setState(() {
          _meals = result
              .map(
                (MealSummary meal) =>
                    meal.copyWith(category: widget.categoryName),
              )
              .toList(growable: false);
          _loading = false;
        });
      }
    } catch (error) {
      if (mounted && request == _requestSerial) {
        setState(() {
          _error = error.toString();
          _loading = false;
        });
      }
    }
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 450),
      () => _loadMeals(query: value),
    );
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {});
    _loadMeals();
  }

  void _openRecipe(MealSummary meal) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => RecipeDetailScreen(
          repository: widget.repository,
          recipeId: meal.id,
          favoritesController: widget.favoritesController,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.categoryName)),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(16),
            child: SearchBox(
              controller: _searchController,
              hintText: 'Пребарај јадење во ${widget.categoryName}...',
              onChanged: _onSearchChanged,
              onClear: _clearSearch,
            ),
          ),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator.adaptive());
    }
    if (_error != null) {
      return StateMessage(
        icon: Icons.cloud_off_outlined,
        title: 'Јадењата не може да се вчитаат',
        message: _error!,
        actionLabel: 'Обиди се повторно',
        onAction: () => _loadMeals(query: _searchController.text),
      );
    }
    if (_meals.isEmpty) {
      return const StateMessage(
        icon: Icons.no_food_outlined,
        title: 'Нема пронајдени јадења',
        message: 'Променете го зборот за пребарување и обидете се повторно.',
      );
    }

    return AnimatedBuilder(
      animation: widget.favoritesController,
      builder: (BuildContext context, Widget? child) {
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 260,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 0.82,
          ),
          itemCount: _meals.length,
          itemBuilder: (BuildContext context, int index) {
            final MealSummary meal = _meals[index];
            return MealGridCard(
              meal: meal,
              isFavorite: widget.favoritesController.contains(meal.id),
              onFavoriteToggle: () => widget.favoritesController.toggle(meal),
              onTap: () => _openRecipe(meal),
            );
          },
        );
      },
    );
  }
}
