import 'dart:math';

import '../models/weather_data.dart';

int _seedFromCity(String city) {
  final today = DateTime.now();

  int seed = today.year + today.month + today.day;

  for (final code in city.codeUnits) {
    seed += code * 31;
  }

  return seed;
}

int _randomNumber({
  required String city,
  required int min,
  required int max,
  int extraSeed = 0,
}) {
  final random = Random(_seedFromCity(city) + extraSeed);
  return min + random.nextInt(max - min + 1);
}

String _conditionByTemperature({
  required String city,
  required int temperature,
}) {
  if (temperature >= 35) {
    return 'Panas Terik';
  }

  if (temperature >= 32) {
    final conditions = [
      'Cerah',
      'Cerah Berawan',
    ];

    final index = _randomNumber(
      city: city,
      min: 0,
      max: conditions.length - 1,
      extraSeed: 10,
    );

    return conditions[index];
  }

  if (temperature >= 28) {
    final conditions = [
      'Cerah Berawan',
      'Berawan',
    ];

    final index = _randomNumber(
      city: city,
      min: 0,
      max: conditions.length - 1,
      extraSeed: 20,
    );

    return conditions[index];
  }

  final conditions = [
    'Hujan Ringan',
    'Berawan',
  ];

  final index = _randomNumber(
    city: city,
    min: 0,
    max: conditions.length - 1,
    extraSeed: 30,
  );

  return conditions[index];
}

String _iconByCondition(String condition) {
  final lowerCondition = condition.toLowerCase();

  if (lowerCondition.contains('panas')) {
    return '☀️';
  }

  if (lowerCondition == 'cerah') {
    return '☀️';
  }

  if (lowerCondition.contains('hujan')) {
    return '🌧️';
  }

  if (lowerCondition.contains('berawan')) {
    return '⛅';
  }

  return '☁️';
}

WeatherData _generateWeather({
  required String city,
  required String country,
  required int minTemp,
  required int maxTemp,
}) {
  final temperature = _randomNumber(
    city: city,
    min: minTemp,
    max: maxTemp,
  );

  final condition = _conditionByTemperature(
    city: city,
    temperature: temperature,
  );

  return WeatherData(
    city: city,
    country: country,
    temperature: temperature,
    condition: condition,
    humidity: _randomNumber(
      city: city,
      min: 60,
      max: 86,
      extraSeed: 40,
    ),
    windSpeed: _randomNumber(
      city: city,
      min: 6,
      max: 18,
      extraSeed: 50,
    ),
    pressure: _randomNumber(
      city: city,
      min: 1008,
      max: 1016,
      extraSeed: 60,
    ),
    icon: _iconByCondition(condition),
  );
}

final List<WeatherData> weatherCities = [
  _generateWeather(
    city: 'Medan',
    country: 'Indonesia',
    minTemp: 30,
    maxTemp: 36,
  ),
  _generateWeather(
    city: 'Jakarta',
    country: 'Indonesia',
    minTemp: 29,
    maxTemp: 36,
  ),
  _generateWeather(
    city: 'Bandung',
    country: 'Indonesia',
    minTemp: 22,
    maxTemp: 29,
  ),
  _generateWeather(
    city: 'Surabaya',
    country: 'Indonesia',
    minTemp: 31,
    maxTemp: 37,
  ),
  _generateWeather(
    city: 'Yogyakarta',
    country: 'Indonesia',
    minTemp: 27,
    maxTemp: 34,
  ),
];