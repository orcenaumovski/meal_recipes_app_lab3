import 'package:flutter_test/flutter_test.dart';
import 'package:meal_recipes_app/app.dart';
import 'package:meal_recipes_app/models/ingredient.dart';
import 'package:meal_recipes_app/models/meal_category.dart';
import 'package:meal_recipes_app/models/meal_summary.dart';
import 'package:meal_recipes_app/models/recipe.dart';
import 'package:meal_recipes_app/services/meal_repository.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Meal recipes app', () {
    testWidgets('shows categories and opens a recipe', (
      WidgetTester tester,
    ) async {
      final FakeMealRepository repository = FakeMealRepository();

      await tester.pumpWidget(MealRecipesApp(repository: repository));
      await tester.pumpAndSettle();

      expect(find.text('Категории на рецепти'), findsOneWidget);
      expect(find.text('Beef'), findsOneWidget);
      expect(find.text('Пребарај категорија...'), findsOneWidget);

      await tester.tap(find.text('Beef'));
      await tester.pumpAndSettle();

      expect(find.text('Beef Stew'), findsOneWidget);

      await tester.tap(find.text('Beef Stew'));
      await tester.pumpAndSettle();

      expect(find.text('Детален рецепт'), findsOneWidget);
      expect(find.text('Состојки'), findsOneWidget);
      expect(find.text('Beef'), findsWidgets);
      expect(find.text('500 g'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle();

      expect(find.text('Инструкции'), findsOneWidget);
    });

    testWidgets('filters categories by the entered text', (
      WidgetTester tester,
    ) async {
      final FakeMealRepository repository = FakeMealRepository();

      await tester.pumpWidget(MealRecipesApp(repository: repository));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(EditableText), 'dess');
      await tester.pump();

      expect(find.text('Dessert'), findsOneWidget);
      expect(find.text('Beef'), findsNothing);
    });

    testWidgets('adds a recipe to the favorites screen', (
      WidgetTester tester,
    ) async {
      final FakeMealRepository repository = FakeMealRepository();

      await tester.pumpWidget(MealRecipesApp(repository: repository));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Beef'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Додај во омилени'));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Отстрани од омилени'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Омилени рецепти'));
      await tester.pumpAndSettle();

      expect(find.text('Омилени рецепти'), findsOneWidget);
      expect(find.text('Beef Stew'), findsOneWidget);
    });
  });

  test('Recipe.fromJson creates the ingredient list', () {
    final Recipe recipe = Recipe.fromJson(<String, dynamic>{
      'idMeal': '1',
      'strMeal': 'Test meal',
      'strMealThumb': 'https://example.com/meal.jpg',
      'strInstructions': 'Cook the meal.',
      'strCategory': 'Test',
      'strArea': 'Macedonian',
      'strIngredient1': 'Flour',
      'strMeasure1': '200 g',
      'strIngredient2': 'Water',
      'strMeasure2': '100 ml',
      'strYoutube': '',
    });

    expect(recipe.ingredients, hasLength(2));
    expect(recipe.ingredients.first.name, 'Flour');
    expect(recipe.ingredients.first.measure, '200 g');
    expect(recipe.youtubeUrl, isNull);
  });

  test('MealSummary can be stored and restored', () {
    const MealSummary meal = MealSummary(
      id: '123',
      name: 'Stored meal',
      imageUrl: 'https://example.com/stored.jpg',
      category: 'Dessert',
    );

    final MealSummary restored = MealSummary.fromStorageJson(
      meal.toStorageJson(),
    );

    expect(restored.id, meal.id);
    expect(restored.name, meal.name);
    expect(restored.category, meal.category);
  });
}

class FakeMealRepository implements MealRepository {
  final List<MealCategory> _categories = const <MealCategory>[
    MealCategory(
      id: '1',
      name: 'Beef',
      imageUrl: 'https://example.com/beef.jpg',
      description: 'Meals prepared with beef.',
    ),
    MealCategory(
      id: '2',
      name: 'Dessert',
      imageUrl: 'https://example.com/dessert.jpg',
      description: 'Sweet dishes.',
    ),
  ];

  final MealSummary _meal = const MealSummary(
    id: '101',
    name: 'Beef Stew',
    imageUrl: 'https://example.com/stew.jpg',
    category: 'Beef',
  );

  late final Recipe _recipe = Recipe(
    id: _meal.id,
    name: _meal.name,
    imageUrl: _meal.imageUrl,
    instructions: 'Cook slowly until tender.',
    category: 'Beef',
    area: 'British',
    ingredients: const <Ingredient>[Ingredient(name: 'Beef', measure: '500 g')],
  );

  @override
  Future<List<MealCategory>> getCategories() async => _categories;

  @override
  Future<List<MealSummary>> getMealsByCategory(String category) async =>
      <MealSummary>[_meal];

  @override
  Future<List<MealSummary>> searchMealsInCategory({
    required String query,
    required String category,
  }) async => <MealSummary>[
    if (_meal.name.toLowerCase().contains(query.toLowerCase())) _meal,
  ];

  @override
  Future<Recipe> getRecipe(String id) async => _recipe;

  @override
  Future<Recipe> getRandomRecipe() async => _recipe;

  @override
  void close() {}
}
