import 'package:flutter/material.dart';
import '../services/storage_service.dart';

/// Provider for user settings persisted via SharedPreferences.
class SettingsProvider extends ChangeNotifier {
  final StorageService _storage = StorageService();

  String _userName = '';
  String _dailyCalorieGoal = '';
  String _dietaryPreference = 'None';
  String _allergies = '';
  bool _isLoaded = false;

  // ── Getters ───────────────────────────────────────────────────────────────
  String get userName => _userName;
  String get dailyCalorieGoal => _dailyCalorieGoal;
  String get dietaryPreference => _dietaryPreference;
  String get allergies => _allergies;
  bool get isLoaded => _isLoaded;

  static const List<String> dietaryOptions = [
    'None',
    'Vegetarian',
    'Vegan',
    'Gluten-Free',
    'Dairy-Free',
    'Keto',
    'Paleo',
  ];

  /// Load settings from SharedPreferences.
  Future<void> loadSettings() async {
    final data = await _storage.getSettings();
    _userName = data['userName'] as String? ?? '';
    _dailyCalorieGoal = data['dailyCalorieGoal'] as String? ?? '';
    _dietaryPreference = data['dietaryPreference'] as String? ?? 'None';
    _allergies = data['allergies'] as String? ?? '';
    _isLoaded = true;
    notifyListeners();
  }

  /// Save settings to SharedPreferences.
  Future<void> saveSettings({
    required String userName,
    required String dailyCalorieGoal,
    required String dietaryPreference,
    required String allergies,
  }) async {
    _userName = userName;
    _dailyCalorieGoal = dailyCalorieGoal;
    _dietaryPreference = dietaryPreference;
    _allergies = allergies;

    await _storage.saveSettings({
      'userName': _userName,
      'dailyCalorieGoal': _dailyCalorieGoal,
      'dietaryPreference': _dietaryPreference,
      'allergies': _allergies,
    });
    notifyListeners();
  }
}
