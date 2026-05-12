/// Data model for a Recipe from the Spoonacular API.
class Recipe {
  final int id;
  final String title;
  final String? image;
  final int? readyInMinutes;
  final int? servings;
  final String? summary;
  final double? healthScore;
  final bool? vegetarian;
  final bool? vegan;
  final bool? glutenFree;
  final bool? dairyFree;
  final String? instructions;
  final String? sourceUrl;
  final List<String>? dishTypes;
  final List<String>? cuisines;
  final List<Ingredient>? extendedIngredients;
  final List<Nutrient>? nutrients;
  final List<InstructionStep>? steps;

  Recipe({
    required this.id,
    required this.title,
    this.image,
    this.readyInMinutes,
    this.servings,
    this.summary,
    this.healthScore,
    this.vegetarian,
    this.vegan,
    this.glutenFree,
    this.dairyFree,
    this.instructions,
    this.sourceUrl,
    this.dishTypes,
    this.cuisines,
    this.extendedIngredients,
    this.nutrients,
    this.steps,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    // Parse nutrients
    List<Nutrient>? nutrients;
    if (json['nutrition'] != null && json['nutrition']['nutrients'] != null) {
      nutrients = (json['nutrition']['nutrients'] as List)
          .map((n) => Nutrient.fromJson(n as Map<String, dynamic>))
          .toList();
    }

    // Parse instruction steps
    List<InstructionStep>? steps;
    if (json['analyzedInstructions'] != null &&
        (json['analyzedInstructions'] as List).isNotEmpty) {
      final first = json['analyzedInstructions'][0];
      if (first['steps'] != null) {
        steps = (first['steps'] as List)
            .map((s) => InstructionStep.fromJson(s as Map<String, dynamic>))
            .toList();
      }
    }

    return Recipe(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      image: json['image'] as String?,
      readyInMinutes: json['readyInMinutes'] as int?,
      servings: json['servings'] as int?,
      summary: json['summary'] as String?,
      healthScore: (json['healthScore'] as num?)?.toDouble(),
      vegetarian: json['vegetarian'] as bool?,
      vegan: json['vegan'] as bool?,
      glutenFree: json['glutenFree'] as bool?,
      dairyFree: json['dairyFree'] as bool?,
      instructions: json['instructions'] as String?,
      sourceUrl: json['sourceUrl'] as String?,
      dishTypes: json['dishTypes'] != null
          ? List<String>.from(json['dishTypes'] as List)
          : null,
      cuisines: json['cuisines'] != null
          ? List<String>.from(json['cuisines'] as List)
          : null,
      extendedIngredients: json['extendedIngredients'] != null
          ? (json['extendedIngredients'] as List)
              .map((i) => Ingredient.fromJson(i as Map<String, dynamic>))
              .toList()
          : null,
      nutrients: nutrients,
      steps: steps,
    );
  }
}

/// Single ingredient inside a recipe.
class Ingredient {
  final int? id;
  final String name;
  final String original;
  final double? amount;
  final String? unit;
  final String? image;

  Ingredient({
    this.id,
    required this.name,
    required this.original,
    this.amount,
    this.unit,
    this.image,
  });

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      id: json['id'] as int?,
      name: json['name'] as String? ?? '',
      original: json['original'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble(),
      unit: json['unit'] as String?,
      image: json['image'] as String?,
    );
  }
}

/// Single nutrient value (e.g. Calories, Protein, Fat).
class Nutrient {
  final String name;
  final double amount;
  final String unit;
  final double? percentOfDailyNeeds;

  Nutrient({
    required this.name,
    required this.amount,
    required this.unit,
    this.percentOfDailyNeeds,
  });

  factory Nutrient.fromJson(Map<String, dynamic> json) {
    return Nutrient(
      name: json['name'] as String? ?? '',
      amount: (json['amount'] as num).toDouble(),
      unit: json['unit'] as String? ?? '',
      percentOfDailyNeeds: (json['percentOfDailyNeeds'] as num?)?.toDouble(),
    );
  }
}

/// A single cooking step.
class InstructionStep {
  final int number;
  final String step;

  InstructionStep({required this.number, required this.step});

  factory InstructionStep.fromJson(Map<String, dynamic> json) {
    return InstructionStep(
      number: json['number'] as int? ?? 0,
      step: json['step'] as String? ?? '',
    );
  }
}
