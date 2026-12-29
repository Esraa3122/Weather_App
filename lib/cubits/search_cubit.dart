import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/models/city_model.dart';
import 'package:weather_app/services/weather_services.dart';

class SearchState {
  final List<CityModel> cities;
  final bool loading, failed;
  const SearchState(this.cities, {this.loading = false, this.failed = false});
}

class SearchCubit extends Cubit<SearchState> {
  final WeatherServices services;
  SearchCubit(this.services) : super(const SearchState(popularCities));
  Timer? _timer;
  int _request = 0;
  String _normalize(String text) => text
      .toLowerCase()
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll(' ', '');

  void search(String value, String language) {
    _timer?.cancel();
    final request = ++_request;
    final query = value.trim();
    final local = popularCities
        .where(
          (c) =>
              _normalize(c.name).contains(_normalize(query)) ||
              _normalize(c.label(true)).contains(_normalize(query)),
        )
        .toList();
    if (query.length < 2) {
      emit(SearchState(local));
      return;
    }
    emit(SearchState(local, loading: true));
    _timer = Timer(const Duration(milliseconds: 350), () async {
      try {
        final remote = await services.searchCities(query, language);
        if (isClosed || request != _request) return;
        final cities = [...local];
        for (final c in remote) {
          if (!cities.any(
            (item) =>
                item.id == c.id ||
                ((item.latitude - c.latitude).abs() < 0.05 &&
                    (item.longitude - c.longitude).abs() < 0.05 &&
                    item.label(language == 'ar') == c.name),
          )) {
            cities.add(c);
          }
        }
        emit(SearchState(cities));
      } catch (_) {
        if (!isClosed && request == _request) {
          emit(SearchState(local, failed: true));
        }
      }
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
