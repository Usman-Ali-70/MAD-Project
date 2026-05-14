import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../models/recipe.dart';
import '../providers/recipe_provider.dart';
import '../helpers/page_route.dart';
import '../widgets/recipe_card.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/category_chip.dart';
import '../widgets/state_widgets.dart';
import 'recipe_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with AutomaticKeepAliveClientMixin {
  final _searchCtrl = TextEditingController();
  final _focusNode = FocusNode();

  @override
  bool get wantKeepAlive => true;

  final List<Map<String, dynamic>> _cuisines = [
    {'label': 'All', 'icon': Icons.public, 'value': ''},
    {'label': 'Italian', 'icon': Icons.local_pizza, 'value': 'italian'},
    {'label': 'Mexican', 'icon': Icons.local_fire_department, 'value': 'mexican'},
    {'label': 'Indian', 'icon': Icons.rice_bowl, 'value': 'indian'},
    {'label': 'Chinese', 'icon': Icons.ramen_dining, 'value': 'chinese'},
    {'label': 'Thai', 'icon': Icons.soup_kitchen, 'value': 'thai'},
    {'label': 'Japanese', 'icon': Icons.set_meal, 'value': 'japanese'},
    {'label': 'American', 'icon': Icons.fastfood, 'value': 'american'},
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _search() {
    final q = _searchCtrl.text.trim();
    if (q.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter a recipe name or ingredient',
              style: AppTextStyles.bodySmall.copyWith(color: Colors.white)),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }
    _focusNode.unfocus();
    context.read<RecipeProvider>().searchRecipes(q);
  }

  double? _getCalories(Recipe recipe) {
    if (recipe.nutrients == null) return null;
    try {
      return recipe.nutrients!.firstWhere((n) => n.name == 'Calories').amount;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 2),
            child: Text('Search Recipes',
                style: AppTextStyles.displayMedium
                    .copyWith(color: AppColors.textPrimary(context))),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Text('Find recipes by name, ingredient, or cuisine',
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.textHint(context))),
          ),

          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.card(context),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                    color: AppColors.dividerColor(context), width: 0.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchCtrl,
                focusNode: _focusNode,
                onSubmitted: (_) => _search(),
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textPrimary(context)),
                decoration: InputDecoration(
                  hintText: 'e.g. Pasta, Chicken, Avocado...',
                  hintStyle: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.textHint(context)),
                  border: InputBorder.none,
                  prefixIcon: Icon(Icons.search_rounded,
                      color: AppColors.textHint(context)),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_searchCtrl.text.isNotEmpty)
                        IconButton(
                          icon: Icon(Icons.close_rounded,
                              color: AppColors.textHint(context), size: 20),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() {});
                            context.read<RecipeProvider>().clearSearch();
                          },
                        ),
                      GestureDetector(
                        onTap: _search,
                        child: Container(
                          margin: const EdgeInsets.only(
                              right: 6, top: 6, bottom: 6),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    AppColors.primary.withValues(alpha: 0.3),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(Icons.arrow_forward_rounded,
                              color: Colors.white, size: 20),
                        ),
                      ),
                    ],
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Cuisine Chips
          SizedBox(
            height: 48,
            child: Consumer<RecipeProvider>(
              builder: (context, provider, _) {
                return ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _cuisines.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, index) {
                    final c = _cuisines[index];
                    return CategoryChip(
                      label: c['label'] as String,
                      icon: c['icon'] as IconData,
                      isSelected:
                          provider.selectedCuisine == c['value'] as String,
                      onTap: () {
                        provider.setSelectedCuisine(c['value'] as String);
                        if (_searchCtrl.text.trim().isNotEmpty) _search();
                      },
                    );
                  },
                );
              },
            ),
          ),

          const SizedBox(height: 14),

          // Results
          Expanded(
            child: Consumer<RecipeProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) return const ShimmerLoading();

                if (provider.error != null) {
                  return ErrorStateWidget(
                    message: 'Search failed. Please try again.',
                    isNoInternet: provider.searchNoInternet,
                    onRetry: _search,
                  );
                }

                if (provider.lastQuery.isEmpty) {
                  return EmptyStateWidget(
                    icon: Icons.search_rounded,
                    title: 'Discover Delicious Recipes',
                    subtitle:
                        'Search for any dish or ingredient\nto find amazing recipes with nutrition info',
                  );
                }

                if (provider.searchResults.isEmpty) {
                  return EmptyStateWidget(
                    icon: Icons.no_food_rounded,
                    title: 'No Recipes Found',
                    subtitle:
                        'No results for "${provider.lastQuery}".\nTry a different keyword or cuisine.',
                    buttonLabel: 'Clear Search',
                    onButtonTap: () {
                      _searchCtrl.clear();
                      setState(() {});
                      provider.clearSearch();
                    },
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        '${provider.searchResults.length} result${provider.searchResults.length == 1 ? '' : 's'} for "${provider.lastQuery}"',
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.textSecondary(context)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final crossAxisCount = constraints.maxWidth >= 600 ? 3 : 2;
                          final childAspectRatio = constraints.maxWidth >= 600 ? 0.78 : 0.72;
                          return GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          childAspectRatio: childAspectRatio,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                        ),
                        itemCount: provider.searchResults.length,
                        itemBuilder: (context, index) {
                          final recipe = provider.searchResults[index];
                          return RecipeCard(
                            id: recipe.id,
                            title: recipe.title,
                            image: recipe.image,
                            readyInMinutes: recipe.readyInMinutes,
                            servings: recipe.servings,
                            calories: _getCalories(recipe),
                            onTap: () => Navigator.push(
                              context,
                              AppPageRoute(
                                  page: RecipeDetailScreen(
                                      recipeId: recipe.id)),
                            ),
                          );
                        },
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
