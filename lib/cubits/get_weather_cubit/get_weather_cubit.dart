import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/cubits/get_weather_cubit/get_weather_states.dart';
import 'package:weather_app/models/city_model.dart';
import 'package:weather_app/models/weather_model.dart';
import 'package:weather_app/services/local_storage.dart';
import 'package:weather_app/services/weather_services.dart';

class GetWeatherCubit extends Cubit<GetWeatherStates> {
  final WeatherServices services;
  final LocalStorage storage;
  GetWeatherCubit(this.services, this.storage) : super(NoWeatherState());

  WeatherModel? weatherModel;
  late CityModel selectedCity = storage.lastCity;
  int _request = 0;
  DateTime? lastAttempt;

  Future<void> getWeather({CityModel? city}) async {
    final request = ++_request;
    lastAttempt = DateTime.now();
    if (city != null) selectedCity = city;
    final target = selectedCity;
    // Keep the current forecast visible during a refresh, never across cities.
    if (weatherModel?.city.id != target.id ||
        weatherModel?.city.device != target.device) {
      weatherModel = storage.readForecast(target);
    }
    emit(LoadingWeatherState());
    try {
      final air = services.getAirQuality(target);
      final json = await services.getCurrentWeather(city: target);
      if (isClosed || request != _request) return;
      // Render the main forecast without waiting for the optional air report.
      weatherModel = WeatherModel.fromJson(
        json,
        city: target,
        loadingAir: true,
      );
      emit(SuccessGetWeatherState(weatherModel!));
      final reading = await air;
      if (isClosed || request != _request) return;
      final complete = {...json, 'air': reading};
      weatherModel = WeatherModel.fromJson(complete, city: target);
      emit(SuccessGetWeatherState(weatherModel!));
      try {
        await storage.saveForecast(target, complete);
      } catch (_) {
        // Storage can be unavailable in private browsing.
      }
    } catch (error) {
      if (isClosed || request != _request) return;
      final reason = error is DioException
          ? (error.response?.statusCode == 429 ? 'limit' : 'connection')
          : 'data';
      emit(FailureWeatherState(reason));
    }
  }
}
