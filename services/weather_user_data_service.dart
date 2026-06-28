import 'package:shared_preferences/shared_preferences.dart';

class WeatherUserDataService {
  static const String _favoriteCitiesKey = 'favorite_cities';
  static const String _searchHistoryKey = 'search_history';

  static Future<List<String>> getFavoriteCities() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_favoriteCitiesKey) ?? [];
  }

  static Future<bool> isFavoriteCity(String city) async {
    final favorites = await getFavoriteCities();
    return favorites.contains(city);
  }

  static Future<void> toggleFavoriteCity(String city) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavoriteCities();

    if (favorites.contains(city)) {
      favorites.remove(city);
    } else {
      favorites.add(city);
    }

    await prefs.setStringList(_favoriteCitiesKey, favorites);
  }

  static Future<void> addSearchHistory(String city) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await getSearchHistory();

    history.remove(city);
    history.insert(0, city);

    if (history.length > 10) {
      history.removeRange(10, history.length);
    }

    await prefs.setStringList(_searchHistoryKey, history);
  }

  static Future<List<String>> getSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_searchHistoryKey) ?? [];
  }

  static Future<void> clearSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_searchHistoryKey);
  }
}