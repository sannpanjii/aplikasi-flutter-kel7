import '../models/weather_data.dart';
import '../services/weather_alert_settings_service.dart';

class WeatherNotificationContent {
  final String title;
  final String message;

  WeatherNotificationContent({
    required this.title,
    required this.message,
  });
}

WeatherNotificationContent? getWeatherNotificationBySettings({
  required WeatherData weather,
  required WeatherAlertSettings settings,
}) {
  final condition = weather.condition.toLowerCase();

  if (settings.rainAlert && condition.contains('hujan')) {
    return WeatherNotificationContent(
      title: 'Peringatan Hujan',
      message:
          'Cuaca di ${weather.city} sedang ${weather.condition}. Jangan lupa membawa payung atau jas hujan.',
    );
  }

  if (settings.extremeTempAlert && weather.temperature >= 34) {
    return WeatherNotificationContent(
      title: weather.temperature >= 36
          ? 'Peringatan Panas Ekstrem'
          : 'Suhu Tinggi',
      message:
          'Suhu di ${weather.city} mencapai ${weather.temperature}°C. Gunakan sunscreen, minum air cukup, dan hindari terlalu lama di bawah matahari.',
    );
  }

  if (settings.windAlert && weather.windSpeed >= 16) {
    return WeatherNotificationContent(
      title: 'Peringatan Angin Kencang',
      message:
          'Kecepatan angin di ${weather.city} sekitar ${weather.windSpeed} km/j. Hati-hati saat berkendara atau beraktivitas di luar.',
    );
  }

  if (settings.dailySummary) {
    return WeatherNotificationContent(
      title: 'Ringkasan Cuaca Harian',
      message:
          '${weather.city} hari ini ${weather.condition}, suhu ${weather.temperature}°C, kelembapan ${weather.humidity}%, dan angin ${weather.windSpeed} km/j.',
    );
  }

  return null;
}