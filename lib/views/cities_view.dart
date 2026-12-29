import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/cubits/settings_cubit.dart';
import 'package:weather_app/models/city_model.dart';
import 'package:weather_app/widgets/weather_card.dart';
import 'package:weather_app/widgets/weather_text.dart';
import 'package:weather_app/widgets/no_weather_body.dart';
import 'package:weather_app/widgets/city_tile.dart';

class CitiesBody extends StatelessWidget {
  final ValueChanged<CityModel> select;
  final VoidCallback search;
  const CitiesBody({super.key, required this.select, required this.search});
  @override
  Widget build(BuildContext context) {
    final cities = context.watch<SettingsCubit>().state.cities;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FilledButton.icon(
          onPressed: search,
          icon: const Icon(Icons.add),
          label: Text(context.tr('Find a city', 'البحث عن مدينة')),
        ),
        const SizedBox(height: 18),
        SectionTitle(
          Icons.star_rounded,
          context.tr('Saved cities', 'المدن المحفوظة'),
        ),
        const SizedBox(height: 14),
        if (cities.isEmpty)
          NoWeatherBody(
            message: context.tr(
              'Tap the star beside a city to save it here.',
              'اضغط على النجمة بجوار المدينة لحفظها هنا.',
            ),
          )
        else
          WeatherCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final city in cities)
                  CityTile(city, onTap: () => select(city)),
              ],
            ),
          ),
      ],
    );
  }
}
