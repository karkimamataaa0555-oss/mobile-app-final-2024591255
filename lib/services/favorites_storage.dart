import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meal.dart';

class FavoritesStorage {
  static const String _storageKey = 'meal_mate_favorites';

  Future<List<Meal>> loadFavorites() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getStringList(_storageKey) ?? [];
    return saved.map((item) {
      final json = jsonDecode(item) as Map<String, dynamic>;
      return Meal.fromJson(json);
    }).toList();
  }

  Future<void> saveFavorites(List<Meal> meals) async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = meals.map((meal) => jsonEncode({
      'idMeal': meal.id,
      'strMeal': meal.name,
      'strMealThumb': meal.imageUrl,
      'strCategory': meal.category,
      'strArea': meal.area,
      'strInstructions': meal.instructions,
      for (var i = 0; i < meal.ingredients.length; i++)
        'strIngredient${i + 1}': meal.ingredients[i],
    })).toList();
    await preferences.setStringList(_storageKey, encoded);
  }
}
