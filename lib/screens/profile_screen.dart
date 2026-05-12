import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../providers/settings_provider.dart';
import '../providers/favorites_provider.dart';
import '../helpers/page_route.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold(context),
      body: Consumer2<SettingsProvider, FavoritesProvider>(
        builder: (context, settings, favs, _) {
          final name =
              settings.userName.isNotEmpty ? settings.userName : 'Guest User';
          final initial = name[0].toUpperCase();
          final calGoal = settings.dailyCalorieGoal.isNotEmpty
              ? settings.dailyCalorieGoal
              : '—';
          final diet = settings.dietaryPreference;
          final allergies = settings.allergies;
          final favCount = favs.favoriteDetails.length;

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ── Sliver AppBar ───────────────────────────────────────────
              SliverAppBar(
                expandedHeight: 260,
                pinned: true,
                backgroundColor: AppColors.scaffold(context),
                elevation: 0,
                leading: Padding(
                  padding: const EdgeInsets.all(8),
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.card(context).withValues(alpha: 0.9),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: AppColors.dividerColor(context), width: 0.5),
                      ),
                      child: Icon(Icons.arrow_back_rounded,
                          color: AppColors.textPrimary(context), size: 20),
                    ),
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: GestureDetector(
                      onTap: () => Navigator.push(
                          context, AppPageRoute(page: const SettingsScreen())),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.edit_rounded,
                                color: Colors.white, size: 16),
                            const SizedBox(width: 6),
                            Text('Edit',
                                style: AppTextStyles.labelSmall
                                    .copyWith(color: Colors.white)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primary.withValues(alpha: 0.15),
                          AppColors.accent.withValues(alpha: 0.08),
                          AppColors.scaffold(context),
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                    child: SafeArea(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 56),
                          // Avatar circle
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0.7, end: 1.0),
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.elasticOut,
                            builder: (_, scale, child) =>
                                Transform.scale(scale: scale, child: child),
                            child: Container(
                              width: 96,
                              height: 96,
                              decoration: BoxDecoration(
                                gradient: AppColors.primaryGradient,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        AppColors.primary.withValues(alpha: 0.4),
                                    blurRadius: 24,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  initial,
                                  style: AppTextStyles.displayMedium.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(name,
                              style: AppTextStyles.headlineLarge
                                  .copyWith(color: AppColors.textPrimary(context))),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.25)),
                            ),
                            child: Text(
                              diet == 'None' ? 'No Dietary Preference' : diet,
                              style: AppTextStyles.bodySmall
                                  .copyWith(color: AppColors.primary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Stats Row ─────────────────────────────────────
                      Row(
                        children: [
                          _StatCard(
                            icon: Icons.favorite_rounded,
                            value: '$favCount',
                            label: 'Saved',
                            color: AppColors.error,
                          ),
                          const SizedBox(width: 12),
                          _StatCard(
                            icon: Icons.local_fire_department_rounded,
                            value: calGoal,
                            label: 'Cal Goal',
                            color: AppColors.calories,
                          ),
                          const SizedBox(width: 12),
                          _StatCard(
                            icon: Icons.eco_rounded,
                            value: diet == 'None' ? '—' : diet.split(' ').first,
                            label: 'Diet',
                            color: AppColors.vegan,
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // ── Info Card ─────────────────────────────────────
                      _SectionHeader(
                          icon: Icons.person_outline_rounded,
                          title: 'Personal Info'),
                      const SizedBox(height: 12),
                      _InfoCard(
                        context: context,
                        rows: [
                          _InfoRow(
                              icon: Icons.badge_outlined,
                              label: 'Full Name',
                              value: name),
                          _InfoRow(
                              icon: Icons.local_fire_department_outlined,
                              label: 'Daily Calorie Goal',
                              value: calGoal == '—'
                                  ? 'Not set'
                                  : '$calGoal kcal/day'),
                          _InfoRow(
                              icon: Icons.restaurant_menu_outlined,
                              label: 'Dietary Preference',
                              value: diet),
                          if (allergies.isNotEmpty)
                            _InfoRow(
                                icon: Icons.warning_amber_outlined,
                                label: 'Allergies / Notes',
                                value: allergies),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // ── Quick Actions ─────────────────────────────────
                      _SectionHeader(
                          icon: Icons.bolt_rounded, title: 'Quick Actions'),
                      const SizedBox(height: 12),
                      _ActionTile(
                        icon: Icons.settings_outlined,
                        title: 'Edit Profile & Settings',
                        subtitle: 'Update name, calorie goal, diet preference',
                        color: AppColors.primary,
                        onTap: () => Navigator.push(context,
                            AppPageRoute(page: const SettingsScreen())),
                      ),
                      const SizedBox(height: 10),
                      _ActionTile(
                        icon: Icons.favorite_outlined,
                        title: 'My Favorites',
                        subtitle: '$favCount saved recipe${favCount == 1 ? '' : 's'}',
                        color: AppColors.error,
                        onTap: () => Navigator.pop(context),
                      ),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  const _StatCard(
      {required this.icon,
      required this.value,
      required this.label,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(value,
                style: AppTextStyles.headlineMedium
                    .copyWith(color: color, fontWeight: FontWeight.w700),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 2),
            Text(label,
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.textHint(context), fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
        const SizedBox(width: 10),
        Text(title,
            style: AppTextStyles.headlineMedium
                .copyWith(color: AppColors.textPrimary(context))),
      ],
    );
  }
}

class _InfoRow {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow(
      {required this.icon, required this.label, required this.value});
}

class _InfoCard extends StatelessWidget {
  final BuildContext context;
  final List<_InfoRow> rows;
  const _InfoCard({required this.context, required this.rows});

  @override
  Widget build(BuildContext ctx) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card(ctx),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.dividerColor(ctx), width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: rows.asMap().entries.map((e) {
          final row = e.value;
          final last = e.key == rows.length - 1;
          return Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(row.icon,
                          color: AppColors.primary, size: 18),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(row.label,
                              style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.textHint(ctx))),
                          const SizedBox(height: 2),
                          Text(row.value,
                              style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textPrimary(ctx))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (!last)
                Divider(
                    color: AppColors.dividerColor(ctx),
                    height: 1,
                    indent: 66,
                    endIndent: 16),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _ActionTile extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  const _ActionTile(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.color,
      required this.onTap});

  @override
  State<_ActionTile> createState() => _ActionTileState();
}

class _ActionTileState extends State<_ActionTile> {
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
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.card(context),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
                color: widget.color.withValues(alpha: 0.2), width: 0.8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.07),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: widget.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(widget.icon, color: widget.color, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.title,
                        style: AppTextStyles.titleMedium
                            .copyWith(color: AppColors.textPrimary(context))),
                    const SizedBox(height: 2),
                    Text(widget.subtitle,
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.textHint(context))),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded,
                  color: AppColors.textHint(context), size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
