import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../data/weather_dummy_data.dart';
import '../models/weather_data.dart';
import '../services/app_settings_service.dart';
import '../services/auth_local_service.dart';
import '../services/weather_alert_settings_service.dart';
import '../utils/weather_advice.dart';
import '../utils/weather_alert_helper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isGuest = false;
  String userName = 'Pengguna';
  bool hasShownWeatherNotification = false;

  @override
  void initState() {
    super.initState();
    _loadUserStatus();
  }

  Future<void> _loadUserStatus() async {
    final guestStatus = await AuthLocalService.isGuestMode();
    final savedName = await AuthLocalService.getUserName();

    if (!mounted) return;

    setState(() {
      isGuest = guestStatus;
      userName = guestStatus ? 'Pengguna' : savedName;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || hasShownWeatherNotification) return;

      hasShownWeatherNotification = true;

      final appSettings = await AppSettingsService.getSettings();

      if (!appSettings.showPopupInfo || appSettings.dataSaver) {
        return;
      }

      final alertSettings = await WeatherAlertSettingsService.getSettings();

      final content = getWeatherNotificationBySettings(
        weather: weatherCities[0],
        settings: alertSettings,
      );

      if (!mounted || content == null) return;

      _showWeatherNotification(content);
    });
  }

  void _showWeatherNotification(WeatherNotificationContent content) {
    showDialog(
      context: context,
      builder: (context) {
        final bool isDark = Theme.of(context).brightness == Brightness.dark;

        return AlertDialog(
          backgroundColor:
              isDark ? const Color(0xFF1E293B) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Row(
            children: [
              const Icon(
                Icons.notifications_active_rounded,
                color: primaryBlue,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  content.title,
                  style: TextStyle(
                    color: isDark ? Colors.white : darkText,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            content.message,
            style: TextStyle(
              color: isDark ? const Color(0xFFCBD5E1) : softText,
              fontSize: 13,
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                'Mengerti',
                style: TextStyle(
                  color: primaryBlue,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _openProtectedPage(String routeName) {
    if (isGuest) {
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    Navigator.pushNamed(context, routeName);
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

  Color _recommendationBg(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF422006)
        : const Color(0xFFFFF8F0);
  }

  Color _recommendationBorder(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF92400E)
        : const Color(0xFFFFC98B);
  }

  Color _recommendationText(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFFDE68A)
        : const Color(0xFFB45309);
  }

  @override
  Widget build(BuildContext context) {
    final WeatherData currentWeather = weatherCities[0];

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
                          'Halo, $userName',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _textColor(context),
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${currentWeather.city}, ${currentWeather.country} • Senin, 09.00',
                          style: TextStyle(
                            color: _softTextColor(context),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      _openProtectedPage('/profile');
                    },
                    borderRadius: BorderRadius.circular(50),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFF1E293B)
                            : const Color(0xFFDCEBFA),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person_outline,
                        size: 22,
                        color: primaryBlue,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // CARD CUACA UTAMA
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF38BDF8),
                      Color(0xFF2563EB),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: primaryBlue.withOpacity(0.22),
                      blurRadius: 18,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Cuaca Saat Ini',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${currentWeather.temperature}°C',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Transform.translate(
                          offset: const Offset(-8, -8),
                          child: const _CloudSunIcon(size: 86),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      currentWeather.condition,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Terasa seperti ${currentWeather.temperature + 3}°C',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _WeatherMiniInfo(
                            title: 'Kelembapan',
                            value: '${currentWeather.humidity}%',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _WeatherMiniInfo(
                            title: 'Angin',
                            value: '${currentWeather.windSpeed} km/j',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _WeatherMiniInfo(
                            title: 'Tekanan',
                            value: '${currentWeather.pressure} hPa',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              Text(
                'Cuaca Per Jam',
                style: TextStyle(
                  color: _textColor(context),
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: _HourlyCard(
                      time: '09.00',
                      icon: Icons.wb_sunny_rounded,
                      iconColor: const Color(0xFFFFB703),
                      temp: '${currentWeather.temperature}°',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _HourlyCard(
                      time: '12.00',
                      icon: Icons.wb_sunny_rounded,
                      iconColor: const Color(0xFFFFB703),
                      temp: '${currentWeather.temperature + 2}°',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _HourlyCard(
                      time: '15.00',
                      customIcon: const _SmallCloudSunIcon(),
                      temp: '${currentWeather.temperature - 1}°',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _HourlyCard(
                      time: '18.00',
                      icon: Icons.cloud,
                      iconColor: const Color(0xFFB8C7D9),
                      temp: '${currentWeather.temperature - 3}°',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              Text(
                'Rekomendasi',
                style: TextStyle(
                  color: _textColor(context),
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 14),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: _recommendationBg(context),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: _recommendationBorder(context),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb_rounded,
                      color: _recommendationText(context),
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            getDashboardRecommendationTitle(currentWeather),
                            style: TextStyle(
                              color: _recommendationText(context),
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            getDashboardRecommendationMessage(currentWeather),
                            style: TextStyle(
                              color: _recommendationText(context),
                              fontSize: 12,
                              height: 1.4,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // BOTTOM NAVIGATION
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
                      isActive: true,
                      onTap: () {},
                    ),
                    _BottomNavItem(
                      icon: Icons.search,
                      label: 'Search',
                      onTap: () {
                        _openProtectedPage('/search');
                      },
                    ),
                    _BottomNavItem(
                      icon: Icons.grid_view_rounded,
                      label: 'Forecast',
                      onTap: () {
                        _openProtectedPage('/forecast');
                      },
                    ),
                    _BottomNavItem(
                      icon: Icons.person_outline,
                      label: 'Profile',
                      onTap: () {
                        _openProtectedPage('/profile');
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

class _WeatherMiniInfo extends StatelessWidget {
  final String title;
  final String value;

  const _WeatherMiniInfo({
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _HourlyCard extends StatelessWidget {
  final String time;
  final IconData? icon;
  final Color? iconColor;
  final Widget? customIcon;
  final String temp;

  const _HourlyCard({
    required this.time,
    required this.temp,
    this.icon,
    this.iconColor,
    this.customIcon,
  });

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
    return Container(
      height: 102,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: _cardColor(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _borderColor(context),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            time,
            style: TextStyle(
              color: _softTextColor(context),
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          customIcon ??
              Icon(
                icon,
                color: iconColor,
                size: 25,
              ),
          Text(
            temp,
            style: TextStyle(
              color: _textColor(context),
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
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

class _CloudSunIcon extends StatelessWidget {
  final double size;

  const _CloudSunIcon({
    this.size = 80,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.75,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: size * 0.06,
            top: size * 0.04,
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
            left: size * 0.27,
            top: size * 0.00,
            child: Container(
              width: size * 0.44,
              height: size * 0.44,
              decoration: const BoxDecoration(
                color: Color(0xFFE6EEF7),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: size * 0.10,
            top: size * 0.25,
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
            top: size * 0.25,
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
            top: size * 0.38,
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

class _SmallCloudSunIcon extends StatelessWidget {
  const _SmallCloudSunIcon();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 32,
      height: 24,
      child: _CloudSunIcon(size: 36),
    );
  }
}