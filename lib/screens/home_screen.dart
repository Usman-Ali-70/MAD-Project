import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../models/recipe.dart';
import '../providers/recipe_provider.dart';
import '../providers/settings_provider.dart';
import '../helpers/page_route.dart';
import '../widgets/recipe_card.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/category_chip.dart';
import '../widgets/state_widgets.dart';
import 'recipe_detail_screen.dart';
import 'profile_screen.dart';

/// Home screen — categories, greeting, popular recipes grid.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with AutomaticKeepAliveClientMixin {
  final List<Map<String, dynamic>> _categories = [
    {'label': 'All', 'icon': Icons.restaurant_menu, 'tag': ''},
    {'label': 'Italian', 'icon': Icons.local_pizza, 'tag': 'italian'},
    {'label': 'Mexican', 'icon': Icons.local_fire_department, 'tag': 'mexican'},
    {'label': 'Indian', 'icon': Icons.rice_bowl, 'tag': 'indian'},
    {'label': 'Chinese', 'icon': Icons.ramen_dining, 'tag': 'chinese'},
    {'label': 'Dessert', 'icon': Icons.cake, 'tag': 'dessert'},
    {'label': 'Salad', 'icon': Icons.eco, 'tag': 'salad'},
  ];

  String _selectedTag = '';

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<RecipeProvider>();
      if (provider.randomRecipes.isEmpty) {
        provider.loadRandomRecipes(tag: _selectedTag);
      }
    });
  }

  double? _getCalories(Recipe recipe) {
    if (recipe.nutrients == null) return null;
    try {
      return recipe.nutrients!.firstWhere((n) => n.name == 'Calories').amount;
    } catch (_) {
      return null;
    }
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final userName = context.watch<SettingsProvider>().userName;

    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.card(context),
        onRefresh: () => context.read<RecipeProvider>().loadRandomRecipes(tag: _selectedTag),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // ── Header ──────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Logo row
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    AppColors.primary.withValues(alpha: 0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.asset(
                              'assets/images/logo.png',
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.restaurant_menu,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ShaderMask(
                          shaderCallback: (bounds) =>
                              AppColors.primaryGradient.createShader(bounds),
                          child: Text(
                            'NutriChef',
                            style: AppTextStyles.headlineLarge
                                .copyWith(color: Colors.white),
                          ),
                        ),
                        const Spacer(),
                        // Profile avatar — taps to ProfileScreen
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            AppPageRoute(page: const ProfileScreen()),
                          ),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                userName.isNotEmpty
                                    ? userName[0].toUpperCase()
                                    : 'U',
                                style: AppTextStyles.titleLarge
                                    .copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Greeting
                    Text(
                      '${_greeting()} ${userName.isNotEmpty ? userName.split(' ').first : ''}',
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.textSecondary(context)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'What would you\nlike to cook?',
                      style: AppTextStyles.displayMedium.copyWith(
                        color: AppColors.textPrimary(context),
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 20)),

            // ── Categories ──────────────────────────────────────────────
            SliverToBoxAdapter(
              child: SizedBox(
                height: 50,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (_, index) {
                    final cat = _categories[index];
                    return CategoryChip(
                      label: cat['label'] as String,
                      icon: cat['icon'] as IconData,
                      isSelected: _selectedTag == cat['tag'],
                      onTap: () {
                        final tag = cat['tag'] as String;
                        setState(() => _selectedTag = tag);
                        context.read<RecipeProvider>().loadRandomRecipes(tag: tag);
                      },
                    );
                  },
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // ── Section Header ──────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Container(
                      width: 4,
                      height: 22,
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Popular Recipes',
                      style: AppTextStyles.headlineMedium
                          .copyWith(color: AppColors.textPrimary(context)),
                    ),
                    const Spacer(),
                    _RefreshButton(
                      onTap: () =>
                          context.read<RecipeProvider>().loadRandomRecipes(tag: _selectedTag),
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            // ── Recipe Grid ─────────────────────────────────────────────
            Consumer<RecipeProvider>(
              builder: (context, provider, _) {
                if (provider.isHomeLoading) {
                  return const SliverToBoxAdapter(child: ShimmerLoading());
                }

                if (provider.homeError != null) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: ErrorStateWidget(
                      message: 'Could not load recipes. Please try again.',
                      isNoInternet: provider.homeNoInternet,
                      onRetry: () => provider.loadRandomRecipes(tag: _selectedTag),
                    ),
                  );
                }

                final recipes = provider.randomRecipes;
                if (recipes.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyStateWidget(
                      icon: Icons.restaurant_rounded,
                      title: 'No Recipes Yet',
                      subtitle: 'Tap the refresh button to discover new recipes',
                      buttonLabel: 'Load Recipes',
                      onButtonTap: () => provider.loadRandomRecipes(),
                    ),
                  );
                }

                final screenWidth = MediaQuery.of(context).size.width;
                final crossAxisCount = screenWidth >= 600 ? 3 : 2;
                final childAspectRatio = screenWidth >= 600 ? 0.78 : 0.72;

                return SliverPadding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverGrid(
                    gridDelegate:
                        SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      childAspectRatio: childAspectRatio,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final recipe = recipes[index];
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
                              page: RecipeDetailScreen(recipeId: recipe.id),
                            ),
                          ),
                        );
                      },
                      childCount: recipes.length,
                    ),
                  ),
                );
              },
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 30)),
          ],
        ),
      ),
    );
  }
}

/// Small refresh button with press animation.
class _RefreshButton extends StatefulWidget {
  final VoidCallback onTap;
  const _RefreshButton({required this.onTap});

  @override
  State<_RefreshButton> createState() => _RefreshButtonState();
}

class _RefreshButtonState extends State<_RefreshButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.9 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.card(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.dividerColor(context), width: 0.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.refresh_rounded,
                  size: 16, color: AppColors.accent),
              const SizedBox(width: 5),
              Text('Refresh',
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.accent)),
            ],
          ),
        ),
      ),
    );
  }
}
