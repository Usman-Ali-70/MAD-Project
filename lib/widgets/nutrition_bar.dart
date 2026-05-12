import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

/// Animated horizontal nutrition bar.
class NutritionBar extends StatefulWidget {
  final String label;
  final double value;
  final String unit;
  final double maxValue;
  final Color color;

  const NutritionBar({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    this.maxValue = 100,
    required this.color,
  });

  @override
  State<NutritionBar> createState() => _NutritionBarState();
}

class _NutritionBarState extends State<NutritionBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fill;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        duration: const Duration(milliseconds: 1200), vsync: this);
    _fill = Tween<double>(
      begin: 0,
      end: (widget.value / widget.maxValue).clamp(0.0, 1.0),
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(widget.label,
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.textSecondary(context))),
              Text('${widget.value.toStringAsFixed(1)} ${widget.unit}',
                  style: AppTextStyles.bodySmall.copyWith(
                      color: widget.color, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 6),
          AnimatedBuilder(
            animation: _fill,
            builder: (context, _) => Container(
              height: 8,
              decoration: BoxDecoration(
                color: AppColors.surface(context),
                borderRadius: BorderRadius.circular(4)),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: _fill.value,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      widget.color.withValues(alpha: 0.6), widget.color]),
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: [BoxShadow(
                      color: widget.color.withValues(alpha: 0.3),
                      blurRadius: 6, offset: const Offset(0, 2))]),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
