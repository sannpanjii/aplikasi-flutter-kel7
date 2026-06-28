import 'dart:math';

import '../models/weather_data.dart';

class ForecastWeatherData {
  final String day;
  final String condition;
  final int maxTemp;
  final int minTemp;
  final int humidity;
  final int windSpeed;

  ForecastWeatherData({
    required this.day,
    required this.condition,
    required this.maxTemp,
    required this.minTemp,
    required this.humidity,
    required this.windSpeed,
  });
}

int _seedFromCityAndDay(String city, int dayIndex) {
  final today = DateTime.now();

  int seed = today.year + today.month + today.day + (dayIndex * 97);

  for (final code in city.codeUnits) {
    seed += code * 31;
  }

  return seed;
}

String _getDayName(DateTime date) {
  switch (date.weekday) {
    case DateTime.monday:
      return 'Senin';
    case DateTime.tuesday:
      return 'Selasa';
    case DateTime.wednesday:
      return 'Rabu';
    case DateTime.thursday:
      return 'Kamis';
    case DateTime.friday:
      return 'Jumat';
    case DateTime.saturday:
      return 'Sabtu';
    case DateTime.sunday:
      return 'Minggu';
    default:
      return '-';
  }
}

String _conditionByForecast({
  required int maxTemp,
  required int chance,
}) {
  if (maxTemp >= 36) {
    return 'Panas Terik';
  }

  if (chance <= 18) {
    return 'Hujan Ringan';
  }

  if (maxTemp >= 33) {
    return chance <= 45 ? 'Cerah Berawan' : 'Cerah';
  }

  if (maxTemp >= 29) {
    return chance <= 50 ? 'Cerah Berawan' : 'Berawan';
  }

  if (maxTemp <= 25) {
    return chance <= 35 ? 'Hujan Ringan' : 'Berawan';
  }

  return chance <= 40 ? 'Berawan' : 'Cerah Berawan';
}

List<ForecastWeatherData> generateWeeklyForecast(WeatherData currentWeather) {
  final today = DateTime.now();

  return List.generate(7, (index) {
    final random = Random(_seedFromCityAndDay(currentWeather.city, index));

    final rawMaxTemp = currentWeather.temperature + random.nextInt(7) - 3;
    final maxTemp = rawMaxTemp.clamp(22, 38).toInt();

    final minTemp = (maxTemp - (4 + random.nextInt(4))).clamp(20, 30).toInt();

    final chance = random.nextInt(100);

    final condition = index == 0
        ? currentWeather.condition
        : _conditionByForecast(
            maxTemp: maxTemp,
            chance: chance,
          );

    return ForecastWeatherData(
      day: _getDayName(today.add(Duration(days: index))),
      condition: condition,
      maxTemp: maxTemp,
      minTemp: minTemp,
      humidity: 60 + random.nextInt(27),
      windSpeed: 6 + random.nextInt(14),
    );
  });
}