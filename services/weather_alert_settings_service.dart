import 'package:shared_preferences/shared_preferences.dart';

class WeatherAlertSettings {
  final bool rainAlert;
  final bool extremeTempAlert;
  final bool dailySummary;
  final bool windAlert;

  WeatherAlertSettings({
    required this.rainAlert,
    required this.extremeTempAlert,
    required this.dailySummary,
    required this.windAlert,
  });

  WeatherAlertSettings copyWith({
    bool? rainAlert,
    bool? extremeTempAlert,
    bool? dailySummary,
    bool? windAlert,
  }) {
    return WeatherAlertSettings(
      rainAlert: rainAlert ?? this.rainAlert,
      extremeTempAlert: extremeTempAlert ?? this.extremeTempAlert,
      dailySummary: dailySummary ?? this.dailySummary,
      windAlert: windAlert ?? this.windAlert,
    );
  }
}

class WeatherAlertSettingsService {
  static const String _rainAlertKey = 'weather_alert_rain';
  static const String _extremeTempAlertKey = 'weather_alert_extreme_temp';
  static const String _dailySummaryKey = 'weather_alert_daily_summary';
  static const String _windAlertKey = 'weather_alert_wind';

  static Future<WeatherAlertSettings> getSettings() async {
    final prefs = await SharedPreferences.getInstance();

    return WeatherAlertSettings(
      rainAlert: prefs.getBool(_rainAlertKey) ?? true,
      extremeTempAlert: prefs.getBool(_extremeTempAlertKey) ?? true,
      dailySummary: prefs.getBool(_dailySummaryKey) ?? false,
      windAlert: prefs.getBool(_windAlertKey) ?? false,
    );
  }

  static Future<void> saveSettings(WeatherAlertSettings settings) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(_rainAlertKey, settings.rainAlert);
    await prefs.setBool(_extremeTempAlertKey, settings.extremeTempAlert);
    await prefs.setBool(_dailySummaryKey, settings.dailySummary);
    await prefs.setBool(_windAlertKey, settings.windAlert);
  }
}