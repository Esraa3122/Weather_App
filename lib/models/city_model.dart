class CityModel {
  final String name, country;
  final String? arabicName, arabicCountry;
  final double latitude, longitude;
  final bool device;

  const CityModel(
    this.name,
    this.country,
    this.latitude,
    this.longitude, {
    this.arabicName,
    this.arabicCountry,
    this.device = false,
  });

  String get id =>
      '${latitude.toStringAsFixed(2)},${longitude.toStringAsFixed(2)}';
  String label(bool ar) => ar ? arabicName ?? name : name;
  String region(bool ar) => ar ? arabicCountry ?? country : country;

  factory CityModel.fromJson(Map<String, dynamic> json) {
    final region = {json['admin1'], json['country']}
      ..removeAll([null, '', json['name']]);
    return CityModel(
      json['name'],
      region.join(', '),
      (json['latitude'] as num).toDouble(),
      (json['longitude'] as num).toDouble(),
      arabicName: json['arabicName'],
      arabicCountry: json['arabicCountry'],
    );
  }
  Map<String, dynamic> toJson() => {
    'name': name,
    'country': country,
    'latitude': latitude,
    'longitude': longitude,
    'arabicName': arabicName,
    'arabicCountry': arabicCountry,
  };
}

// Include common English spellings that the geocoder sometimes misses.
const popularCities = [
  CityModel(
    'Mansoura',
    'Egypt',
    31.04,
    31.38,
    arabicName: 'المنصورة',
    arabicCountry: 'مصر',
  ),
  CityModel(
    'Cairo',
    'Egypt',
    30.04,
    31.24,
    arabicName: 'القاهرة',
    arabicCountry: 'مصر',
  ),
  CityModel(
    'Alexandria',
    'Egypt',
    31.20,
    29.92,
    arabicName: 'الإسكندرية',
    arabicCountry: 'مصر',
  ),
  CityModel(
    'Giza',
    'Egypt',
    30.01,
    31.21,
    arabicName: 'الجيزة',
    arabicCountry: 'مصر',
  ),
  CityModel(
    'Port Said',
    'Egypt',
    31.26,
    32.30,
    arabicName: 'بورسعيد',
    arabicCountry: 'مصر',
  ),
  CityModel(
    'Zagazig',
    'Egypt',
    30.59,
    31.50,
    arabicName: 'الزقازيق',
    arabicCountry: 'مصر',
  ),
  CityModel(
    'Luxor',
    'Egypt',
    25.69,
    32.64,
    arabicName: 'الأقصر',
    arabicCountry: 'مصر',
  ),
  CityModel(
    'Aswan',
    'Egypt',
    24.09,
    32.90,
    arabicName: 'أسوان',
    arabicCountry: 'مصر',
  ),
  CityModel(
    'Makkah',
    'Saudi Arabia',
    21.42,
    39.83,
    arabicName: 'مكة',
    arabicCountry: 'السعودية',
  ),
  CityModel(
    'Dubai',
    'UAE',
    25.20,
    55.27,
    arabicName: 'دبي',
    arabicCountry: 'الإمارات',
  ),
  CityModel(
    'London',
    'United Kingdom',
    51.51,
    -0.13,
    arabicName: 'لندن',
    arabicCountry: 'المملكة المتحدة',
  ),
  CityModel(
    'New York',
    'United States',
    40.71,
    -74.01,
    arabicName: 'نيويورك',
    arabicCountry: 'الولايات المتحدة',
  ),
  CityModel(
    'Tokyo',
    'Japan',
    35.68,
    139.69,
    arabicName: 'طوكيو',
    arabicCountry: 'اليابان',
  ),
];
