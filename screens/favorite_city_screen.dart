import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../data/weather_dummy_data.dart';
import '../services/auth_local_service.dart';
import '../services/weather_user_data_service.dart';

class FavoriteCityScreen extends StatefulWidget {
  const FavoriteCityScreen({super.key});

  @override
  State<FavoriteCityScreen> createState() => _FavoriteCityScreenState();
}

class _FavoriteCityScreenState extends State<FavoriteCityScreen> {
  bool isLoading = true;
  List<String> favoriteCities = [];

  @override
  void initState() {
    super.initState();
    _checkAccessAndLoadData();
  }

  Future<void> _checkAccessAndLoadData() async {
    final isGuest = await AuthLocalService.isGuestMode();

    if (!mounted) return;

    if (isGuest) {
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    final favorites = await WeatherUserDataService.getFavoriteCities();

    if (!mounted) return;

    setState(() {
      favoriteCities = favorites;
      isLoading = false;
    });
  }

  Future<void> _toggleFavorite(String city) async {
    await WeatherUserDataService.toggleFavoriteCity(city);

    final favorites = await WeatherUserDataService.getFavoriteCities();

    if (!mounted) return;

    setState(() {
      favoriteCities = favorites;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          favoriteCities.contains(city)
              ? '$city ditambahkan ke favorit'
              : '$city dihapus dari favorit',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Color _backgroundColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF0F172A)
        : const Color(0xFFF1F6FF);
  }

  Color _cardColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF1E293B)
        : Colors.white;
  }

  Color _textColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : darkText;
  }

  Color _softTextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFCBD5E1)
        : softText;
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: _backgroundColor(context),
        body: const Center(
          child: CircularProgressIndicator(
            color: primaryBlue,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: _backgroundColor(context),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Header(
                title: 'Kota Favorit',
                subtitle: 'Pilih kota yang sering kamu pantau',
              ),

              const SizedBox(height: 28),

              Column(
                children: weatherCities.map((weather) {
                  final bool isFavorite = favoriteCities.contains(weather.city);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        _toggleFavorite(weather.city);
                      },
                      child: Container(
                        height: 58,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: _cardColor(context),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                    ? const Color(0xFF334155)
                                    : const Color(0xFFDCE8F8),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isFavorite
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              color: isFavorite
                                  ? const Color(0xFFFFB703)
                                  : _softTextColor(context),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                weather.city,
                                style: TextStyle(
                                  color: _textColor(context),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Text(
                              '${weather.temperature}°C',
                              style: const TextStyle(
                                color: primaryBlue,
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 12),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? const Color(0xFF1E293B)
                      : const Color(0xFFEFFDF8),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  favoriteCities.isEmpty
                      ? 'Belum ada kota favorit.'
                      : 'Kota favorit: ${favoriteCities.join(', ')}',
                  style: const TextStyle(
                    color: Color(0xFF047857),
                    fontSize: 12,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String title;
  final String subtitle;

  const _Header({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: () {
            Navigator.pop(context);
          },
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Icon(
              Icons.arrow_back_rounded,
              color: isDark ? Colors.white : darkText,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: isDark ? Colors.white : darkText,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  color: isDark ? const Color(0xFFCBD5E1) : softText,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}