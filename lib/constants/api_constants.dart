/// Central place for all Spoonacular API configuration.
class ApiConstants {
  ApiConstants._();

  static const String apiKey = 'c36731e9a6a14c02b270b2656b95976a';
  static const String baseUrl = 'https://api.spoonacular.com';

  static const String searchRecipes = '/recipes/complexSearch';
  static const String recipeInformation = '/recipes/{id}/information';
  static const String randomRecipes = '/recipes/random';

  static const int defaultPageSize = 20;
}
