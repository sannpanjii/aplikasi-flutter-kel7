import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../data/forecast_dummy_data.dart';
import '../data/weather_dummy_data.dart';
import '../models/weather_data.dart';
import '../services/auth_local_service.dart';

class ForecastScreen extends StatefulWidget {
  const ForecastScreen({super.key});

  @override
  State<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends State<ForecastScreen> {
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

  Color _borderColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF334155)
        : const Color(0xFFDCE8F8);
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
    if (isCheckingGuest) {
      return Scaffold(
        backgroundColor: _backgroundColor(context),
        body: const Center(
          child: CircularProgressIndicator(
            color: primaryBlue,
          ),
        ),
      );
    }

    final WeatherData currentWeather = weatherCities[0];
    final List<ForecastWeatherData> forecastList =
        generateWeeklyForecast(currentWeather);

    return Scaffold(
      backgroundColor: _backgroundColor(context),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Prakiraan 7 Hari',
                          style: TextStyle(
                            color: _textColor(context),
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Pantau rencana harianmu',
                          style: TextStyle(
                            color: _softTextColor(context),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? const Color(0xFF1E293B)
                          : const Color(0xFFDCEBFA),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              Column(
                children: forecastList.map((forecast) {
                  return _ForecastCard(forecast: forecast);
                }).toList(),
              ),

              const SizedBox(height: 44),

              Container(
                height: 64,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: _cardColor(context),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: _borderColor(context),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.07),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    _BottomNavItem(
                      icon: Icons.home_outlined,
                      label: 'Home',
                      onTap: () {
                        Navigator.pushReplacementNamed(context, '/home');
                      },
                    ),
                    _BottomNavItem(
                      icon: Icons.search,
                      label: 'Search',
                      onTap: () {
                        Navigator.pushReplacementNamed(context, '/search');
                      },
                    ),
                    _BottomNavItem(
                      icon: Icons.grid_view_rounded,
                      label: 'Forecast',
                      isActive: true,
                      onTap: () {},
                    ),
                    _BottomNavItem(
                      icon: Icons.person_outline,
                      label: 'Profile',
                      onTap: () {
                        Navigator.pushReplacementNamed(context, '/profile');
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ForecastCard extends StatelessWidget {
  final ForecastWeatherData forecast;

  const _ForecastCard({
    required this.forecast,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFDCE8F8),
        ),
      ),
      child: Row(
        children: [
          _ForecastIcon(condition: forecast.condition),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  forecast.day,
                  style: TextStyle(
                    color: isDark ? Colors.white : darkText,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  forecast.condition,
                  style: TextStyle(
                    color: isDark ? const Color(0xFFCBD5E1) : softText,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${forecast.maxTemp}° / ${forecast.minTemp}°',
            style: const TextStyle(
              color: primaryBlue,
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _ForecastIcon extends StatelessWidget {
  final String condition;

  const _ForecastIcon({
    required this.condition,
  });

  @override
  Widget build(BuildContext context) {
    final lowerCondition = condition.toLowerCase();

    if (lowerCondition.contains('hujan')) {
      return const SizedBox(
        width: 42,
        height: 36,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 3,
              top: 0,
              child: Icon(
                Icons.cloud_rounded,
                size: 34,
                color: Color(0xFFC7D5E4),
              ),
            ),
            Positioned(
              left: 8,
              top: 26,
              child: Text(
                '///',
                style: TextStyle(
                  color: Color(0xFF0EA5E9),
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (lowerCondition == 'cerah' || lowerCondition.contains('panas')) {
      return const SizedBox(
        width: 42,
        height: 36,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Icon(
            Icons.wb_sunny_rounded,
            size: 30,
            color: Color(0xFFFFB703),
          ),
        ),
      );
    }

    if (lowerCondition.contains('cerah berawan')) {
      return const _SmallCloudSunIcon();
    }

    return const SizedBox(
      width: 42,
      height: 36,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Icon(
          Icons.cloud_rounded,
          size: 34,
          color: Color(0xFFC7D5E4),
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _BottomNavItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color activeColor = primaryBlue;
    final Color inactiveColor =
        Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFFCBD5E1)
            : softText;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isActive ? activeColor : inactiveColor,
              size: 22,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isActive ? activeColor : inactiveColor,
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmallCloudSunIcon extends StatelessWidget {
  const _SmallCloudSunIcon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 42,
      height: 36,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            top: 5,
            child: Container(
              width: 22,
              height: 22,
              decoration: const BoxDecoration(
                color: Color(0xFFFFB703),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: 14,
            top: 5,
            child: Container(
              width: 26,
              height: 24,
              decoration: const BoxDecoration(
                color: Color(0xFFE6EEF7),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: 4,
            top: 20,
            child: Container(
              width: 36,
              height: 16,
              decoration: BoxDecoration(
                color: const Color(0xFFE6EEF7),
                borderRadius: BorderRadius.circular(22),
              ),
            ),
          ),
        ],
      ),
    );
  }
}