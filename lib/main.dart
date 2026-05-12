import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/recipe_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NutriChefApp());
}

class NutriChefApp extends StatelessWidget {
  const NutriChefApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => RecipeProvider()),
        ChangeNotifierProvider(create: (_) {
          final p = FavoritesProvider();
          p.loadFavorites();
          return p;
        }),
        ChangeNotifierProvider(create: (_) {
          final p = SettingsProvider();
          p.loadSettings();
          return p;
        }),
        ChangeNotifierProvider(create: (_) {
          final p = ThemeProvider();
          p.loadTheme();
          return p;
        }),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'NutriChef',
            debugShowCheckedModeBanner: false,
            themeMode: themeProvider.themeMode,

            // ── Dark Theme ──────────────────────────────────────────
            darkTheme: ThemeData(
              brightness: Brightness.dark,
              scaffoldBackgroundColor: const Color(0xFF0D1B2A),
              primaryColor: const Color(0xFFFF6B35),
              colorScheme: const ColorScheme.dark(
                primary: Color(0xFFFF6B35),
                secondary: Color(0xFFFFAB40),
                surface: Color(0xFF1B2838),
              ),
              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.transparent,
                elevation: 0,
              ),
              dialogTheme: DialogThemeData(
                backgroundColor: const Color(0xFF1B2838),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              snackBarTheme: SnackBarThemeData(
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),

            // ── Light Theme ─────────────────────────────────────────
            theme: ThemeData(
              brightness: Brightness.light,
              scaffoldBackgroundColor: const Color(0xFFF5F6FA),
              primaryColor: const Color(0xFFFF6B35),
              colorScheme: const ColorScheme.light(
                primary: Color(0xFFFF6B35),
                secondary: Color(0xFFFFAB40),
                surface: Colors.white,
              ),
              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.transparent,
                elevation: 0,
                foregroundColor: Color(0xFF1A1A2E),
              ),
              dialogTheme: DialogThemeData(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              snackBarTheme: SnackBarThemeData(
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),

            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
