import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../models/recipe.dart';

class ApiService {
  static final ApiService _instance = ApiService._();
  factory ApiService() => _instance;
  ApiService._();

  // In-memory cache — TTL 30 minutes to minimise API quota usage
  static const Duration _cacheTtl = Duration(minutes: 30);
  final Map<String, _CacheEntry<List<Recipe>>> _listCache = {};
  final Map<int, _CacheEntry<Recipe>> _detailCache = {};

  // ── Public API ────────────────────────────────────────────────────────────

  Future<List<Recipe>> searchRecipes({
    required String query,
    String? cuisine,
    int number = 10,
  }) async {
    final key = '${query.toLowerCase()}_${cuisine ?? ""}';
    final cached = _listCache[key];
    if (cached != null && !cached.isExpired) return cached.value;

    try {
      final params = <String, String>{
        'apiKey': ApiConstants.apiKey,
        'query': query,
        'number': number.toString(),
        'addRecipeNutrition': 'true',
        'addRecipeInformation': 'true',
      };
      if (cuisine != null && cuisine.isNotEmpty) params['cuisine'] = cuisine;

      final uri =
          Uri.parse('${ApiConstants.baseUrl}${ApiConstants.searchRecipes}')
              .replace(queryParameters: params);

      final response = await http.get(uri).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final results = (data['results'] as List)
            .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
            .toList();
        _listCache[key] = _CacheEntry(results);
        return results;
      }

      if (response.statusCode == 402) return _demoFiltered(query, cuisine);

      throw Exception('HTTP ${response.statusCode}');
    } on SocketException {
      throw const NoInternetException();
    } on Exception {
      rethrow;
    } catch (_) {
      return _demoFiltered(query, cuisine);
    }
  }

  Future<Recipe> getRecipeDetail(int id) async {
    final cached = _detailCache[id];
    if (cached != null && !cached.isExpired) return cached.value;

    try {
      final uri = Uri.parse(
        '${ApiConstants.baseUrl}/recipes/$id/information'
        '?apiKey=${ApiConstants.apiKey}&includeNutrition=true',
      );

      final response = await http.get(uri).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final recipe =
            Recipe.fromJson(json.decode(response.body) as Map<String, dynamic>);
        _detailCache[id] = _CacheEntry(recipe);
        return recipe;
      }

      if (response.statusCode == 402) return _demoDetailById(id);

      throw Exception('HTTP ${response.statusCode}');
    } on SocketException {
      throw const NoInternetException();
    } on Exception {
      rethrow;
    } catch (_) {
      return _demoDetailById(id);
    }
  }

  Future<List<Recipe>> getRandomRecipes({int number = 10, String? tags}) async {
    final key = 'random_${tags ?? "all"}';
    final cached = _listCache[key];
    if (cached != null && !cached.isExpired) return cached.value;

    try {
      final params = <String, String>{
        'apiKey': ApiConstants.apiKey,
        'number': number.toString(),
        'addRecipeInformation': 'true',
        'addRecipeNutrition': 'true',
        'fillIngredients': 'true',
      };
      if (tags != null && tags.isNotEmpty) params['tags'] = tags;

      final uri =
          Uri.parse('${ApiConstants.baseUrl}${ApiConstants.randomRecipes}')
              .replace(queryParameters: params);

      final response = await http.get(uri).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final results = (data['recipes'] as List)
            .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
            .toList();
        _listCache[key] = _CacheEntry(results);
        return results;
      }

      if (response.statusCode == 402) return _demoRecipes();

      return _demoRecipes();
    } on SocketException {
      throw const NoInternetException();
    } on Exception {
      rethrow;
    } catch (_) {
      return _demoRecipes();
    }
  }

  // ── Cache helpers ─────────────────────────────────────────────────────────

  List<Recipe> _demoFiltered(String query, String? cuisine) {
    var list = _demoRecipes();
    if (query.isNotEmpty) {
      list = list
          .where((r) => r.title.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    if (cuisine != null && cuisine.isNotEmpty) {
      final filtered = list
          .where((r) =>
              r.cuisines?.any(
                  (c) => c.toLowerCase().contains(cuisine.toLowerCase())) ==
              true)
          .toList();
      if (filtered.isNotEmpty) return filtered;
    }
    return list.isEmpty ? _demoRecipes() : list;
  }

  Recipe _demoDetailById(int id) {
    try {
      return _demoRecipes().firstWhere((r) => r.id == id);
    } catch (_) {
      return _demoRecipes().first;
    }
  }

  List<Recipe> _demoRecipes() {
    return _demoJson.map(Recipe.fromJson).toList();
  }

  // ── Demo / Fallback data ──────────────────────────────────────────────────

  static const List<Map<String, dynamic>> _demoJson = [
    {
      'id': 716429,
      'title': 'Pasta with Garlic, Scallions & Cauliflower',
      'image': 'https://img.spoonacular.com/recipes/716429-556x370.jpg',
      'readyInMinutes': 45,
      'servings': 2,
      'healthScore': 76.0,
      'vegetarian': true,
      'vegan': false,
      'glutenFree': false,
      'dairyFree': false,
      'cuisines': ['Italian'],
      'dishTypes': ['lunch', 'main course', 'dinner'],
      'nutrition': {
        'nutrients': [
          {'name': 'Calories', 'amount': 584.0, 'unit': 'kcal', 'percentOfDailyNeeds': 29.2},
          {'name': 'Protein', 'amount': 19.2, 'unit': 'g', 'percentOfDailyNeeds': 38.4},
          {'name': 'Carbohydrates', 'amount': 84.0, 'unit': 'g', 'percentOfDailyNeeds': 28.0},
          {'name': 'Fat', 'amount': 20.0, 'unit': 'g', 'percentOfDailyNeeds': 30.8},
          {'name': 'Fiber', 'amount': 7.4, 'unit': 'g', 'percentOfDailyNeeds': 29.6},
        ]
      },
      'extendedIngredients': [
        {'id': 1, 'name': 'butter', 'original': '1 tbsp butter', 'amount': 1.0, 'unit': 'tbsp'},
        {'id': 2, 'name': 'cauliflower', 'original': '2 cups cauliflower florets', 'amount': 2.0, 'unit': 'cups'},
        {'id': 3, 'name': 'garlic', 'original': '3 cloves garlic, minced', 'amount': 3.0, 'unit': 'cloves'},
        {'id': 4, 'name': 'pasta', 'original': '8 oz penne pasta', 'amount': 8.0, 'unit': 'oz'},
        {'id': 5, 'name': 'breadcrumbs', 'original': '½ cup toasted breadcrumbs', 'amount': 0.5, 'unit': 'cup'},
        {'id': 6, 'name': 'scallions', 'original': '4 scallions, sliced', 'amount': 4.0, 'unit': ''},
        {'id': 7, 'name': 'olive oil', 'original': '2 tbsp olive oil', 'amount': 2.0, 'unit': 'tbsp'},
        {'id': 8, 'name': 'parmesan', 'original': '¼ cup grated parmesan', 'amount': 0.25, 'unit': 'cup'},
      ],
      'analyzedInstructions': [
        {
          'steps': [
            {'number': 1, 'step': 'Bring a large pot of salted water to a boil. Cook pasta until al dente. Reserve 1 cup pasta water, then drain.'},
            {'number': 2, 'step': 'Heat olive oil and butter in a large skillet over medium heat.'},
            {'number': 3, 'step': 'Add cauliflower florets and cook 5–7 minutes until golden.'},
            {'number': 4, 'step': 'Add garlic and scallions; sauté 1–2 minutes until fragrant.'},
            {'number': 5, 'step': 'Toss in cooked pasta, adding pasta water as needed.'},
            {'number': 6, 'step': 'Top with toasted breadcrumbs and parmesan. Serve immediately.'},
          ]
        }
      ],
    },
    {
      'id': 715594,
      'title': 'Homemade Chicken Tikka Masala',
      'image': 'https://img.spoonacular.com/recipes/715594-556x370.jpg',
      'readyInMinutes': 55,
      'servings': 4,
      'healthScore': 68.0,
      'vegetarian': false,
      'vegan': false,
      'glutenFree': true,
      'dairyFree': false,
      'cuisines': ['Indian'],
      'dishTypes': ['dinner', 'main course'],
      'nutrition': {
        'nutrients': [
          {'name': 'Calories', 'amount': 492.0, 'unit': 'kcal', 'percentOfDailyNeeds': 24.6},
          {'name': 'Protein', 'amount': 36.5, 'unit': 'g', 'percentOfDailyNeeds': 73.0},
          {'name': 'Carbohydrates', 'amount': 18.0, 'unit': 'g', 'percentOfDailyNeeds': 6.0},
          {'name': 'Fat', 'amount': 28.5, 'unit': 'g', 'percentOfDailyNeeds': 43.8},
          {'name': 'Fiber', 'amount': 3.2, 'unit': 'g', 'percentOfDailyNeeds': 12.8},
        ]
      },
      'extendedIngredients': [
        {'id': 10, 'name': 'chicken breast', 'original': '1.5 lbs chicken breast, cubed', 'amount': 1.5, 'unit': 'lbs'},
        {'id': 11, 'name': 'yogurt', 'original': '1 cup plain yogurt', 'amount': 1.0, 'unit': 'cup'},
        {'id': 12, 'name': 'tomato sauce', 'original': '14 oz can tomato sauce', 'amount': 14.0, 'unit': 'oz'},
        {'id': 13, 'name': 'heavy cream', 'original': '½ cup heavy cream', 'amount': 0.5, 'unit': 'cup'},
        {'id': 14, 'name': 'garam masala', 'original': '2 tsp garam masala', 'amount': 2.0, 'unit': 'tsp'},
        {'id': 15, 'name': 'turmeric', 'original': '1 tsp turmeric', 'amount': 1.0, 'unit': 'tsp'},
        {'id': 16, 'name': 'cumin', 'original': '1 tsp ground cumin', 'amount': 1.0, 'unit': 'tsp'},
        {'id': 17, 'name': 'garlic', 'original': '4 cloves garlic, minced', 'amount': 4.0, 'unit': 'cloves'},
        {'id': 18, 'name': 'ginger', 'original': '1 inch fresh ginger, grated', 'amount': 1.0, 'unit': 'inch'},
      ],
      'analyzedInstructions': [
        {
          'steps': [
            {'number': 1, 'step': 'Marinate chicken in yogurt, turmeric, cumin, and half the garam masala for 30 minutes.'},
            {'number': 2, 'step': 'Grill or pan-sear chicken until charred and cooked through. Set aside.'},
            {'number': 3, 'step': 'Sauté garlic and ginger in oil for 1 minute.'},
            {'number': 4, 'step': 'Add tomato sauce and remaining garam masala. Simmer 10 minutes.'},
            {'number': 5, 'step': 'Stir in cream and chicken. Simmer 5 more minutes.'},
            {'number': 6, 'step': 'Garnish with cilantro and serve with rice or naan.'},
          ]
        }
      ],
    },
    {
      'id': 715497,
      'title': 'Berry Banana Breakfast Smoothie',
      'image': 'https://img.spoonacular.com/recipes/715497-556x370.jpg',
      'readyInMinutes': 5,
      'servings': 1,
      'healthScore': 90.0,
      'vegetarian': true,
      'vegan': true,
      'glutenFree': true,
      'dairyFree': true,
      'cuisines': ['American'],
      'dishTypes': ['breakfast', 'beverage'],
      'nutrition': {
        'nutrients': [
          {'name': 'Calories', 'amount': 248.0, 'unit': 'kcal', 'percentOfDailyNeeds': 12.4},
          {'name': 'Protein', 'amount': 4.2, 'unit': 'g', 'percentOfDailyNeeds': 8.4},
          {'name': 'Carbohydrates', 'amount': 56.0, 'unit': 'g', 'percentOfDailyNeeds': 18.7},
          {'name': 'Fat', 'amount': 2.1, 'unit': 'g', 'percentOfDailyNeeds': 3.2},
          {'name': 'Fiber', 'amount': 8.0, 'unit': 'g', 'percentOfDailyNeeds': 32.0},
        ]
      },
      'extendedIngredients': [
        {'id': 20, 'name': 'banana', 'original': '1 frozen banana', 'amount': 1.0, 'unit': ''},
        {'id': 21, 'name': 'mixed berries', 'original': '1 cup frozen mixed berries', 'amount': 1.0, 'unit': 'cup'},
        {'id': 22, 'name': 'almond milk', 'original': '1 cup almond milk', 'amount': 1.0, 'unit': 'cup'},
        {'id': 23, 'name': 'honey', 'original': '1 tbsp honey (optional)', 'amount': 1.0, 'unit': 'tbsp'},
        {'id': 24, 'name': 'chia seeds', 'original': '1 tsp chia seeds', 'amount': 1.0, 'unit': 'tsp'},
      ],
      'analyzedInstructions': [
        {
          'steps': [
            {'number': 1, 'step': 'Add banana, berries, and almond milk to a blender.'},
            {'number': 2, 'step': 'Blend on high until smooth, about 30–60 seconds.'},
            {'number': 3, 'step': 'Add honey if desired and blend briefly.'},
            {'number': 4, 'step': 'Pour into a glass, top with chia seeds, and serve immediately.'},
          ]
        }
      ],
    },
    {
      'id': 715538,
      'title': 'Classic Caesar Salad',
      'image': 'https://img.spoonacular.com/recipes/715538-556x370.jpg',
      'readyInMinutes': 20,
      'servings': 4,
      'healthScore': 82.0,
      'vegetarian': false,
      'vegan': false,
      'glutenFree': false,
      'dairyFree': false,
      'cuisines': ['American', 'Italian'],
      'dishTypes': ['salad', 'side dish'],
      'nutrition': {
        'nutrients': [
          {'name': 'Calories', 'amount': 320.0, 'unit': 'kcal', 'percentOfDailyNeeds': 16.0},
          {'name': 'Protein', 'amount': 8.5, 'unit': 'g', 'percentOfDailyNeeds': 17.0},
          {'name': 'Carbohydrates', 'amount': 12.0, 'unit': 'g', 'percentOfDailyNeeds': 4.0},
          {'name': 'Fat', 'amount': 26.0, 'unit': 'g', 'percentOfDailyNeeds': 40.0},
          {'name': 'Fiber', 'amount': 4.0, 'unit': 'g', 'percentOfDailyNeeds': 16.0},
        ]
      },
      'extendedIngredients': [
        {'id': 30, 'name': 'romaine lettuce', 'original': '2 heads romaine lettuce, chopped', 'amount': 2.0, 'unit': 'heads'},
        {'id': 31, 'name': 'parmesan cheese', 'original': '½ cup shaved parmesan', 'amount': 0.5, 'unit': 'cup'},
        {'id': 32, 'name': 'croutons', 'original': '1 cup croutons', 'amount': 1.0, 'unit': 'cup'},
        {'id': 33, 'name': 'olive oil', 'original': '3 tbsp extra virgin olive oil', 'amount': 3.0, 'unit': 'tbsp'},
        {'id': 34, 'name': 'lemon juice', 'original': '2 tbsp fresh lemon juice', 'amount': 2.0, 'unit': 'tbsp'},
        {'id': 35, 'name': 'anchovy paste', 'original': '1 tsp anchovy paste', 'amount': 1.0, 'unit': 'tsp'},
        {'id': 36, 'name': 'garlic', 'original': '1 clove garlic, minced', 'amount': 1.0, 'unit': 'clove'},
        {'id': 37, 'name': 'dijon mustard', 'original': '1 tsp Dijon mustard', 'amount': 1.0, 'unit': 'tsp'},
      ],
      'analyzedInstructions': [
        {
          'steps': [
            {'number': 1, 'step': 'Whisk together olive oil, lemon juice, anchovy paste, garlic, and Dijon mustard.'},
            {'number': 2, 'step': 'Season the dressing with salt and pepper to taste.'},
            {'number': 3, 'step': 'Place chopped romaine in a large salad bowl.'},
            {'number': 4, 'step': 'Drizzle dressing over lettuce and toss well to coat.'},
            {'number': 5, 'step': 'Top with shaved parmesan and croutons. Serve immediately.'},
          ]
        }
      ],
    },
    {
      'id': 715421,
      'title': 'Spicy Thai Basil Stir-Fry Noodles',
      'image': 'https://img.spoonacular.com/recipes/715421-556x370.jpg',
      'readyInMinutes': 25,
      'servings': 3,
      'healthScore': 55.0,
      'vegetarian': false,
      'vegan': false,
      'glutenFree': false,
      'dairyFree': true,
      'cuisines': ['Thai'],
      'dishTypes': ['lunch', 'dinner', 'main course'],
      'nutrition': {
        'nutrients': [
          {'name': 'Calories', 'amount': 410.0, 'unit': 'kcal', 'percentOfDailyNeeds': 20.5},
          {'name': 'Protein', 'amount': 22.0, 'unit': 'g', 'percentOfDailyNeeds': 44.0},
          {'name': 'Carbohydrates', 'amount': 48.0, 'unit': 'g', 'percentOfDailyNeeds': 16.0},
          {'name': 'Fat', 'amount': 14.0, 'unit': 'g', 'percentOfDailyNeeds': 21.5},
          {'name': 'Fiber', 'amount': 2.5, 'unit': 'g', 'percentOfDailyNeeds': 10.0},
        ]
      },
      'extendedIngredients': [
        {'id': 40, 'name': 'rice noodles', 'original': '8 oz flat rice noodles', 'amount': 8.0, 'unit': 'oz'},
        {'id': 41, 'name': 'chicken thigh', 'original': '1 lb chicken thigh, sliced thin', 'amount': 1.0, 'unit': 'lb'},
        {'id': 42, 'name': 'thai basil', 'original': '1 cup fresh Thai basil leaves', 'amount': 1.0, 'unit': 'cup'},
        {'id': 43, 'name': 'soy sauce', 'original': '3 tbsp soy sauce', 'amount': 3.0, 'unit': 'tbsp'},
        {'id': 44, 'name': 'fish sauce', 'original': '1 tbsp fish sauce', 'amount': 1.0, 'unit': 'tbsp'},
        {'id': 45, 'name': 'chili flakes', 'original': '1 tsp red chili flakes', 'amount': 1.0, 'unit': 'tsp'},
        {'id': 46, 'name': 'garlic', 'original': '4 cloves garlic, sliced', 'amount': 4.0, 'unit': 'cloves'},
        {'id': 47, 'name': 'vegetable oil', 'original': '2 tbsp vegetable oil', 'amount': 2.0, 'unit': 'tbsp'},
      ],
      'analyzedInstructions': [
        {
          'steps': [
            {'number': 1, 'step': 'Cook rice noodles per package directions. Drain and set aside.'},
            {'number': 2, 'step': 'Heat oil in a wok over high heat. Stir-fry chicken 4–5 minutes until golden.'},
            {'number': 3, 'step': 'Add garlic and chili flakes; stir-fry 30 seconds.'},
            {'number': 4, 'step': 'Add soy sauce and fish sauce. Toss to coat.'},
            {'number': 5, 'step': 'Add noodles and toss for 1–2 minutes.'},
            {'number': 6, 'step': 'Remove from heat, fold in Thai basil, and serve hot.'},
          ]
        }
      ],
    },
    {
      'id': 715415,
      'title': 'Avocado Toast with Poached Eggs',
      'image': 'https://img.spoonacular.com/recipes/715415-556x370.jpg',
      'readyInMinutes': 15,
      'servings': 2,
      'healthScore': 85.0,
      'vegetarian': true,
      'vegan': false,
      'glutenFree': false,
      'dairyFree': true,
      'cuisines': ['American'],
      'dishTypes': ['breakfast', 'brunch'],
      'nutrition': {
        'nutrients': [
          {'name': 'Calories', 'amount': 365.0, 'unit': 'kcal', 'percentOfDailyNeeds': 18.3},
          {'name': 'Protein', 'amount': 14.0, 'unit': 'g', 'percentOfDailyNeeds': 28.0},
          {'name': 'Carbohydrates', 'amount': 22.0, 'unit': 'g', 'percentOfDailyNeeds': 7.3},
          {'name': 'Fat', 'amount': 24.0, 'unit': 'g', 'percentOfDailyNeeds': 36.9},
          {'name': 'Fiber', 'amount': 7.0, 'unit': 'g', 'percentOfDailyNeeds': 28.0},
        ]
      },
      'extendedIngredients': [
        {'id': 50, 'name': 'sourdough bread', 'original': '2 slices sourdough bread, toasted', 'amount': 2.0, 'unit': 'slices'},
        {'id': 51, 'name': 'avocado', 'original': '1 ripe avocado', 'amount': 1.0, 'unit': ''},
        {'id': 52, 'name': 'eggs', 'original': '2 large eggs', 'amount': 2.0, 'unit': ''},
        {'id': 53, 'name': 'lemon juice', 'original': '1 tsp lemon juice', 'amount': 1.0, 'unit': 'tsp'},
        {'id': 54, 'name': 'red pepper flakes', 'original': 'Pinch of red pepper flakes', 'amount': 1.0, 'unit': 'pinch'},
        {'id': 55, 'name': 'sea salt', 'original': 'Sea salt to taste', 'amount': 1.0, 'unit': 'pinch'},
      ],
      'analyzedInstructions': [
        {
          'steps': [
            {'number': 1, 'step': 'Toast sourdough slices until golden and crispy.'},
            {'number': 2, 'step': 'Mash avocado with lemon juice, salt, and pepper.'},
            {'number': 3, 'step': 'Bring a pot of water to a gentle simmer. Poach eggs 3–4 minutes.'},
            {'number': 4, 'step': 'Spread mashed avocado on each toast slice.'},
            {'number': 5, 'step': 'Top each toast with a poached egg, red pepper flakes, and sea salt.'},
          ]
        }
      ],
    },
    {
      'id': 782585,
      'title': 'Beef Tacos with Salsa & Guacamole',
      'image': 'https://img.spoonacular.com/recipes/782585-556x370.jpg',
      'readyInMinutes': 30,
      'servings': 4,
      'healthScore': 62.0,
      'vegetarian': false,
      'vegan': false,
      'glutenFree': true,
      'dairyFree': false,
      'cuisines': ['Mexican'],
      'dishTypes': ['lunch', 'dinner', 'main course'],
      'nutrition': {
        'nutrients': [
          {'name': 'Calories', 'amount': 445.0, 'unit': 'kcal', 'percentOfDailyNeeds': 22.3},
          {'name': 'Protein', 'amount': 28.0, 'unit': 'g', 'percentOfDailyNeeds': 56.0},
          {'name': 'Carbohydrates', 'amount': 32.0, 'unit': 'g', 'percentOfDailyNeeds': 10.7},
          {'name': 'Fat', 'amount': 22.0, 'unit': 'g', 'percentOfDailyNeeds': 33.8},
          {'name': 'Fiber', 'amount': 5.0, 'unit': 'g', 'percentOfDailyNeeds': 20.0},
        ]
      },
      'extendedIngredients': [
        {'id': 60, 'name': 'ground beef', 'original': '1 lb ground beef', 'amount': 1.0, 'unit': 'lb'},
        {'id': 61, 'name': 'taco seasoning', 'original': '2 tbsp taco seasoning', 'amount': 2.0, 'unit': 'tbsp'},
        {'id': 62, 'name': 'corn tortillas', 'original': '8 small corn tortillas', 'amount': 8.0, 'unit': ''},
        {'id': 63, 'name': 'avocado', 'original': '2 ripe avocados', 'amount': 2.0, 'unit': ''},
        {'id': 64, 'name': 'tomato', 'original': '2 roma tomatoes, diced', 'amount': 2.0, 'unit': ''},
        {'id': 65, 'name': 'onion', 'original': '½ white onion, diced', 'amount': 0.5, 'unit': ''},
        {'id': 66, 'name': 'lime', 'original': '2 limes', 'amount': 2.0, 'unit': ''},
        {'id': 67, 'name': 'cilantro', 'original': '¼ cup fresh cilantro', 'amount': 0.25, 'unit': 'cup'},
      ],
      'analyzedInstructions': [
        {
          'steps': [
            {'number': 1, 'step': 'Brown ground beef in a skillet over medium-high heat, breaking up clumps.'},
            {'number': 2, 'step': 'Drain excess fat, add taco seasoning and ¼ cup water. Simmer 3 minutes.'},
            {'number': 3, 'step': 'Mash avocados with lime juice, diced onion, and salt to make guacamole.'},
            {'number': 4, 'step': 'Dice tomatoes and mix with onion and cilantro for fresh salsa.'},
            {'number': 5, 'step': 'Warm tortillas in a dry skillet or microwave.'},
            {'number': 6, 'step': 'Assemble tacos with beef, guacamole, and salsa. Serve with lime wedges.'},
          ]
        }
      ],
    },
    {
      'id': 633942,
      'title': 'Kung Pao Chicken',
      'image': 'https://img.spoonacular.com/recipes/633942-556x370.jpg',
      'readyInMinutes': 35,
      'servings': 4,
      'healthScore': 65.0,
      'vegetarian': false,
      'vegan': false,
      'glutenFree': false,
      'dairyFree': true,
      'cuisines': ['Chinese'],
      'dishTypes': ['lunch', 'dinner', 'main course'],
      'nutrition': {
        'nutrients': [
          {'name': 'Calories', 'amount': 380.0, 'unit': 'kcal', 'percentOfDailyNeeds': 19.0},
          {'name': 'Protein', 'amount': 32.0, 'unit': 'g', 'percentOfDailyNeeds': 64.0},
          {'name': 'Carbohydrates', 'amount': 18.0, 'unit': 'g', 'percentOfDailyNeeds': 6.0},
          {'name': 'Fat', 'amount': 20.0, 'unit': 'g', 'percentOfDailyNeeds': 30.8},
          {'name': 'Fiber', 'amount': 2.0, 'unit': 'g', 'percentOfDailyNeeds': 8.0},
        ]
      },
      'extendedIngredients': [
        {'id': 70, 'name': 'chicken breast', 'original': '1.5 lbs chicken breast, cubed', 'amount': 1.5, 'unit': 'lbs'},
        {'id': 71, 'name': 'dried chiles', 'original': '6 dried red chiles', 'amount': 6.0, 'unit': ''},
        {'id': 72, 'name': 'peanuts', 'original': '½ cup roasted peanuts', 'amount': 0.5, 'unit': 'cup'},
        {'id': 73, 'name': 'soy sauce', 'original': '3 tbsp soy sauce', 'amount': 3.0, 'unit': 'tbsp'},
        {'id': 74, 'name': 'rice vinegar', 'original': '2 tbsp rice vinegar', 'amount': 2.0, 'unit': 'tbsp'},
        {'id': 75, 'name': 'sesame oil', 'original': '1 tsp sesame oil', 'amount': 1.0, 'unit': 'tsp'},
        {'id': 76, 'name': 'garlic', 'original': '3 cloves garlic, minced', 'amount': 3.0, 'unit': 'cloves'},
        {'id': 77, 'name': 'ginger', 'original': '1 tsp fresh ginger, grated', 'amount': 1.0, 'unit': 'tsp'},
      ],
      'analyzedInstructions': [
        {
          'steps': [
            {'number': 1, 'step': 'Marinate chicken in soy sauce, rice vinegar, and sesame oil for 15 minutes.'},
            {'number': 2, 'step': 'Mix sauce: remaining soy sauce, rice vinegar, sugar, and cornstarch.'},
            {'number': 3, 'step': 'Stir-fry dried chiles in hot oil until fragrant, about 30 seconds.'},
            {'number': 4, 'step': 'Add chicken and cook until golden, about 5–6 minutes.'},
            {'number': 5, 'step': 'Add garlic, ginger, and pour in sauce. Toss to coat.'},
            {'number': 6, 'step': 'Add peanuts and toss. Serve immediately over steamed rice.'},
          ]
        }
      ],
    },
  ];
}

class NoInternetException implements Exception {
  const NoInternetException();
  @override
  String toString() => 'No internet connection';
}

class _CacheEntry<T> {
  final T value;
  final DateTime _createdAt;
  _CacheEntry(this.value) : _createdAt = DateTime.now();
  bool get isExpired =>
      DateTime.now().difference(_createdAt) > ApiService._cacheTtl;
}
