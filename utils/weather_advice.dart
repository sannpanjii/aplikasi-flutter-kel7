import '../models/weather_data.dart';

String getDashboardRecommendationTitle(WeatherData weather) {
  final condition = weather.condition.toLowerCase();

  if (condition.contains('hujan')) {
    return 'Bawa payung';
  }

  if (weather.temperature >= 36) {
    return 'Panas ekstrem';
  }

  if (weather.temperature >= 34) {
    return 'Cuaca sangat terik';
  }

  if (weather.temperature >= 32) {
    return 'Cuaca panas';
  }

  if (weather.windSpeed >= 16) {
    return 'Angin kencang';
  }

  if (weather.humidity >= 80) {
    return 'Udara lembap';
  }

  if (weather.temperature <= 24) {
    return 'Cuaca sejuk';
  }

  return 'Cuaca aman';
}

String getDashboardRecommendationMessage(WeatherData weather) {
  final condition = weather.condition.toLowerCase();

  if (condition.contains('hujan')) {
    return 'Jangan lupa membawa payung atau jas hujan.';
  }

  if (weather.temperature >= 36) {
    return 'Kurangi aktivitas luar dan perbanyak minum air.';
  }

  if (weather.temperature >= 34) {
    return 'Gunakan sunscreen, topi, atau payung saat keluar.';
  }

  if (weather.temperature >= 32) {
    return 'Minum air yang cukup dan hindari panas terlalu lama.';
  }

  if (weather.windSpeed >= 16) {
    return 'Hati-hati saat berkendara atau berjalan di luar.';
  }

  if (weather.humidity >= 80) {
    return 'Gunakan pakaian nyaman karena udara cukup lembap.';
  }

  if (weather.temperature <= 24) {
    return 'Gunakan pakaian nyaman saat beraktivitas.';
  }

  return 'Cuaca cukup baik untuk aktivitas harian.';
}

String getDetailWeatherAdviceTitle(WeatherData weather) {
  final condition = weather.condition.toLowerCase();

  if (condition.contains('hujan')) {
    return 'Potensi hujan';
  }

  if (weather.temperature >= 36) {
    return 'Cuaca ekstrem panas';
  }

  if (weather.temperature >= 34) {
    return 'Cuaca sangat terik';
  }

  if (weather.temperature >= 32) {
    return 'Cuaca cukup panas';
  }

  if (weather.windSpeed >= 16) {
    return 'Angin cukup kencang';
  }

  if (weather.humidity >= 80) {
    return 'Udara cukup lembap';
  }

  if (weather.temperature <= 24) {
    return 'Cuaca sejuk';
  }

  return 'Cuaca cukup aman';
}

String getDetailWeatherAdviceMessage(WeatherData weather) {
  final condition = weather.condition.toLowerCase();

  if (condition.contains('hujan')) {
    return 'Cuaca di ${weather.city} sedang ${weather.condition}. Sebaiknya bawa payung atau jas hujan, hindari area terbuka terlalu lama, dan berhati-hati saat berkendara.';
  }

  if (weather.temperature >= 36) {
    return 'Suhu di ${weather.city} mencapai ${weather.temperature}°C. Cuaca sangat panas, gunakan sunscreen, bawa payung atau topi, minum air lebih sering, dan kurangi aktivitas terlalu lama di luar ruangan.';
  }

  if (weather.temperature >= 34) {
    return 'Suhu di ${weather.city} sekitar ${weather.temperature}°C. Cuaca terasa sangat terik, gunakan pelindung kepala, sunscreen, dan usahakan berada di tempat teduh saat siang hari.';
  }

  if (weather.temperature >= 32) {
    return 'Suhu di ${weather.city} sekitar ${weather.temperature}°C dengan kondisi ${weather.condition}. Jangan lupa minum air, gunakan pakaian ringan, dan hindari terlalu lama terkena sinar matahari langsung.';
  }

  if (weather.windSpeed >= 16) {
    return 'Kecepatan angin di ${weather.city} mencapai ${weather.windSpeed} km/j. Hati-hati saat berkendara, berjalan di luar, dan amankan barang ringan agar tidak mudah terbawa angin.';
  }

  if (weather.humidity >= 80) {
    return 'Kelembapan udara di ${weather.city} cukup tinggi yaitu ${weather.humidity}%. Udara bisa terasa gerah, jadi gunakan pakaian yang nyaman dan tetap jaga cairan tubuh.';
  }

  if (weather.temperature <= 24) {
    return 'Suhu di ${weather.city} sekitar ${weather.temperature}°C. Cuaca terasa sejuk, gunakan pakaian yang nyaman dan tetap perhatikan kondisi tubuh saat beraktivitas.';
  }

  return 'Cuaca di ${weather.city} cukup aman untuk beraktivitas di luar rumah. Tetap perhatikan perubahan cuaca dan siapkan perlengkapan seperlunya.';
}

String getWeatherNotificationTitle(WeatherData weather) {
  final condition = weather.condition.toLowerCase();

  if (condition.contains('hujan')) {
    return 'Peringatan Hujan';
  }

  if (weather.temperature >= 36) {
    return 'Peringatan Panas Ekstrem';
  }

  if (weather.temperature >= 34) {
    return 'Cuaca Sangat Terik';
  }

  if (weather.temperature >= 32) {
    return 'Cuaca Panas Hari Ini';
  }

  if (weather.windSpeed >= 16) {
    return 'Angin Kencang';
  }

  if (weather.humidity >= 80) {
    return 'Udara Lembap';
  }

  return 'Info Cuaca Hari Ini';
}

String getWeatherNotificationMessage(WeatherData weather) {
  final condition = weather.condition.toLowerCase();

  if (condition.contains('hujan')) {
    return 'Cuaca di ${weather.city} berpotensi hujan. Jangan lupa membawa payung atau jas hujan.';
  }

  if (weather.temperature >= 36) {
    return 'Suhu di ${weather.city} mencapai ${weather.temperature}°C. Kurangi aktivitas luar ruangan dan perbanyak minum air.';
  }

  if (weather.temperature >= 34) {
    return 'Suhu di ${weather.city} mencapai ${weather.temperature}°C. Cuaca sangat terik, gunakan sunscreen dan bawa payung/topi.';
  }

  if (weather.temperature >= 32) {
    return 'Suhu di ${weather.city} sekitar ${weather.temperature}°C. Minum air yang cukup dan hindari terlalu lama di bawah matahari.';
  }

  if (weather.windSpeed >= 16) {
    return 'Kecepatan angin di ${weather.city} sekitar ${weather.windSpeed} km/j. Hati-hati saat beraktivitas di luar.';
  }

  if (weather.humidity >= 80) {
    return 'Kelembapan di ${weather.city} cukup tinggi yaitu ${weather.humidity}%. Gunakan pakaian yang nyaman.';
  }

  return 'Cuaca di ${weather.city} cukup aman untuk beraktivitas hari ini.';
}

// Cadangan agar file lama yang masih memanggil fungsi ini tidak error.
String getWeatherAdviceTitle(WeatherData weather) {
  return getDetailWeatherAdviceTitle(weather);
}

String getWeatherAdviceMessage(WeatherData weather) {
  return getDetailWeatherAdviceMessage(weather);
}