import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../providers/settings_provider.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _calorieCtrl;
  late TextEditingController _allergiesCtrl;
  String _selectedDiet = 'None';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final s = context.read<SettingsProvider>();
    _nameCtrl = TextEditingController(text: s.userName);
    _calorieCtrl = TextEditingController(text: s.dailyCalorieGoal);
    _allergiesCtrl = TextEditingController(text: s.allergies);
    _selectedDiet = s.dietaryPreference;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _calorieCtrl.dispose();
    _allergiesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    await context.read<SettingsProvider>().saveSettings(
          userName: _nameCtrl.text.trim(),
          dailyCalorieGoal: _calorieCtrl.text.trim(),
          dietaryPreference: _selectedDiet,
          allergies: _allergiesCtrl.text.trim(),
        );

    setState(() => _isSaving = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Text('Settings saved!',
                style: AppTextStyles.bodyMedium.copyWith(color: Colors.white)),
          ]),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold(context),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.35),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child:
                          const Icon(Icons.settings_rounded, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Settings',
                            style: AppTextStyles.displayMedium
                                .copyWith(color: AppColors.textPrimary(context))),
                        Text('Personalize your experience',
                            style: AppTextStyles.bodySmall
                                .copyWith(color: AppColors.textHint(context))),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ── Appearance ──────────────────────────────────────────────
              _sectionLabel(context, 'APPEARANCE'),
              const SizedBox(height: 10),
              _buildThemeCard(context),

              const SizedBox(height: 24),

              // ── Profile ─────────────────────────────────────────────────
              _sectionLabel(context, 'PROFILE'),
              const SizedBox(height: 10),
              _buildProfileCard(context),

              const SizedBox(height: 24),

              // ── About ────────────────────────────────────────────────────
              _sectionLabel(context, 'ABOUT'),
              const SizedBox(height: 10),
              _buildAboutCard(context),

              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        text,
        style: AppTextStyles.labelSmall.copyWith(
          color: AppColors.textHint(context),
          letterSpacing: 1.4,
          fontSize: 11,
        ),
      ),
    );
  }

  // ── Theme Card ─────────────────────────────────────────────────────────────

  Widget _buildThemeCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Consumer<ThemeProvider>(
        builder: (context, theme, _) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: _cardDecoration(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _cardHeader(
                    context, Icons.palette_outlined, 'Theme', 'Choose your display mode'),
                const SizedBox(height: 20),
                Row(
                  children: [
                    _themeOption(
                      context: context,
                      icon: Icons.dark_mode_rounded,
                      label: 'Dark',
                      isSelected: theme.themeMode == ThemeMode.dark,
                      onTap: () => theme.setTheme(ThemeMode.dark),
                    ),
                    const SizedBox(width: 10),
                    _themeOption(
                      context: context,
                      icon: Icons.light_mode_rounded,
                      label: 'Light',
                      isSelected: theme.themeMode == ThemeMode.light,
                      onTap: () => theme.setTheme(ThemeMode.light),
                    ),
                    const SizedBox(width: 10),
                    _themeOption(
                      context: context,
                      icon: Icons.phone_android_rounded,
                      label: 'System',
                      isSelected: theme.themeMode == ThemeMode.system,
                      onTap: () => theme.setTheme(ThemeMode.system),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _themeOption({
    required BuildContext context,
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            gradient: isSelected ? AppColors.primaryGradient : null,
            color: isSelected ? null : AppColors.surface(context),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? Colors.transparent
                  : AppColors.dividerColor(context),
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Column(
            children: [
              Icon(icon,
                  size: 24,
                  color: isSelected
                      ? Colors.white
                      : AppColors.textSecondary(context)),
              const SizedBox(height: 6),
              Text(label,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: isSelected
                        ? Colors.white
                        : AppColors.textSecondary(context),
                    fontWeight:
                        isSelected ? FontWeight.w700 : FontWeight.w500,
                  )),
            ],
          ),
        ),
      ),
    );
  }

  // ── Profile Form Card ──────────────────────────────────────────────────────

  Widget _buildProfileCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: _cardDecoration(context),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _cardHeader(
                  context, Icons.person_outline_rounded, 'Profile', 'Your personal information'),
              const SizedBox(height: 24),

              _field(
                context,
                controller: _nameCtrl,
                label: 'Full Name',
                hint: 'e.g. Usman Ali',
                icon: Icons.badge_outlined,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Name is required';
                  if (v.trim().length < 2) return 'At least 2 characters';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              _field(
                context,
                controller: _calorieCtrl,
                label: 'Daily Calorie Goal',
                hint: 'e.g. 2000',
                icon: Icons.local_fire_department_outlined,
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Calorie goal is required';
                  final n = int.tryParse(v.trim());
                  if (n == null) return 'Enter a valid number';
                  if (n < 500 || n > 10000) return 'Must be between 500 – 10,000';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              Text('Dietary Preference',
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.textSecondary(context))),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.inputFill(context),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: AppColors.dividerColor(context), width: 0.5),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedDiet,
                    isExpanded: true,
                    dropdownColor: AppColors.card(context),
                    icon: const Icon(Icons.keyboard_arrow_down_rounded,
                        color: AppColors.accent),
                    style: AppTextStyles.bodyMedium
                        .copyWith(color: AppColors.textPrimary(context)),
                    items: SettingsProvider.dietaryOptions
                        .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedDiet = v);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),

              _field(
                context,
                controller: _allergiesCtrl,
                label: 'Allergies / Notes',
                hint: 'e.g. Peanuts, Shellfish',
                icon: Icons.warning_amber_outlined,
                maxLines: 2,
              ),
              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: _SaveButton(isSaving: _isSaving, onTap: _save),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── About Card ─────────────────────────────────────────────────────────────

  Widget _buildAboutCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: _cardDecoration(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset('assets/images/logo.png',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                            Icons.restaurant_menu,
                            color: Colors.white,
                            size: 22)),
                  ),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShaderMask(
                      shaderCallback: (b) =>
                          AppColors.primaryGradient.createShader(b),
                      child: Text('NutriChef',
                          style: AppTextStyles.headlineLarge
                              .copyWith(color: Colors.white)),
                    ),
                    Text('Recipe & Nutrition Guide',
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.textHint(context))),
                  ],
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surface(context),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: AppColors.dividerColor(context), width: 0.5),
                  ),
                  child: Text('v1.0.0',
                      style: AppTextStyles.labelSmall
                          .copyWith(color: AppColors.textHint(context))),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Divider(color: AppColors.dividerColor(context), height: 1),
            const SizedBox(height: 18),
            _aboutRow(context, Icons.restaurant_menu_outlined, 'Powered by',
                'Spoonacular REST API'),
            const SizedBox(height: 12),
            _aboutRow(context, Icons.palette_outlined, 'Built with',
                'Flutter + Provider'),
            const SizedBox(height: 12),
            _aboutRow(context, Icons.school_outlined, 'Purpose',
                'Academic mini-project'),
          ],
        ),
      ),
    );
  }

  Widget _aboutRow(
      BuildContext context, IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.accent),
        const SizedBox(width: 10),
        Text('$label  ',
            style:
                AppTextStyles.bodySmall.copyWith(color: AppColors.textHint(context))),
        Text(value,
            style: AppTextStyles.bodySmall
                .copyWith(color: AppColors.textSecondary(context))),
      ],
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  BoxDecoration _cardDecoration(BuildContext context) {
    return BoxDecoration(
      color: AppColors.card(context),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.dividerColor(context), width: 0.5),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.1),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  Widget _cardHeader(
      BuildContext context, IconData icon, String title, String subtitle) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(13),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: AppTextStyles.headlineMedium
                    .copyWith(color: AppColors.textPrimary(context))),
            Text(subtitle,
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.textHint(context))),
          ],
        ),
      ],
    );
  }

  Widget _field(
    BuildContext context, {
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: AppTextStyles.bodySmall
                .copyWith(color: AppColors.textSecondary(context))),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          style: AppTextStyles.bodyMedium
              .copyWith(color: AppColors.textPrimary(context)),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.textHint(context)),
            prefixIcon: Icon(icon, color: AppColors.accent, size: 20),
            filled: true,
            fillColor: AppColors.inputFill(context),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                    color: AppColors.dividerColor(context), width: 0.5)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                    const BorderSide(color: AppColors.primary, width: 1.5)),
            errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                    const BorderSide(color: AppColors.error, width: 1)),
            focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                    const BorderSide(color: AppColors.error, width: 1.5)),
            errorStyle:
                AppTextStyles.bodySmall.copyWith(color: AppColors.error),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }
}

class _SaveButton extends StatefulWidget {
  final bool isSaving;
  final VoidCallback onTap;
  const _SaveButton({required this.isSaving, required this.onTap});

  @override
  State<_SaveButton> createState() => _SaveButtonState();
}

class _SaveButtonState extends State<_SaveButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        if (!widget.isSaving) setState(() => _pressed = true);
      },
      onTapUp: (_) {
        if (!widget.isSaving) {
          setState(() => _pressed = false);
          widget.onTap();
        }
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.35),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Center(
            child: widget.isSaving
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2.5))
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.save_rounded,
                          color: Colors.white, size: 20),
                      const SizedBox(width: 10),
                      Text('Save Settings',
                          style: AppTextStyles.labelLarge
                              .copyWith(color: Colors.white)),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
