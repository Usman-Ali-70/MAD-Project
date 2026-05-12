import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import 'main_screen.dart';

/// Animated splash screen with logo, branding, and smooth transition.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoCtrl;
  late AnimationController _textCtrl;
  late AnimationController _loaderCtrl;
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _textOpacity;
  late Animation<Offset> _textSlide;
  late Animation<double> _loaderOpacity;

  @override
  void initState() {
    super.initState();
    _logoCtrl = AnimationController(
        duration: const Duration(milliseconds: 1200), vsync: this);
    _logoScale = Tween<double>(begin: 0.4, end: 1.0).animate(
        CurvedAnimation(parent: _logoCtrl, curve: Curves.elasticOut));
    _logoOpacity = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
        parent: _logoCtrl,
        curve: const Interval(0, 0.4, curve: Curves.easeIn)));

    _textCtrl = AnimationController(
        duration: const Duration(milliseconds: 800), vsync: this);
    _textOpacity = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _textCtrl, curve: Curves.easeIn));
    _textSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(
            CurvedAnimation(parent: _textCtrl, curve: Curves.easeOutCubic));

    _loaderCtrl = AnimationController(
        duration: const Duration(milliseconds: 500), vsync: this);
    _loaderOpacity = Tween<double>(begin: 0, end: 1).animate(_loaderCtrl);

    _runSequence();
  }

  Future<void> _runSequence() async {
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    _logoCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    _textCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    _loaderCtrl.forward();
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const MainScreen(),
        transitionDuration: const Duration(milliseconds: 700),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _logoCtrl.dispose();
    _textCtrl.dispose();
    _loaderCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration:
            BoxDecoration(gradient: AppColors.splashGradient(context)),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 3),
              // Logo
              AnimatedBuilder(
                animation: _logoCtrl,
                builder: (_, child) => Opacity(
                  opacity: _logoOpacity.value,
                  child: Transform.scale(
                      scale: _logoScale.value, child: child),
                ),
                child: Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.primaryGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.35),
                        blurRadius: 40,
                        spreadRadius: 8,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/logo.png',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                          Icons.restaurant_menu,
                          size: 56,
                          color: Colors.white),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 36),
              // Title
              SlideTransition(
                position: _textSlide,
                child: FadeTransition(
                  opacity: _textOpacity,
                  child: Column(
                    children: [
                      ShaderMask(
                        shaderCallback: (bounds) =>
                            AppColors.primaryGradient.createShader(bounds),
                        child: Text('NutriChef',
                            style: AppTextStyles.displayLarge
                                .copyWith(color: Colors.white, fontSize: 42)),
                      ),
                      const SizedBox(height: 10),
                      Text('Your Recipe & Nutrition Guide',
                          style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textSecondary(context),
                              letterSpacing: 1.5)),
                    ],
                  ),
                ),
              ),
              const Spacer(flex: 2),
              // Loader
              FadeTransition(
                opacity: _loaderOpacity,
                child: Column(
                  children: [
                    const SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                            color: AppColors.primary, strokeWidth: 2.5)),
                    const SizedBox(height: 16),
                    Text('Loading recipes...',
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.textHint(context))),
                  ],
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
