import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../services/api_service.dart';

class RecipeProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<Recipe> _randomRecipes = [];
  List<Recipe> _searchResults = [];
  Recipe? _selectedRecipe;

  bool _isHomeLoading = false;
  bool _isSearchLoading = false;
  bool _isDetailLoading = false;

  String? _homeError;
  String? _searchError;
  String? _detailError;

  String _selectedCuisine = '';
  String _lastQuery = '';

  // Getters
  List<Recipe> get randomRecipes => _randomRecipes;
  List<Recipe> get searchResults => _searchResults;
  Recipe? get selectedRecipe => _selectedRecipe;

  // Unified isLoading used by search screen shimmer
  bool get isLoading => _isSearchLoading;
  bool get isHomeLoading => _isHomeLoading;
  bool get isDetailLoading => _isDetailLoading;

  String? get error => _searchError;
  String? get homeError => _homeError;
  String? get detailError => _detailError;

  String get selectedCuisine => _selectedCuisine;
  String get lastQuery => _lastQuery;

  void setSelectedCuisine(String cuisine) {
    _selectedCuisine = cuisine;
    notifyListeners();
  }

  Future<void> loadRandomRecipes() async {
    _isHomeLoading = true;
    _homeError = null;
    notifyListeners();

    try {
      _randomRecipes = await _api.getRandomRecipes(number: 10);
    } catch (e) {
      _homeError = e.toString();
    }

    _isHomeLoading = false;
    notifyListeners();
  }

  Future<void> searchRecipes(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;

    _lastQuery = q;
    _isSearchLoading = true;
    _searchError = null;
    notifyListeners();

    try {
      _searchResults = await _api.searchRecipes(
        query: q,
        cuisine: _selectedCuisine.isNotEmpty ? _selectedCuisine : null,
      );
    } catch (e) {
      _searchError = e.toString();
      _searchResults = [];
    }

    _isSearchLoading = false;
    notifyListeners();
  }

  Future<void> loadRecipeDetail(int id) async {
    _isDetailLoading = true;
    _detailError = null;
    _selectedRecipe = null;
    notifyListeners();

    try {
      _selectedRecipe = await _api.getRecipeDetail(id);
    } catch (e) {
      _detailError = e.toString();
    }

    _isDetailLoading = false;
    notifyListeners();
  }

  void clearSearch() {
    _searchResults = [];
    _selectedCuisine = '';
    _lastQuery = '';
    _searchError = null;
    notifyListeners();
  }
}
