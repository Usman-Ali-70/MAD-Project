import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

/// Recipe card with Hero animation, press feedback, and theme support.
class RecipeCard extends StatefulWidget {
  final int id;
  final String title;
  final String? image;
  final int? readyInMinutes;
  final int? servings;
  final double? calories;
  final VoidCallback onTap;

  const RecipeCard({
    super.key,
    required this.id,
    required this.title,
    this.image,
    this.readyInMinutes,
    this.servings,
    this.calories,
    required this.onTap,
  });

  @override
  State<RecipeCard> createState() => _RecipeCardState();
}

class _RecipeCardState extends State<RecipeCard> {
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
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.card(context),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(20)),
                      child: Hero(
                        tag: 'recipe_image_${widget.id}',
                        child: _buildImage(context),
                      ),
                    ),
                    if (widget.calories != null)
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    AppColors.primary.withValues(alpha: 0.4),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            '${widget.calories!.round()} kcal',
                            style: AppTextStyles.labelSmall.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleMedium.copyWith(
                              color: AppColors.textPrimary(context))),
                      const Spacer(),
                      Row(
                        children: [
                          if (widget.readyInMinutes != null) ...[
                            const Icon(Icons.schedule,
                                size: 13, color: AppColors.accent),
                            const SizedBox(width: 4),
                            Text('${widget.readyInMinutes} min',
                                style: AppTextStyles.bodySmall.copyWith(
                                    color:
                                        AppColors.textSecondary(context))),
                          ],
                          if (widget.readyInMinutes != null &&
                              widget.servings != null)
                            Container(
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              width: 3,
                              height: 3,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.textHint(context),
                              ),
                            ),
                          if (widget.servings != null) ...[
                            const Icon(Icons.people_outline,
                                size: 13, color: AppColors.accent),
                            const SizedBox(width: 4),
                            Text('${widget.servings}',
                                style: AppTextStyles.bodySmall.copyWith(
                                    color:
                                        AppColors.textSecondary(context))),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage(BuildContext context) {
    if (widget.image != null && widget.image!.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: widget.image!,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        placeholder: (_, _a) => Container(
          color: AppColors.surface(context),
          child: const Center(
            child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                    color: AppColors.primary, strokeWidth: 2)),
          ),
        ),
        errorWidget: (_, _a, _b) => _placeholder(context),
      );
    }
    return _placeholder(context);
  }

  Widget _placeholder(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: AppColors.surface(context),
      child: Icon(Icons.restaurant,
          color: AppColors.textHint(context), size: 36),
    );
  }
}
