import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../services/storage_service.dart';

/// Provider for managing favorite recipes with SharedPreferences persistence.
class FavoritesProvider extends ChangeNotifier {
  final StorageService _storage = StorageService();

  List<int> _favoriteIds = [];
  List<Map<String, dynamic>> _favoriteDetails = [];
  bool _isLoaded = false;

  List<int> get favoriteIds => _favoriteIds;
  List<Map<String, dynamic>> get favoriteDetails => _favoriteDetails;
  bool get isLoaded => _isLoaded;

  /// Load saved favorites from SharedPreferences.
  Future<void> loadFavorites() async {
    _favoriteIds = await _storage.getFavoriteIds();
    _favoriteDetails = await _storage.getFavoriteDetails();
    _isLoaded = true;
    notifyListeners();
  }

  /// Check if a recipe is favorited.
  bool isFavorite(int recipeId) => _favoriteIds.contains(recipeId);

  /// Toggle favorite on/off and persist.
  Future<void> toggleFavorite(Recipe recipe) async {
    if (_favoriteIds.contains(recipe.id)) {
      _favoriteIds.remove(recipe.id);
      _favoriteDetails.removeWhere((d) => d['id'] == recipe.id);
    } else {
      _favoriteIds.add(recipe.id);
      _favoriteDetails.add({
        'id': recipe.id,
        'title': recipe.title,
        'image': recipe.image ?? '',
        'readyInMinutes': recipe.readyInMinutes ?? 0,
        'servings': recipe.servings ?? 0,
      });
    }

    await _storage.saveFavoriteIds(_favoriteIds);
    await _storage.saveFavoriteDetails(_favoriteDetails);
    notifyListeners();
  }

  /// Remove a favorite by ID.
  Future<void> removeFavorite(int recipeId) async {
    _favoriteIds.remove(recipeId);
    _favoriteDetails.removeWhere((d) => d['id'] == recipeId);
    await _storage.saveFavoriteIds(_favoriteIds);
    await _storage.saveFavoriteDetails(_favoriteDetails);
    notifyListeners();
  }
}
