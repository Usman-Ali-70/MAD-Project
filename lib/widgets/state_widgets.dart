import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

/// Reusable empty-state widget with icon, title, subtitle, and optional CTA.
class EmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? buttonLabel;
  final VoidCallback? onButtonTap;

  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.buttonLabel,
    this.onButtonTap,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surface(context).withValues(alpha: 0.5),
              ),
              child: Icon(icon, size: 48, color: AppColors.textHint(context)),
            ),
            const SizedBox(height: 24),
            Text(title,
                textAlign: TextAlign.center,
                style: AppTextStyles.headlineMedium
                    .copyWith(color: AppColors.textPrimary(context))),
            const SizedBox(height: 8),
            Text(subtitle,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textHint(context), height: 1.5)),
            if (buttonLabel != null && onButtonTap != null) ...[
              const SizedBox(height: 24),
              GradientButton(label: buttonLabel!, onTap: onButtonTap!),
            ],
          ],
        ),
        ),
      ),
    );
  }
}

/// Reusable error-state widget with retry support.
class ErrorStateWidget extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final bool isNoInternet;

  const ErrorStateWidget({
    super.key,
    required this.message,
    required this.onRetry,
    this.isNoInternet = false,
  });

  @override
  Widget build(BuildContext context) {
    final icon = isNoInternet ? Icons.wifi_off_rounded : Icons.cloud_off_rounded;
    final title = isNoInternet ? 'No Internet Connection' : 'Something went wrong';
    final subtitle = isNoInternet
        ? 'Please check your Wi-Fi or mobile data and try again.'
        : message;

    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.error.withValues(alpha: 0.1),
                  border: Border.all(
                      color: AppColors.error.withValues(alpha: 0.3), width: 2),
                ),
                child: Icon(icon, size: 44, color: AppColors.error),
              ),
              const SizedBox(height: 24),
              Text(title,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.headlineMedium
                      .copyWith(color: AppColors.textPrimary(context))),
              const SizedBox(height: 8),
              Text(subtitle,
                  textAlign: TextAlign.center,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.textHint(context), height: 1.5)),
              const SizedBox(height: 24),
              GradientButton(
                  label: 'Try Again',
                  icon: Icons.refresh_rounded,
                  onTap: onRetry),
            ],
          ),
        ),
      ),
    );
  }
}

/// Gradient button with press animation.
class GradientButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;

  const GradientButton({
    super.key,
    required this.label,
    this.icon,
    required this.onTap,
  });

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton> {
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
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, color: Colors.white, size: 18),
                const SizedBox(width: 8),
              ],
              Text(widget.label,
                  style:
                      AppTextStyles.labelLarge.copyWith(color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }
}
