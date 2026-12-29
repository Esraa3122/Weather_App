import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:weather_app/cubits/settings_cubit.dart';

const blue = Color(0xff2060ee);
const ink = Color(0xff132748);
const muted = Color(0xff576c89);
const mist = Color(0xffedf3fc);

extension WeatherText on BuildContext {
  bool get ar => Localizations.localeOf(this).languageCode == 'ar';
  String tr(String english, String arabic) => ar ? arabic : english;
  String get language => tr('en', 'ar');
  String get unit =>
      select<SettingsCubit, bool>((cubit) => cubit.state.fahrenheit)
      ? '°F'
      : '°C';
  String temp(num value, {bool full = false}) {
    final degrees = unit == '°F' ? value * 1.8 + 32 : value;
    return '\u200e${degrees.round()}${full ? unit : '°'}\u200e';
  }

  String date(DateTime time, [String format = 'EEE, d MMM']) =>
      (DateFormat(format, language)..useNativeDigits = false).format(time);
  String clock(DateTime? time) => time == null ? '—' : date(time, 'HH:mm');
  String speed(num? wind) =>
      wind == null ? '—' : '${wind.round()} ${tr('km/h', 'كم/س')}';
  String condition(int code, {bool day = true}) => switch (code) {
    0 => day ? tr('Sunny', 'مشمس') : tr('Clear sky', 'سماء صافية'),
    1 => tr('Mostly clear', 'صافٍ غالبًا'),
    2 => tr('Partly cloudy', 'غائم جزئيًا'),
    3 => tr('Overcast', 'غائم'),
    45 || 48 => tr('Fog', 'ضباب'),
    51 || 53 || 55 => tr('Drizzle', 'رذاذ'),
    56 || 57 || 66 || 67 => tr('Freezing rain', 'أمطار متجمدة'),
    61 => tr('Light rain', 'أمطار خفيفة'),
    63 => tr('Rain', 'أمطار'),
    65 => tr('Heavy rain', 'أمطار غزيرة'),
    71 || 73 || 75 || 77 || 85 || 86 => tr('Snow', 'ثلوج'),
    80 || 81 || 82 => tr('Rain showers', 'زخات مطر'),
    95 || 96 || 99 => tr('Thunderstorms', 'عواصف رعدية'),
    _ => tr('Variable skies', 'طقس متغير'),
  };
  String aqi(int index) => switch (index) {
    <= 50 => tr('Good', 'جيدة'),
    <= 100 => tr('Moderate', 'متوسطة'),
    <= 150 => tr('Unhealthy for sensitive groups', 'غير صحية للفئات الحساسة'),
    <= 200 => tr('Unhealthy', 'غير صحية'),
    <= 300 => tr('Very unhealthy', 'غير صحية جدًا'),
    _ => tr('Hazardous', 'خطرة'),
  };
}

String percent(num? value) => value == null ? '—' : '${value.round()}%';
void notify(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(text), duration: const Duration(seconds: 2)),
    );
}
