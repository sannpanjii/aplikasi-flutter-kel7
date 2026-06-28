import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../data/weather_dummy_data.dart';
import '../models/weather_data.dart';
import '../services/auth_local_service.dart';
import '../services/weather_user_data_service.dart';
import 'detail_weather_screen.dart';

class SearchCityScreen extends StatefulWidget {
  const SearchCityScreen({super.key});

  @override
  State<SearchCityScreen> createState() => _SearchCityScreenState();
}

class _SearchCityScreenState extends State<SearchCityScreen> {
  final TextEditingController searchController = TextEditingController();

  String keyword = '';
  bool isCheckingGuest = true;

  @override
  void initState() {
    super.initState();
    _checkAccess();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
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

  WeatherData? _findCityByName(String cityName) {
    for (final weather in weatherCities) {
      if (weather.city.toLowerCase() == cityName.toLowerCase().trim()) {
        return weather;
      }
    }

    return null;
  }

  Future<void> _useCurrentLocation() async {
    final WeatherData currentLocationWeather = weatherCities.firstWhere(
      (weather) => weather.city.toLowerCase() == 'medan',
      orElse: () => weatherCities.first,
    );

    await WeatherUserDataService.addSearchHistory(currentLocationWeather.city);

    if (!mounted) return;

    setState(() {
      searchController.text = currentLocationWeather.city;
      keyword = currentLocationWeather.city;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Lokasi saat ini digunakan: ${currentLocationWeather.city}, ${currentLocationWeather.country}',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _submitSearch(String value) async {
    final weather = _findCityByName(value);

    if (weather == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kota tidak ditemukan di data dummy'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    await _openDetail(weather);
  }

  Future<void> _openDetail(WeatherData weather) async {
    await WeatherUserDataService.addSearchHistory(weather.city);

    if (!mounted) return;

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

    final filteredCities = weatherCities.where((weather) {
      return weather.city.toLowerCase().contains(keyword.toLowerCase());
    }).toList();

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
                          'Cari Kota',
                          style: TextStyle(
                            color: _textColor(context),
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Temukan cuaca berdasarkan lokasi',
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
                    decoration: const BoxDecoration(
                      color: Color(0xFFDCEBFA),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // SEARCH FIELD
              TextField(
                controller: searchController,
                onChanged: (value) {
                  setState(() {
                    keyword = value;
                  });
                },
                onSubmitted: _submitSearch,
                textInputAction: TextInputAction.search,
                style: TextStyle(
                  color: _textColor(context),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  hintText: 'Cari kota...',
                  hintStyle: TextStyle(
                    color: _softTextColor(context),
                    fontSize: 13,
                  ),
                  suffixIcon: IconButton(
                    onPressed: () {
                      _submitSearch(searchController.text);
                    },
                    icon: const Icon(
                      Icons.search_rounded,
                      color: primaryBlue,
                    ),
                  ),
                  filled: true,
                  fillColor: _cardColor(context),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 17,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: _borderColor(context),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: primaryBlue,
                      width: 1.4,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // BUTTON LOKASI
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _useCurrentLocation,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0EA5E9),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Gunakan Lokasi Saat Ini',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 22),

              Text(
                'Hasil Pencarian',
                style: TextStyle(
                  color: _textColor(context),
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 14),

              if (filteredCities.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: _cardColor(context),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: _borderColor(context),
                    ),
                  ),
                  child: Text(
                    'Kota tidak ditemukan',
                    style: TextStyle(
                      color: _softTextColor(context),
                      fontSize: 13,
                    ),
                  ),
                )
              else
                Column(
                  children: filteredCities.map((weather) {
                    return _CityWeatherCard(
                      weather: weather,
                      onTap: () {
                        _openDetail(weather);
                      },
                    );
                  }).toList(),
                ),

              const SizedBox(height: 44),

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
                      onTap: () {
                        Navigator.pushReplacementNamed(context, '/home');
                      },
                    ),
                    _BottomNavItem(
                      icon: Icons.search,
                      label: 'Search',
                      isActive: true,
                      onTap: () {},
                    ),
                    _BottomNavItem(
                      icon: Icons.grid_view_rounded,
                      label: 'Forecast',
                      onTap: () {
                        Navigator.pushReplacementNamed(context, '/forecast');
                      },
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

class _CityWeatherCard extends StatelessWidget {
  final WeatherData weather;
  final VoidCallback onTap;

  const _CityWeatherCard({
    required this.weather,
    required this.onTap,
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
      margin: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: _cardColor(context),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: _borderColor(context),
            ),
          ),
          child: Row(
            children: [
              const _SmallCloudSunIcon(),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      weather.city,
                      style: TextStyle(
                        color: _textColor(context),
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      weather.country,
                      style: TextStyle(
                        color: _softTextColor(context),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${weather.temperature}°C',
                style: const TextStyle(
                  color: primaryBlue,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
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
      height: 30,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            top: 4,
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
            top: 2,
            child: Container(
              width: 25,
              height: 25,
              decoration: const BoxDecoration(
                color: Color(0xFFE6EEF7),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: 4,
            top: 16,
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