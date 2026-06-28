import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/weather_data.dart';
import '../services/auth_local_service.dart';
import '../utils/weather_advice.dart';

class DetailWeatherScreen extends StatefulWidget {
  final WeatherData weather;

  const DetailWeatherScreen({
    super.key,
    required this.weather,
  });

  @override
  State<DetailWeatherScreen> createState() => _DetailWeatherScreenState();
}

class _DetailWeatherScreenState extends State<DetailWeatherScreen> {
  bool isCheckingGuest = true;

  @override
  void initState() {
    super.initState();
    _checkAccess();
  }

  Future<void> _checkAccess() async {
    final isGuest = await AuthLocalService.isGuestMode();

    if (!mounted) return;

    if (isGuest) {
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    setState(() {
      isCheckingGuest = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isCheckingGuest) {
      return const Scaffold(
        backgroundColor: Color(0xFF38BDF8),
        body: Center(
          child: CircularProgressIndicator(
            color: Colors.white,
          ),
        ),
      );
    }

    final WeatherData weather = widget.weather;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF38BDF8),
              Color(0xFF2563EB),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
            child: Column(
              children: [
                // TOP BAR
                Row(
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(30),
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'Detail Cuaca',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 34),
                  ],
                ),

                const SizedBox(height: 32),

                Text(
                  '${weather.city}, ${weather.country}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 24),

                const _CloudSunIcon(size: 96),

                const SizedBox(height: 18),

                Text(
                  '${weather.temperature}°C',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 58,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  weather.condition,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 40),

                // CARD DETAIL INFO
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 24,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? const Color(0xFF1E293B)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          _WeatherDetailItem(
                            title: 'Feels Like',
                            value: '${weather.temperature + 3}°C',
                          ),
                          _WeatherDetailItem(
                            title: 'UV Index',
                            value: _getUvIndex(weather.temperature),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      Row(
                        children: [
                          const _WeatherDetailItem(
                            title: 'Visibility',
                            value: '10 km',
                          ),
                          _WeatherDetailItem(
                            title: 'Humidity',
                            value: '${weather.humidity}%',
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      Row(
                        children: [
                          _WeatherDetailItem(
                            title: 'Wind Speed',
                            value: '${weather.windSpeed} km/j',
                          ),
                          _WeatherDetailItem(
                            title: 'Pressure',
                            value: '${weather.pressure} hPa',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                _WeatherAdviceCard(weather: weather),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getUvIndex(int temperature) {
    if (temperature >= 36) {
      return '9 / Ekstrem';
    }

    if (temperature >= 34) {
      return '8 / Tinggi';
    }

    if (temperature >= 32) {
      return '6 / Sedang';
    }

    if (temperature <= 24) {
      return '3 / Rendah';
    }

    return '5 / Sedang';
  }
}

class _WeatherAdviceCard extends StatelessWidget {
  final WeatherData weather;

  const _WeatherAdviceCard({
    required this.weather,
  });

  Color _getBackgroundColor(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final condition = weather.condition.toLowerCase();

    if (condition.contains('hujan')) {
      return isDark ? const Color(0xFF0C4A6E) : const Color(0xFFE0F2FE);
    }

    if (weather.temperature >= 34) {
      return isDark ? const Color(0xFF4C0519) : const Color(0xFFFFF1F2);
    }

    if (weather.temperature >= 32) {
      return isDark ? const Color(0xFF422006) : const Color(0xFFFFF8F0);
    }

    if (weather.windSpeed >= 16) {
      return isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9);
    }

    if (weather.humidity >= 80) {
      return isDark ? const Color(0xFF064E3B) : const Color(0xFFEFFDF8);
    }

    if (weather.temperature <= 24) {
      return isDark ? const Color(0xFF1E3A8A) : const Color(0xFFEFF6FF);
    }

    return isDark ? const Color(0xFF064E3B) : const Color(0xFFEFFDF8);
  }

  Color _getTextColor(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final condition = weather.condition.toLowerCase();

    if (isDark) {
      if (condition.contains('hujan')) return const Color(0xFFBAE6FD);
      if (weather.temperature >= 34) return const Color(0xFFFDA4AF);
      if (weather.temperature >= 32) return const Color(0xFFFDE68A);
      if (weather.windSpeed >= 16) return const Color(0xFFCBD5E1);
      if (weather.humidity >= 80) return const Color(0xFFA7F3D0);
      if (weather.temperature <= 24) return const Color(0xFFBFDBFE);
      return const Color(0xFFA7F3D0);
    }

    if (condition.contains('hujan')) {
      return const Color(0xFF0369A1);
    }

    if (weather.temperature >= 34) {
      return const Color(0xFFBE123C);
    }

    if (weather.temperature >= 32) {
      return const Color(0xFFB45309);
    }

    if (weather.windSpeed >= 16) {
      return const Color(0xFF334155);
    }

    if (weather.humidity >= 80) {
      return const Color(0xFF047857);
    }

    if (weather.temperature <= 24) {
      return const Color(0xFF1D4ED8);
    }

    return const Color(0xFF047857);
  }

  IconData _getIcon() {
    final condition = weather.condition.toLowerCase();

    if (condition.contains('hujan')) {
      return Icons.umbrella_rounded;
    }

    if (weather.temperature >= 34) {
      return Icons.wb_sunny_rounded;
    }

    if (weather.temperature >= 32) {
      return Icons.local_drink_rounded;
    }

    if (weather.windSpeed >= 16) {
      return Icons.air_rounded;
    }

    if (weather.humidity >= 80) {
      return Icons.water_drop_rounded;
    }

    if (weather.temperature <= 24) {
      return Icons.ac_unit_rounded;
    }

    return Icons.check_circle_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final Color textColor = _getTextColor(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _getBackgroundColor(context),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            _getIcon(),
            color: textColor,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  getDetailWeatherAdviceTitle(weather),
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  getDetailWeatherAdviceMessage(weather),
                  style: TextStyle(
                    color: textColor,
                    fontSize: 12,
                    height: 1.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeatherDetailItem extends StatelessWidget {
  final String title;
  final String value;

  const _WeatherDetailItem({
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: isDark ? const Color(0xFFCBD5E1) : softText,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: isDark ? Colors.white : darkText,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _CloudSunIcon extends StatelessWidget {
  final double size;

  const _CloudSunIcon({
    this.size = 90,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.72,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: size * 0.08,
            top: size * 0.08,
            child: Container(
              width: size * 0.36,
              height: size * 0.36,
              decoration: const BoxDecoration(
                color: Color(0xFFFFB703),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: size * 0.28,
            top: size * 0.00,
            child: Container(
              width: size * 0.45,
              height: size * 0.45,
              decoration: const BoxDecoration(
                color: Color(0xFFE6EEF7),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: size * 0.10,
            top: size * 0.26,
            child: Container(
              width: size * 0.42,
              height: size * 0.34,
              decoration: const BoxDecoration(
                color: Color(0xFFE6EEF7),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: size * 0.48,
            top: size * 0.26,
            child: Container(
              width: size * 0.42,
              height: size * 0.34,
              decoration: const BoxDecoration(
                color: Color(0xFFE6EEF7),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: size * 0.18,
            top: size * 0.40,
            child: Container(
              width: size * 0.72,
              height: size * 0.28,
              decoration: BoxDecoration(
                color: const Color(0xFFE6EEF7),
                borderRadius: BorderRadius.circular(50),
              ),
            ),
          ),
        ],
      ),
    );
  }
}