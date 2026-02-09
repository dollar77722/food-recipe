import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/recipe.dart';

class RecipeProvider with ChangeNotifier {
  List<Recipe> _items = [];
  final String? authToken;

  RecipeProvider(this.authToken, this._items);

  List<Recipe> get items {
    return [..._items];
  }

  Recipe findById(String id) {
    return _items.firstWhere((prod) => prod.id == id);
  }

  Future<void> fetchAndSetRecipes() async {
    final url = Uri.parse('http://localhost:5000/api/recipes');
    try {
      final response = await http.get(url);
      final extractedData = json.decode(response.body) as List<dynamic>;
      final List<Recipe> loadedRecipes = [];
      for (var recipeData in extractedData) {
        loadedRecipes.add(Recipe.fromJson(recipeData));
      }
      _items = loadedRecipes;
      notifyListeners();
    } catch (error) {
      rethrow;
    }
  }

  Future<void> addRecipe(Recipe recipe) async {
    final url = Uri.parse('http://localhost:5000/api/recipes');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $authToken',
        },
        body: json.encode({
          'title': recipe.title,
          'imageUrl': recipe.imageUrl,
          'calories': recipe.calories,
          'prepTime': recipe.prepTime,
          'cookingTime': recipe.cookingTime,
          'ingredients': recipe.ingredients,
          'instructions': recipe.instructions,
        }),
      );

      final newRecipe = Recipe.fromJson(json.decode(response.body));
      _items.add(newRecipe);
      notifyListeners();
    } catch (error) {
      rethrow;
    }
  }

  Future<void> updateRecipe(String id, Recipe newRecipe) async {
    final prodIndex = _items.indexWhere((prod) => prod.id == id);
    if (prodIndex >= 0) {
      final url = Uri.parse('http://localhost:5000/api/recipes/$id');
      await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $authToken',
        },
        body: json.encode({
          'title': newRecipe.title,
          'imageUrl': newRecipe.imageUrl,
          'calories': newRecipe.calories,
          'prepTime': newRecipe.prepTime,
          'cookingTime': newRecipe.cookingTime,
          'ingredients': newRecipe.ingredients,
          'instructions': newRecipe.instructions,
        }),
      );
      _items[prodIndex] = newRecipe;
      notifyListeners();
    }
  }

  Future<void> deleteRecipe(String id) async {
    final url = Uri.parse('http://localhost:5000/api/recipes/$id');
    final existingRecipeIndex = _items.indexWhere((prod) => prod.id == id);
    var existingRecipe = _items[existingRecipeIndex];
    _items.removeAt(existingRecipeIndex);
    notifyListeners();
    final response = await http.delete(
      url,
      headers: {'Authorization': 'Bearer $authToken'},
    );
    if (response.statusCode >= 400) {
      _items.insert(existingRecipeIndex, existingRecipe);
      notifyListeners();
      throw Exception('Could not delete recipe.');
    }
  }

  void toggleFavoriteStatus(String id) {
    final recipeIndex = _items.indexWhere((prod) => prod.id == id);
    if (recipeIndex >= 0) {
      _items[recipeIndex].isFavorite = !_items[recipeIndex].isFavorite;
      notifyListeners();
    }
  }

  List<Recipe> get favoriteItems {
    return _items.where((prod) => prod.isFavorite).toList();
  }

  Future<void> addReview(String recipeId, double rating, String comment) async {
    final url = Uri.parse('http://localhost:5000/api/reviews');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $authToken',
        },
        body: json.encode({
          'recipeId': recipeId,
          'rating': rating,
          'comment': comment,
        }),
      );

      if (response.statusCode >= 400) {
        throw Exception('Failed to add review');
      }

      notifyListeners();
    } catch (error) {
      rethrow;
    }
  }
}
