import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../providers/favorites_provider.dart';
import '../helpers/page_route.dart';
import '../widgets/state_widgets.dart';
import 'recipe_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
            child: Text('My Favorites',
                style: AppTextStyles.displayMedium
                    .copyWith(color: AppColors.textPrimary(context))),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Text('Your saved recipes — available even offline',
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.textHint(context))),
          ),
          Expanded(
            child: Consumer<FavoritesProvider>(
              builder: (context, provider, _) {
                if (provider.favoriteDetails.isEmpty) {
                  return EmptyStateWidget(
                    icon: Icons.favorite_border_rounded,
                    title: 'No Favorites Yet',
                    subtitle: 'Tap the heart icon on any recipe\nto save it here for quick access',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: provider.favoriteDetails.length,
                  itemBuilder: (context, index) {
                    final fav = provider.favoriteDetails[index];
                    final id = fav['id'] as int;
                    final title = fav['title'] as String? ?? 'Untitled';
                    final image = fav['image'] as String? ?? '';
                    final time = fav['readyInMinutes'] ?? 0;
                    final servings = fav['servings'] ?? 0;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Dismissible(
                        key: Key('fav_$id'),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (_) async {
                          return await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              backgroundColor: AppColors.card(context),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              title: Text('Remove Favorite?',
                                  style: AppTextStyles.headlineMedium.copyWith(color: AppColors.textPrimary(context))),
                              content: Text('Remove "$title" from favorites?',
                                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary(context))),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(ctx, false),
                                  child: Text('Cancel', style: AppTextStyles.labelLarge.copyWith(color: AppColors.textHint(context)))),
                                TextButton(onPressed: () => Navigator.pop(ctx, true),
                                  child: Text('Remove', style: AppTextStyles.labelLarge.copyWith(color: AppColors.error))),
                              ],
                            ),
                          );
                        },
                        onDismissed: (_) => provider.removeFavorite(id),
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                          ),
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 24),
                            const SizedBox(height: 4),
                            Text('Delete', style: AppTextStyles.labelSmall.copyWith(color: AppColors.error)),
                          ]),
                        ),
                        child: GestureDetector(
                          onTap: () => Navigator.push(context, AppPageRoute(page: RecipeDetailScreen(recipeId: id))),
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.card(context),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: AppColors.dividerColor(context), width: 0.5),
                              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 4))],
                            ),
                            child: Row(children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.horizontal(left: Radius.circular(18)),
                                child: image.isNotEmpty
                                    ? CachedNetworkImage(
                                        imageUrl: image,
                                        width: 110,
                                        height: 110,
                                        fit: BoxFit.cover,
                                        placeholder: (_, __) => _placeholder(context),
                                        errorWidget: (_, __, ___) => _placeholder(context),
                                      )
                                    : _placeholder(context),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text(title, maxLines: 2, overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.titleMedium.copyWith(color: AppColors.textPrimary(context))),
                                    const SizedBox(height: 10),
                                    Row(children: [
                                      const Icon(Icons.schedule, size: 13, color: AppColors.accent),
                                      const SizedBox(width: 4),
                                      Text('$time min', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary(context))),
                                      if (servings > 0) ...[
                                        Container(margin: const EdgeInsets.symmetric(horizontal: 8), width: 3, height: 3,
                                          decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.textHint(context))),
                                        const Icon(Icons.people_outline, size: 13, color: AppColors.accent),
                                        const SizedBox(width: 4),
                                        Text('$servings', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary(context))),
                                      ],
                                    ]),
                                  ]),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(right: 12),
                                child: Container(width: 38, height: 38,
                                  decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.1), shape: BoxShape.circle),
                                  child: IconButton(padding: EdgeInsets.zero, onPressed: () => provider.removeFavorite(id),
                                    icon: const Icon(Icons.favorite_rounded, color: AppColors.error, size: 20))),
                              ),
                            ]),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder(BuildContext context) {
    return Container(width: 110, height: 110, color: AppColors.surface(context),
      child: Icon(Icons.restaurant, color: AppColors.textHint(context), size: 32));
  }
}
