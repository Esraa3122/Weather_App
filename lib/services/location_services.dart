import 'package:geolocator/geolocator.dart';
import 'package:weather_app/models/city_model.dart';

class LocationServices {
  Future<CityModel> getLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationServiceDisabledException();
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw PermissionDeniedException('Location permission denied');
    }
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.low,
        timeLimit: Duration(seconds: 15),
      ),
    );
    return CityModel(
      'My location',
      '',
      double.parse(position.latitude.toStringAsFixed(2)),
      double.parse(position.longitude.toStringAsFixed(2)),
      arabicName: 'موقعي الحالي',
      device: true,
    );
  }
}
