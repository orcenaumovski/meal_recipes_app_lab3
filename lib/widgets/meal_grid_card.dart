import 'package:meal_recipes_app/models/meal_summary.dart';
import 'package:meal_recipes_app/widgets/network_meal_image.dart';
import 'package:material_ui/material_ui.dart';

class MealGridCard extends StatelessWidget {
  const MealGridCard({
    super.key,
    required this.meal,
    required this.onTap,
    required this.isFavorite,
    required this.onFavoriteToggle,
  });

  final MealSummary meal;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      margin: EdgeInsets.zero,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: InkWell(
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(child: NetworkMealImage(url: meal.imageUrl)),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      meal.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Material(
              color: Theme.of(context).colorScheme.surface
                  .withValues(alpha: 0.9),
              shape: const CircleBorder(),
              child: IconButton(
                onPressed: onFavoriteToggle,
                tooltip: isFavorite
                    ? 'Отстрани од омилени'
                    : 'Додај во омилени',
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.red : null,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
