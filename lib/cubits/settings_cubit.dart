import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/models/city_model.dart';
import 'package:weather_app/services/local_storage.dart';

class SettingsState {
  final bool arabic, fahrenheit;
  final List<CityModel> cities;
  const SettingsState(this.arabic, this.fahrenheit, this.cities);
  bool saved(CityModel city) => cities.any((item) => item.id == city.id);
}

class SettingsCubit extends Cubit<SettingsState> {
  final LocalStorage storage;
  SettingsCubit(this.storage, {required bool arabic})
    : super(
        SettingsState(
          storage.preferences.getBool('ar') ?? arabic,
          storage.preferences.getBool('fahrenheit') ?? false,
          storage.favorites,
        ),
      );

  void language(bool ar) {
    emit(SettingsState(ar, state.fahrenheit, state.cities));
    storage.preferences.setBool('ar', ar);
  }

  void units(bool fahrenheit) {
    emit(SettingsState(state.arabic, fahrenheit, state.cities));
    storage.preferences.setBool('fahrenheit', fahrenheit);
  }

  void toggle(CityModel city) {
    if (city.device) return;
    final cities = [...state.cities];
    if (state.saved(city)) {
      cities.removeWhere((item) => item.id == city.id);
    } else {
      cities.insert(0, city);
    }
    emit(SettingsState(state.arabic, state.fahrenheit, cities));
    storage.saveFavorites(cities);
  }
}
