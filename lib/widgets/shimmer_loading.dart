import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../constants/app_colors.dart';

/// Shimmer placeholder grid.
class ShimmerLoading extends StatelessWidget {
  final int itemCount;
  const ShimmerLoading({super.key, this.itemCount = 6});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, childAspectRatio: 0.72,
        crossAxisSpacing: 14, mainAxisSpacing: 14),
      itemCount: itemCount,
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor: AppColors.card(context),
        highlightColor: AppColors.surface(context),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.card(context),
            borderRadius: BorderRadius.circular(20)),
          child: Column(children: [
            Expanded(flex: 3, child: Container(
              decoration: BoxDecoration(color: AppColors.surface(context),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20))))),
            Expanded(flex: 2, child: Padding(padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(height: 14, width: double.infinity,
                  decoration: BoxDecoration(color: AppColors.surface(context), borderRadius: BorderRadius.circular(4))),
                const SizedBox(height: 8),
                Container(height: 14, width: 80,
                  decoration: BoxDecoration(color: AppColors.surface(context), borderRadius: BorderRadius.circular(4))),
                const Spacer(),
                Row(children: [
                  Container(height: 12, width: 50,
                    decoration: BoxDecoration(color: AppColors.surface(context), borderRadius: BorderRadius.circular(4))),
                  const SizedBox(width: 12),
                  Container(height: 12, width: 30,
                    decoration: BoxDecoration(color: AppColors.surface(context), borderRadius: BorderRadius.circular(4))),
                ]),
              ]))),
          ]),
        ),
      ),
    );
  }
}

/// Shimmer for detail page.
class ShimmerDetailLoading extends StatelessWidget {
  const ShimmerDetailLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.card(context),
      highlightColor: AppColors.surface(context),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(height: 260, decoration: BoxDecoration(
            color: AppColors.card(context), borderRadius: BorderRadius.circular(20))),
          const SizedBox(height: 20),
          Container(height: 28, width: 240, decoration: BoxDecoration(
            color: AppColors.card(context), borderRadius: BorderRadius.circular(6))),
          const SizedBox(height: 12),
          Row(children: List.generate(3, (_) => Container(
            height: 30, width: 80, margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(color: AppColors.card(context), borderRadius: BorderRadius.circular(15))))),
          const SizedBox(height: 24),
          Container(height: 180, decoration: BoxDecoration(
            color: AppColors.card(context), borderRadius: BorderRadius.circular(16))),
          const SizedBox(height: 24),
          Container(height: 20, width: 140, decoration: BoxDecoration(
            color: AppColors.card(context), borderRadius: BorderRadius.circular(4))),
          const SizedBox(height: 12),
          ...List.generate(5, (_) => Padding(padding: const EdgeInsets.only(bottom: 10),
            child: Container(height: 16, width: double.infinity, decoration: BoxDecoration(
              color: AppColors.card(context), borderRadius: BorderRadius.circular(4))))),
        ]),
      ),
    );
  }
}
