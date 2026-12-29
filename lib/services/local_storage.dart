import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/models/city_model.dart';
import 'package:weather_app/models/weather_model.dart';

class LocalStorage {
  final SharedPreferences preferences;
  LocalStorage(this.preferences);

  CityModel? _city(String? value) {
    try {
      return value == null ? null : CityModel.fromJson(jsonDecode(value));
    } catch (_) {
      return null;
    }
  }

  CityModel get lastCity =>
      _city(preferences.getString('lastCity')) ?? popularCities.first;
  List<CityModel> get favorites =>
      (preferences.getStringList('favorites') ?? [])
          .map(_city)
          .whereType<CityModel>()
          .toList();

  Future<bool> saveFavorites(List<CityModel> cities) =>
      preferences.setStringList(
        'favorites',
        cities
            .where((c) => !c.device)
            .map((c) => jsonEncode(c.toJson()))
            .toList(),
      );

  WeatherModel? readForecast(CityModel city) {
    if (city.device) return null;
    try {
      final value = preferences.getString('forecast.${city.id}');
      if (value != null) {
        return WeatherModel.fromJson(
          jsonDecode(value),
          city: city,
          cached: true,
        );
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  Future<void> saveForecast(CityModel city, Map<String, dynamic> json) async {
    if (city.device) return;
    final ids = preferences.getStringList('recent') ?? [];
    ids.remove(city.id);
    ids.insert(0, city.id);
    await preferences.setString('lastCity', jsonEncode(city.toJson()));
    await preferences.setString('forecast.${city.id}', jsonEncode(json));
    if (ids.length > 6) {
      await preferences.remove('forecast.${ids.removeLast()}');
    }
    await preferences.setStringList('recent', ids);
  }
}
