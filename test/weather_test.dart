import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/cubits/get_weather_cubit/get_weather_cubit.dart';
import 'package:weather_app/cubits/get_weather_cubit/get_weather_states.dart';
import 'package:weather_app/cubits/search_cubit.dart';
import 'package:weather_app/cubits/settings_cubit.dart';
import 'package:weather_app/main.dart';
import 'package:weather_app/models/city_model.dart';
import 'package:weather_app/models/weather_model.dart';
import 'package:weather_app/services/local_storage.dart';
import 'package:weather_app/services/weather_services.dart';

Map<String, dynamic> sample() =>
    jsonDecode(File('test/fixtures/forecast.json').readAsStringSync());

class FakeService extends WeatherServices {
  FakeService() : super(Dio());
  final first = Completer<Map<String, dynamic>>();
  bool offline = false, delay = false;
  Completer<Map<String, dynamic>?>? pendingAir;
  @override
  Future<Map<String, dynamic>?> getAirQuality(CityModel city) async =>
      pendingAir?.future;
  @override
  Future<Map<String, dynamic>> getCurrentWeather({
    required CityModel city,
  }) async {
    if (offline) throw DioException(requestOptions: RequestOptions(path: '/'));
    if (delay && city.name == 'Cairo') return first.future;
    return sample();
  }

  @override
  Future<List<CityModel>> searchCities(String name, String language) async =>
      [];
}

void main() {
  late LocalStorage storage;
  late FakeService service;
  final city = popularCities.first;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = LocalStorage(await SharedPreferences.getInstance());
    service = FakeService();
  });
  test(
    'Uses current temperature and local forecast hour, even with no AQI',
    () {
      final json = sample();
      json['current']['time'] = '2026-12-29T23:45';
      final weather = WeatherModel.fromJson(json, city: city);
      expect(weather.temp, 11.3);
      expect(weather.days, hasLength(7));
      expect(weather.upcoming, hasLength(24));
      expect(weather.upcoming.first.time.hour, 23);
      expect(weather.upcoming[1].time.day, 30);
      expect(weather.forDay(weather.days.last), hasLength(24));
      expect(weather.air, isNull);
    },
  );
  test('Handles absent sunrise and missing precipitation', () {
    final json = sample();
    json['daily']['sunrise'][0] = null;
    json['hourly']['precipitation_probability'][0] = null;
    json['air'] = {'us_aqi': 77};
    final w = WeatherModel.fromJson(json, city: city);
    expect(w.air?.index, 77);
    expect(w.days.first.sunrise, isNull);
    expect(w.hours.first.rain, isNull);
  });
  test('Rejects an empty forecast', () {
    final json = sample();
    json['daily']['time'] = [];
    expect(
      () => WeatherModel.fromJson(json, city: city),
      throwsFormatException,
    );
  });
  test(
    'Forecast is usable before the air report and late air does not cross cities',
    () async {
      final cubit = GetWeatherCubit(service, storage);
      final pending = Completer<Map<String, dynamic>?>();
      service.pendingAir = pending;
      final first = cubit.getWeather(city: city);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state, isA<SuccessGetWeatherState>());
      expect(cubit.weatherModel!.loadingAir, isTrue);
      service.pendingAir = null;
      await cubit.getWeather(city: popularCities[1]);
      pending.complete({'us_aqi': 77});
      await first;
      expect(cubit.weatherModel!.cityName, 'Cairo');
      expect(cubit.weatherModel!.loadingAir, isFalse);
      expect(cubit.weatherModel!.air, isNull);
      await cubit.close();
    },
  );
  test('A slow earlier response never replaces a newer city', () async {
    final cubit = GetWeatherCubit(service, storage);
    service.delay = true;
    final slow = cubit.getWeather(city: popularCities[1]);
    expect(cubit.state, isA<LoadingWeatherState>());
    await cubit.getWeather(city: city);
    service.first.complete(sample());
    await slow;
    expect(cubit.weatherModel!.cityName, city.name);
    expect(storage.lastCity.id, city.id);
    await cubit.close();
  });
  test(
    'Falls back to matching saved forecast but never a different city',
    () async {
      await storage.saveForecast(city, sample());
      service.offline = true;
      final cubit = GetWeatherCubit(service, storage);
      await cubit.getWeather();
      expect(cubit.state, isA<FailureWeatherState>());
      expect(cubit.weatherModel!.cached, isTrue);
      await cubit.getWeather(city: popularCities[2]);
      expect(cubit.weatherModel, isNull);
      service.offline = false;
      await cubit.getWeather();
      expect(cubit.state, isA<SuccessGetWeatherState>());
      expect(cubit.weatherModel!.cached, isFalse);
      await cubit.close();
    },
  );
  test('Cache is bounded and skips device location', () async {
    for (final place in popularCities.take(7)) {
      await storage.saveForecast(place, sample());
    }
    expect(storage.readForecast(city), isNull);
    const gps = CityModel('Here', '', 21.1, 32.7, device: true);
    await storage.saveForecast(gps, sample());
    expect(storage.lastCity.name, popularCities[6].name);
    expect(
      storage.preferences.getKeys().any((key) => key.contains(gps.id)),
      isFalse,
    );
  });
  test('Selected units, language and favorites survive a new Cubit', () async {
    final settings = SettingsCubit(storage, arabic: false)
      ..language(true)
      ..units(true)
      ..toggle(city);
    final restored = SettingsCubit(storage, arabic: false);
    expect(restored.state.arabic, isTrue);
    expect(restored.state.fahrenheit, isTrue);
    expect(restored.state.saved(city), isTrue);
    restored.toggle(city);
    expect(storage.favorites, isEmpty);
    await restored.close();
    await settings.close();
  });
  test('Arabic and English match the same local city', () async {
    final search = SearchCubit(service);
    for (final query in ['المنصوره', 'mansoura']) {
      search.search(query, 'ar');
      expect(search.state.cities.first.id, city.id);
    }
    await search.close();
  });
  testWidgets('Changing units updates an already visible forecast', (
    tester,
  ) async {
    await storage.preferences.setBool('ar', false);
    await tester.pumpWidget(WeatherApp(storage: storage, services: service));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.textContaining('°C'), findsOneWidget);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('°F'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.textContaining('51°F'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  for (final arabic in [false, true]) {
    testWidgets('Compact layout and navigation, Arabic = $arabic', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 710);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await storage.preferences.setBool('ar', arabic);
      await tester.pumpWidget(WeatherApp(storage: storage, services: service));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text(city.label(arabic)), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text(arabic ? 'الأسبوع' : '7 days'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.chevron_right_rounded), findsWidgets);
      await tester.tap(find.byIcon(Icons.chevron_right_rounded).first);
      await tester.pumpAndSettle();
      expect(find.text(arabic ? 'الطقس بالساعة' : 'Hourly'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
