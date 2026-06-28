import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../data/forecast_dummy_data.dart';
import '../data/weather_dummy_data.dart';
import '../models/weather_data.dart';
import '../services/auth_local_service.dart';
import '../services/weather_alert_settings_service.dart';

class WeatherAlertScreen extends StatefulWidget {
  const WeatherAlertScreen({super.key});

  @override
  State<WeatherAlertScreen> createState() => _WeatherAlertScreenState();
}

class _WeatherAlertScreenState extends State<WeatherAlertScreen> {
  bool isCheckingGuest = true;
  bool isLoadingSettings = true;

  WeatherAlertSettings settings = WeatherAlertSettings(
    rainAlert: true,
    extremeTempAlert: true,
    dailySummary: false,
    windAlert: false,
  );

  @override
  void initState() {
    super.initState();
    _checkAccessAndLoadSettings();
  }

  Future<void> _checkAccessAndLoadSettings() async {
    final isGuest = await AuthLocalService.isGuestMode();

    if (!mounted) return;

    if (isGuest) {
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    final savedSettings = await WeatherAlertSettingsService.getSettings();

    if (!mounted) return;

    setState(() {
      settings = savedSettings;
      isCheckingGuest = false;
      isLoadingSettings = false;
    });
  }

  Future<void> _saveSettings() async {
    await WeatherAlertSettingsService.saveSettings(settings);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pengaturan notifikasi berhasil disimpan'),
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.pop(context);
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
    if (isCheckingGuest || isLoadingSettings) {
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
    final forecastList = generateWeeklyForecast(currentWeather);

    final rainForecast = forecastList
        .where((item) => item.condition.toLowerCase().contains('hujan'))
        .toList();

    final hotForecast = forecastList.where((item) => item.maxTemp >= 33).toList();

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
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(30),
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Icon(
                        Icons.arrow_back_rounded,
                        color: _textColor(context),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Peringatan Cuaca',
                          style: TextStyle(
                            color: _textColor(context),
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Aktifkan notifikasi penting',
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

              if (rainForecast.isNotEmpty)
                _AlertPreviewCard(
                  title: 'Potensi Hujan ${rainForecast.first.day}',
                  message:
                      'Hujan ringan diperkirakan pada ${rainForecast.first.day}.',
                  lightBackgroundColor: const Color(0xFFFFF1F2),
                  darkBackgroundColor: const Color(0xFF4C0519),
                  lightBorderColor: const Color(0xFFFECACA),
                  darkBorderColor: const Color(0xFF881337),
                  lightTextColor: const Color(0xFFBE123C),
                  darkTextColor: const Color(0xFFFDA4AF),
                )
              else
                const _AlertPreviewCard(
                  title: 'Cuaca Relatif Aman',
                  message: 'Belum ada potensi hujan dalam prakiraan terdekat.',
                  lightBackgroundColor: Color(0xFFEFFDF8),
                  darkBackgroundColor: Color(0xFF064E3B),
                  lightBorderColor: Color(0xFFBBF7D0),
                  darkBorderColor: Color(0xFF047857),
                  lightTextColor: Color(0xFF047857),
                  darkTextColor: Color(0xFFA7F3D0),
                ),

              const SizedBox(height: 14),

              if (hotForecast.isNotEmpty)
                _AlertPreviewCard(
                  title: 'Suhu Tinggi',
                  message:
                      'Suhu siang hari dapat mencapai ${hotForecast.first.maxTemp}°C.',
                  lightBackgroundColor: const Color(0xFFFFFBEB),
                  darkBackgroundColor: const Color(0xFF422006),
                  lightBorderColor: const Color(0xFFFDE68A),
                  darkBorderColor: const Color(0xFF92400E),
                  lightTextColor: const Color(0xFFB45309),
                  darkTextColor: const Color(0xFFFDE68A),
                )
              else
                const _AlertPreviewCard(
                  title: 'Suhu Normal',
                  message: 'Suhu harian masih dalam kondisi cukup aman.',
                  lightBackgroundColor: Color(0xFFEFF6FF),
                  darkBackgroundColor: Color(0xFF1E3A8A),
                  lightBorderColor: Color(0xFFBFDBFE),
                  darkBorderColor: Color(0xFF1D4ED8),
                  lightTextColor: Color(0xFF1D4ED8),
                  darkTextColor: Color(0xFFBFDBFE),
                ),

              const SizedBox(height: 28),

              Text(
                'Pengaturan Notifikasi',
                style: TextStyle(
                  color: _textColor(context),
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 14),

              _NotificationSwitchTile(
                title: 'Notifikasi hujan',
                value: settings.rainAlert,
                onChanged: (value) {
                  setState(() {
                    settings = settings.copyWith(rainAlert: value);
                  });
                },
              ),

              const SizedBox(height: 12),

              _NotificationSwitchTile(
                title: 'Notifikasi suhu ekstrem',
                value: settings.extremeTempAlert,
                onChanged: (value) {
                  setState(() {
                    settings = settings.copyWith(extremeTempAlert: value);
                  });
                },
              ),

              const SizedBox(height: 12),

              _NotificationSwitchTile(
                title: 'Ringkasan cuaca harian',
                value: settings.dailySummary,
                onChanged: (value) {
                  setState(() {
                    settings = settings.copyWith(dailySummary: value);
                  });
                },
              ),

              const SizedBox(height: 12),

              _NotificationSwitchTile(
                title: 'Peringatan angin kencang',
                value: settings.windAlert,
                onChanged: (value) {
                  setState(() {
                    settings = settings.copyWith(windAlert: value);
                  });
                },
              ),

              const SizedBox(height: 26),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _saveSettings,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Simpan Pengaturan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _AlertPreviewCard extends StatelessWidget {
  final String title;
  final String message;
  final Color lightBackgroundColor;
  final Color darkBackgroundColor;
  final Color lightBorderColor;
  final Color darkBorderColor;
  final Color lightTextColor;
  final Color darkTextColor;

  const _AlertPreviewCard({
    required this.title,
    required this.message,
    required this.lightBackgroundColor,
    required this.darkBackgroundColor,
    required this.lightBorderColor,
    required this.darkBorderColor,
    required this.lightTextColor,
    required this.darkTextColor,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
      decoration: BoxDecoration(
        color: isDark ? darkBackgroundColor : lightBackgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? darkBorderColor : lightBorderColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: isDark ? darkTextColor : lightTextColor,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(
              color: isDark ? darkTextColor : lightTextColor,
              fontSize: 12,
              height: 1.4,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationSwitchTile extends StatelessWidget {
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _NotificationSwitchTile({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFDCE8F8),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: isDark ? Colors.white : darkText,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Switch(
            value: value,
            activeColor: primaryBlue,
            activeTrackColor: primaryBlue.withOpacity(0.35),
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFFCBD5E1),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}