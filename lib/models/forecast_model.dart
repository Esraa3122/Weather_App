// These timestamps already represent the city's wall clock. UTC construction
// keeps the phone's own daylight-saving rules from shifting them.
DateTime cityTime(String value) => DateTime.parse('${value}Z');

class HourModel {
  final DateTime time;
  final double temp, wind;
  final int code;
  final bool isDay;
  final num? rain, visibility, uv;
  HourModel.fromJson(Map<String, dynamic> json, int i)
    : time = cityTime(json['time'][i]),
      temp = (json['temperature_2m'][i] as num).toDouble(),
      wind = (json['wind_speed_10m'][i] as num).toDouble(),
      code = json['weather_code'][i],
      isDay = json['is_day'][i] == 1,
      rain = json['precipitation_probability']?[i],
      visibility = json['visibility']?[i],
      uv = json['uv_index']?[i];
}

class DayModel {
  final DateTime date;
  final DateTime? sunrise, sunset;
  final double maxTemp, minTemp;
  final int code;
  final num? uv, rain, wind;

  DayModel.fromJson(Map<String, dynamic> json, int i)
    : date = DateTime.parse("${json['time'][i]}T00:00Z"),
      sunrise = _optional(json['sunrise']?[i]),
      sunset = _optional(json['sunset']?[i]),
      maxTemp = (json['temperature_2m_max'][i] as num).toDouble(),
      minTemp = (json['temperature_2m_min'][i] as num).toDouble(),
      code = json['weather_code'][i],
      uv = json['uv_index_max']?[i],
      rain = json['precipitation_probability_max']?[i],
      wind = json['wind_speed_10m_max']?[i];

  static DateTime? _optional(String? value) =>
      value == null ? null : cityTime(value);
}

class AirModel {
  final int index;
  final num? pm25, pm10;
  AirModel.fromJson(Map<String, dynamic> json)
    : index = (json['us_aqi'] as num).round(),
      pm25 = json['pm2_5'],
      pm10 = json['pm10'];
}
