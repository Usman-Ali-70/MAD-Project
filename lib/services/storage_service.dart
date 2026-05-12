import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Handles local persistence via SharedPreferences.
class StorageService {
  static const String _favoritesKey = 'favorite_recipe_ids';
  static const String _settingsKey = 'user_settings';
  static const String _favoriteDetailsKey = 'favorite_recipe_details';

  // ── Favorites ─────────────────────────────────────────────────────────────

  Future<List<int>> getFavoriteIds() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(_favoritesKey);
    return data?.map((e) => int.parse(e)).toList() ?? [];
  }

  Future<void> saveFavoriteIds(List<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _favoritesKey,
      ids.map((e) => e.toString()).toList(),
    );
  }

  /// Save minimal recipe data for offline favorites display.
  Future<void> saveFavoriteDetails(List<Map<String, dynamic>> details) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_favoriteDetailsKey, json.encode(details));
  }

  Future<List<Map<String, dynamic>>> getFavoriteDetails() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_favoriteDetailsKey);
    if (data != null) {
      return (json.decode(data) as List).cast<Map<String, dynamic>>();
    }
    return [];
  }

  // ── Settings ──────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_settingsKey);
    if (data != null) return json.decode(data) as Map<String, dynamic>;
    return {};
  }

  Future<void> saveSettings(Map<String, dynamic> settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, json.encode(settings));
  }
}
