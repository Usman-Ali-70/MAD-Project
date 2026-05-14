import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../models/recipe.dart';
import '../providers/recipe_provider.dart';
import '../providers/favorites_provider.dart';
import '../widgets/nutrition_bar.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/state_widgets.dart';

class RecipeDetailScreen extends StatefulWidget {
  final int recipeId;
  const RecipeDetailScreen({super.key, required this.recipeId});
  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RecipeProvider>().loadRecipeDetail(widget.recipeId);
    });
  }

  Nutrient? _find(Recipe r, String name) {
    if (r.nutrients == null) return null;
    try { return r.nutrients!.firstWhere((n) => n.name == name); } catch (_) { return null; }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold(context),
      body: Consumer<RecipeProvider>(
        builder: (context, p, _) {
          if (p.isDetailLoading) return const SafeArea(child: ShimmerDetailLoading());
          if (p.detailError != null && p.selectedRecipe == null) {
            return SafeArea(child: ErrorStateWidget(
              message: 'Failed to load recipe details.',
              isNoInternet: p.detailNoInternet,
              onRetry: () => p.loadRecipeDetail(widget.recipeId)));
          }
          final r = p.selectedRecipe;
          if (r == null) {
            return SafeArea(child: EmptyStateWidget(
              icon: Icons.restaurant_menu_rounded, title: 'Recipe Not Available',
              subtitle: 'This recipe could not be loaded.', buttonLabel: 'Go Back',
              onButtonTap: () => Navigator.pop(context)));
          }
          return _body(context, r);
        },
      ),
    );
  }

  Widget _body(BuildContext ctx, Recipe r) {
    final cal = _find(r, 'Calories');
    final prot = _find(r, 'Protein');
    final carbs = _find(r, 'Carbohydrates');
    final fat = _find(r, 'Fat');
    final fiber = _find(r, 'Fiber');

    return CustomScrollView(slivers: [
      SliverAppBar(
        expandedHeight: 320, pinned: true,
        backgroundColor: AppColors.scaffold(ctx),
        leading: _btn(ctx, Icons.arrow_back_rounded, () => Navigator.pop(ctx)),
        actions: [
          Consumer<FavoritesProvider>(builder: (ctx, fav, _) {
            final isFav = fav.isFavorite(r.id);
            return _btn(ctx, isFav ? Icons.favorite : Icons.favorite_border,
                () => fav.toggleFavorite(r), color: isFav ? AppColors.error : null);
          }),
        ],
        flexibleSpace: FlexibleSpaceBar(
          background: Hero(
            tag: 'recipe_image_${r.id}',
            child: Stack(fit: StackFit.expand, children: [
              r.image != null
                  ? CachedNetworkImage(imageUrl: r.image!, fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => Container(color: AppColors.surface(ctx),
                        child: Icon(Icons.restaurant, size: 80, color: AppColors.textHint(ctx))))
                  : Container(color: AppColors.surface(ctx),
                      child: Icon(Icons.restaurant, size: 80, color: AppColors.textHint(ctx))),
              Container(decoration: BoxDecoration(gradient: LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.transparent,
                  AppColors.scaffold(ctx).withValues(alpha: 0.6), AppColors.scaffold(ctx)],
                stops: const [0.0, 0.4, 0.75, 1.0]))),
            ]),
          ),
        ),
      ),
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(r.title, style: AppTextStyles.displayMedium.copyWith(color: AppColors.textPrimary(ctx))),
          const SizedBox(height: 14),
          Wrap(spacing: 8, runSpacing: 8, children: [
            if (r.readyInMinutes != null) _pill(ctx, Icons.schedule, '${r.readyInMinutes} min'),
            if (r.servings != null) _pill(ctx, Icons.people_outline, '${r.servings} servings'),
            if (r.healthScore != null) _pill(ctx, Icons.favorite_border, 'Health ${r.healthScore!.round()}%'),
            if (r.vegetarian == true) _tag('Vegetarian', AppColors.vegan),
            if (r.vegan == true) _tag('Vegan', AppColors.vegan),
            if (r.glutenFree == true) _tag('Gluten-Free', AppColors.glutenFree),
            if (r.dairyFree == true) _tag('Dairy-Free', AppColors.dairyFree),
          ]),
          if (cal != null) ...[
            const SizedBox(height: 24),
            Row(children: [
              _chip(ctx, 'Calories', '${cal.amount.round()}', 'kcal', AppColors.calories),
              if (prot != null) _chip(ctx, 'Protein', '${prot.amount.round()}', prot.unit, AppColors.protein),
              if (carbs != null) _chip(ctx, 'Carbs', '${carbs.amount.round()}', carbs.unit, AppColors.carbs),
              if (fat != null) _chip(ctx, 'Fat', '${fat.amount.round()}', fat.unit, AppColors.fat),
            ]),
          ],
          if (prot != null || carbs != null || fat != null) ...[
            const SizedBox(height: 24),
            _sec(ctx, 'Nutrition Breakdown'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.card(ctx), borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.dividerColor(ctx), width: 0.5)),
              child: Column(children: [
                if (prot != null) NutritionBar(label: 'Protein', value: prot.amount, unit: prot.unit, maxValue: 100, color: AppColors.protein),
                if (carbs != null) NutritionBar(label: 'Carbohydrates', value: carbs.amount, unit: carbs.unit, maxValue: 300, color: AppColors.carbs),
                if (fat != null) NutritionBar(label: 'Total Fat', value: fat.amount, unit: fat.unit, maxValue: 100, color: AppColors.fat),
                if (fiber != null) NutritionBar(label: 'Dietary Fiber', value: fiber.amount, unit: fiber.unit, maxValue: 50, color: AppColors.fiber),
              ]),
            ),
          ],
          if (r.extendedIngredients != null && r.extendedIngredients!.isNotEmpty) ...[
            const SizedBox(height: 28),
            _sec(ctx, 'Ingredients (${r.extendedIngredients!.length})'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.card(ctx), borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.dividerColor(ctx), width: 0.5)),
              child: Column(children: r.extendedIngredients!.asMap().entries.map((e) {
                final ing = e.value;
                final last = e.key == r.extendedIngredients!.length - 1;
                return Column(children: [
                  Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Row(children: [
                    Container(width: 8, height: 8, decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppColors.primaryGradient)),
                    const SizedBox(width: 14),
                    Expanded(child: Text(ing.original, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary(ctx), height: 1.4))),
                  ])),
                  if (!last) Divider(color: AppColors.dividerColor(ctx), height: 1),
                ]);
              }).toList()),
            ),
          ],
          if (r.steps != null && r.steps!.isNotEmpty) ...[
            const SizedBox(height: 28),
            _sec(ctx, 'Instructions'),
            const SizedBox(height: 12),
            ...r.steps!.map((s) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(width: 34, height: 34,
                  decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(10),
                    boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.25), blurRadius: 6, offset: const Offset(0, 2))]),
                  child: Center(child: Text('${s.number}', style: AppTextStyles.labelSmall.copyWith(color: Colors.white, fontWeight: FontWeight.w700)))),
                const SizedBox(width: 14),
                Expanded(child: Padding(padding: const EdgeInsets.only(top: 6),
                  child: Text(s.step, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary(ctx), height: 1.6)))),
              ]),
            )),
          ],
          const SizedBox(height: 48),
        ]),
      )),
    ]);
  }

  Widget _btn(BuildContext c, IconData icon, VoidCallback onTap, {Color? color}) {
    return Padding(padding: const EdgeInsets.all(8), child: GestureDetector(onTap: onTap,
      child: Container(width: 42, height: 42, decoration: BoxDecoration(
        color: AppColors.card(c).withValues(alpha: 0.85), shape: BoxShape.circle,
        border: Border.all(color: AppColors.dividerColor(c), width: 0.5)),
        child: Icon(icon, color: color ?? AppColors.textPrimary(c), size: 20))));
  }

  Widget _pill(BuildContext c, IconData icon, String label) {
    return Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(color: AppColors.card(c), borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.dividerColor(c), width: 0.5)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: AppColors.accent), const SizedBox(width: 6),
        Text(label, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary(c)))]));
  }

  Widget _tag(String label, Color color) {
    return Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35))),
      child: Text(label, style: AppTextStyles.labelSmall.copyWith(color: color)));
  }

  Widget _chip(BuildContext c, String label, String value, String unit, Color color) {
    return Expanded(child: Container(margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.2))),
      child: Column(children: [
        Text(value, style: AppTextStyles.titleLarge.copyWith(color: color)),
        const SizedBox(height: 2),
        Text(unit, style: AppTextStyles.labelSmall.copyWith(color: color.withValues(alpha: 0.7), fontSize: 9)),
        const SizedBox(height: 2),
        Text(label, style: AppTextStyles.labelSmall.copyWith(color: AppColors.textHint(c), fontSize: 10)),
      ])));
  }

  Widget _sec(BuildContext c, String title) {
    return Row(children: [
      Container(width: 4, height: 20, decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 10),
      Text(title, style: AppTextStyles.headlineMedium.copyWith(color: AppColors.textPrimary(c)))]);
  }
}
