class Ingredient {
  const Ingredient({required this.name, required this.measure});

  final String name;
  final String measure;

  String get displayText {
    if (measure.isEmpty) {
      return name;
    }
    return '$measure $name';
  }
}
