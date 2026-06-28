import 'package:flutter/material.dart';

import 'screens/about_contact_screen.dart';
import 'screens/app_settings_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/favorite_city_screen.dart';
import 'screens/forecast_screen.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/profile_settings_screen.dart';
import 'screens/search_city_screen.dart';
import 'screens/search_history_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/weather_alert_screen.dart';
import 'services/app_settings_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSettingsService.loadThemeMode();

  runApp(const SkyCastApp());
}

class SkyCastApp extends StatelessWidget {
  const SkyCastApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AppSettingsService.themeModeNotifier,
      builder: (context, themeMode, child) {
        return MaterialApp(
          title: 'SkyCast',
          debugShowCheckedModeBanner: false,
          themeMode: themeMode,
          theme: ThemeData(
            brightness: Brightness.light,
            fontFamily: 'Roboto',
            useMaterial3: true,
            scaffoldBackgroundColor: const Color(0xFFF1F6FF),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF2563EB),
              brightness: Brightness.light,
            ),
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            fontFamily: 'Roboto',
            useMaterial3: true,
            scaffoldBackgroundColor: const Color(0xFF0F172A),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF38BDF8),
              brightness: Brightness.dark,
            ),
          ),
          initialRoute: '/',
          routes: {
            '/': (context) => const SplashScreen(),
            '/onboarding': (context) => const OnboardingScreen(),
            '/login': (context) => const LoginScreen(),
            '/register': (context) => const RegisterScreen(),
            '/home': (context) => const HomeScreen(),
            '/search': (context) => const SearchCityScreen(),
            '/forecast': (context) => const ForecastScreen(),
            '/profile': (context) => const ProfileSettingsScreen(),
            '/favorite-city': (context) => const FavoriteCityScreen(),
            '/search-history': (context) => const SearchHistoryScreen(),
            '/weather-alert': (context) => const WeatherAlertScreen(),
            '/app-settings': (context) => const AppSettingsScreen(),
            '/about': (context) => const AboutContactScreen(),
          },
        );
      },
    );
  }
}