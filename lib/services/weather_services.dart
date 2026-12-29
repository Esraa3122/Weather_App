import 'package:dio/dio.dart';
import 'package:weather_app/models/city_model.dart';

class WeatherServices {
  final Dio dio;
  WeatherServices(this.dio);

  Future<List<CityModel>> searchCities(String name, String language) async {
    final response = await dio.get(
      'https://geocoding-api.open-meteo.com/v1/search',
      queryParameters: {
        'name': name,
        'count': 8,
        'language': language,
        'format': 'json',
      },
    );
    final cities = response.data['results'] as List? ?? [];
    return cities.map((json) => CityModel.fromJson(json)).toList();
  }

  Map<String, String> _coordinates(CityModel city) => {
    'latitude': city.latitude.toStringAsFixed(2),
    'longitude': city.longitude.toStringAsFixed(2),
    'timezone': 'auto',
  };

  Future<Map<String, dynamic>> getCurrentWeather({
    required CityModel city,
  }) async {
    final response = await dio.get(
      'https://api.open-meteo.com/v1/forecast',
      queryParameters: {
        ..._coordinates(city),
        'current':
            'temperature_2m,relative_humidity_2m,apparent_temperature,is_day,precipitation,weather_code,cloud_cover,pressure_msl,wind_speed_10m,wind_direction_10m,wind_gusts_10m',
        'hourly':
            'temperature_2m,precipitation_probability,weather_code,is_day,visibility,uv_index,wind_speed_10m',
        'daily':
            'weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset,uv_index_max,precipitation_probability_max,wind_speed_10m_max',
        'forecast_days': 7,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>?> getAirQuality(CityModel city) async {
    try {
      final response = await dio.get(
        'https://air-quality-api.open-meteo.com/v1/air-quality',
        queryParameters: {
          ..._coordinates(city),
          'current': 'us_aqi,pm2_5,pm10',
          'timezone': 'auto',
        },
      );
      final current = response.data['current'];
      if (current is! Map<String, dynamic> || current['us_aqi'] is! num) {
        return null;
      }
      return current;
    } catch (_) {
      // A missing air-quality reading should not hide the weather.
      return null;
    }
  }
}
