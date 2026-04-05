// lib/models/category.dart
//
// Category model
//
// Used for display (icon + color) and for grouping spendings.

class Category {
  final String id;
  final String name;

  // We store icon as a string key (e.g. "food", "transport")
  // and map it to IconData in UI layer.
  final String iconKey;

  // Store color as int value (Color(0xFFxxxxxx))
  final int colorValue;

  const Category({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorValue,
  });
}
