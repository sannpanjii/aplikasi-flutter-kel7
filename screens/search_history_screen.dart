import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../data/weather_dummy_data.dart';
import '../models/weather_data.dart';
import '../services/auth_local_service.dart';
import '../services/weather_user_data_service.dart';
import 'detail_weather_screen.dart';

class SearchHistoryScreen extends StatefulWidget {
  const SearchHistoryScreen({super.key});

  @override
  State<SearchHistoryScreen> createState() => _SearchHistoryScreenState();
}

class _SearchHistoryScreenState extends State<SearchHistoryScreen> {
  bool isLoading = true;
  List<String> history = [];

  @override
  void initState() {
    super.initState();
    _checkAccessAndLoadHistory();
  }

  Future<void> _checkAccessAndLoadHistory() async {
    final isGuest = await AuthLocalService.isGuestMode();

    if (!mounted) return;

    if (isGuest) {
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    final savedHistory = await WeatherUserDataService.getSearchHistory();

    if (!mounted) return;

    setState(() {
      history = savedHistory;
      isLoading = false;
    });
  }

  Future<void> _clearHistory() async {
    await WeatherUserDataService.clearSearchHistory();

    if (!mounted) return;

    setState(() {
      history = [];
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Riwayat pencarian berhasil dihapus'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  WeatherData? _findWeatherByCity(String city) {
    for (final weather in weatherCities) {
      if (weather.city.toLowerCase() == city.toLowerCase()) {
        return weather;
      }
    }

    return null;
  }

  void _openCity(String city) {
    final weather = _findWeatherByCity(city);

    if (weather == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data cuaca kota tidak ditemukan'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailWeatherScreen(weather: weather),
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
                title: 'Riwayat Pencarian',
                subtitle: 'Kota yang pernah kamu buka',
              ),

              const SizedBox(height: 28),

              if (history.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: _cardColor(context),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? const Color(0xFF334155)
                          : const Color(0xFFDCE8F8),
                    ),
                  ),
                  child: Text(
                    'Belum ada riwayat pencarian.',
                    style: TextStyle(
                      color: _softTextColor(context),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else
                Column(
                  children: history.map((city) {
                    final weather = _findWeatherByCity(city);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          _openCity(city);
                        },
                        child: Container(
                          height: 58,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: _cardColor(context),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? const Color(0xFF334155)
                                  : const Color(0xFFDCE8F8),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.history_rounded,
                                color: primaryBlue,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  city,
                                  style: TextStyle(
                                    color: _textColor(context),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Text(
                                weather == null
                                    ? '-'
                                    : '${weather.temperature}°C',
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

              const SizedBox(height: 18),

              if (history.isNotEmpty)
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton(
                    onPressed: _clearHistory,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                        color: Color(0xFFDC2626),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Hapus Riwayat',
                      style: TextStyle(
                        color: Color(0xFFDC2626),
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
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