import 'package:weather_app/models/city_model.dart';
import 'package:weather_app/models/forecast_model.dart';

class WeatherModel {
  final CityModel city;
  final DateTime date;
  final String timezone;
  final bool isDay;
  final double temp, feelsLike;
  final int code;
  final num? humidity, pressure, wind, direction, gusts, cloud, precipitation;
  final List<HourModel> hours;
  final List<DayModel> days;
  final AirModel? air;
  final bool cached, loadingAir;

  String get cityName => city.name;
  double get maxTemp => days.first.maxTemp;
  double get minTemp => days.first.minTemp;
  List<HourModel> get upcoming => hours
      .skipWhile((h) => h.time.isBefore(date.copyWith(minute: 0)))
      .take(24)
      .toList();
  List<HourModel> forDay(DayModel day) =>
      hours.where((h) => h.time.copyWith(hour: 0) == day.date).toList();

  WeatherModel._(
    this.city,
    this.timezone,
    this.hours,
    this.days,
    this.air,
    this.cached,
    this.loadingAir,
    Map<String, dynamic> current,
  ) : date = cityTime(current['time']),
      isDay = current['is_day'] == 1,
      temp = (current['temperature_2m'] as num).toDouble(),
      feelsLike = (current['apparent_temperature'] as num).toDouble(),
      code = current['weather_code'],
      humidity = current['relative_humidity_2m'],
      pressure = current['pressure_msl'],
      wind = current['wind_speed_10m'],
      direction = current['wind_direction_10m'],
      gusts = current['wind_gusts_10m'],
      cloud = current['cloud_cover'],
      precipitation = current['precipitation'];

  factory WeatherModel.fromJson(
    Map<String, dynamic> json, {
    required CityModel city,
    bool cached = false,
    bool loadingAir = false,
  }) {
    final hourly = json['hourly'], daily = json['daily'], air = json['air'];
    final days = List.generate(
      daily['time'].length,
      (i) => DayModel.fromJson(daily, i),
    );
    final hours = List.generate(
      hourly['time'].length,
      (i) => HourModel.fromJson(hourly, i),
    );
    final weather = WeatherModel._(
      city,
      json['timezone'],
      hours,
      days,
      air is Map<String, dynamic> && air['us_aqi'] is num
          ? AirModel.fromJson(air)
          : null,
      cached,
      loadingAir,
      json['current'],
    );
    if (days.isEmpty || weather.upcoming.isEmpty) {
      throw const FormatException('Empty forecast');
    }
    return weather;
  }
}
