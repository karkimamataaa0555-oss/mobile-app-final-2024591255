import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/meal.dart';
import '../models/meal_category.dart';

class MealApi {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<List<MealCategory>> getCategories() async {
    final response = await http.get(Uri.parse('$_baseUrl/categories.php'));
    _checkResponse(response);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final items = (data['categories'] as List<dynamic>? ?? []);
    return items
        .map((item) => MealCategory.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<Meal>> getMealsByCategory(String category) async {
    final uri = Uri.parse('$_baseUrl/filter.php')
        .replace(queryParameters: {'c': category});
    final response = await http.get(uri);
    _checkResponse(response);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final items = (data['meals'] as List<dynamic>? ?? []);
    return items
        .map((item) => Meal.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Meal?> getMealDetails(String id) async {
    final uri = Uri.parse('$_baseUrl/lookup.php')
        .replace(queryParameters: {'i': id});
    final response = await http.get(uri);
    _checkResponse(response);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final items = data['meals'] as List<dynamic>?;
    if (items == null || items.isEmpty) return null;
    return Meal.fromJson(items.first as Map<String, dynamic>);
  }

  Future<List<Meal>> searchMeals(String query) async {
    final uri = Uri.parse('$_baseUrl/search.php')
        .replace(queryParameters: {'s': query});
    final response = await http.get(uri);
    _checkResponse(response);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final items = (data['meals'] as List<dynamic>? ?? []);
    return items
        .map((item) => Meal.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  void _checkResponse(http.Response response) {
    if (response.statusCode != 200) {
      throw Exception('Could not load recipes. Please try again.');
    }
  }
}
