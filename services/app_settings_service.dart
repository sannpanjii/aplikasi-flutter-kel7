import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettingsData {
  final bool darkMode;
  final String language;
  final String temperatureUnit;
  final bool autoDetectLocation;
  final bool autoRefresh;
  final bool dataSaver;
  final bool showPopupInfo;

  AppSettingsData({
    required this.darkMode,
    required this.language,
    required this.temperatureUnit,
    required this.autoDetectLocation,
    required this.autoRefresh,
    required this.dataSaver,
    required this.showPopupInfo,
  });

  AppSettingsData copyWith({
    bool? darkMode,
    String? language,
    String? temperatureUnit,
    bool? autoDetectLocation,
    bool? autoRefresh,
    bool? dataSaver,
    bool? showPopupInfo,
  }) {
    return AppSettingsData(
      darkMode: darkMode ?? this.darkMode,
      language: language ?? this.language,
      temperatureUnit: temperatureUnit ?? this.temperatureUnit,
      autoDetectLocation: autoDetectLocation ?? this.autoDetectLocation,
      autoRefresh: autoRefresh ?? this.autoRefresh,
      dataSaver: dataSaver ?? this.dataSaver,
      showPopupInfo: showPopupInfo ?? this.showPopupInfo,
    );
  }
}

class AppSettingsService {
  static const String _darkModeKey = 'app_dark_mode';
  static const String _languageKey = 'app_language';
  static const String _temperatureUnitKey = 'app_temperature_unit';
  static const String _autoDetectLocationKey = 'app_auto_detect_location';
  static const String _autoRefreshKey = 'app_auto_refresh';
  static const String _dataSaverKey = 'app_data_saver';
  static const String _showPopupInfoKey = 'app_show_popup_info';

  static final ValueNotifier<ThemeMode> themeModeNotifier =
      ValueNotifier<ThemeMode>(ThemeMode.light);

  static Future<AppSettingsData> getSettings() async {
    final prefs = await SharedPreferences.getInstance();

    return AppSettingsData(
      darkMode: prefs.getBool(_darkModeKey) ?? false,
      language: prefs.getString(_languageKey) ?? 'Indonesia',
      temperatureUnit: prefs.getString(_temperatureUnitKey) ?? 'Celsius',
      autoDetectLocation: prefs.getBool(_autoDetectLocationKey) ?? true,
      autoRefresh: prefs.getBool(_autoRefreshKey) ?? true,
      dataSaver: prefs.getBool(_dataSaverKey) ?? false,
      showPopupInfo: prefs.getBool(_showPopupInfoKey) ?? true,
    );
  }

  static Future<void> saveSettings(AppSettingsData settings) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(_darkModeKey, settings.darkMode);
    await prefs.setString(_languageKey, settings.language);
    await prefs.setString(_temperatureUnitKey, settings.temperatureUnit);
    await prefs.setBool(_autoDetectLocationKey, settings.autoDetectLocation);
    await prefs.setBool(_autoRefreshKey, settings.autoRefresh);
    await prefs.setBool(_dataSaverKey, settings.dataSaver);
    await prefs.setBool(_showPopupInfoKey, settings.showPopupInfo);

    themeModeNotifier.value =
        settings.darkMode ? ThemeMode.dark : ThemeMode.light;
  }

  static Future<void> loadThemeMode() async {
    final settings = await getSettings();

    themeModeNotifier.value =
        settings.darkMode ? ThemeMode.dark : ThemeMode.light;
  }
}