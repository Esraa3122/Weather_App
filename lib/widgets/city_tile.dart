import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/cubits/settings_cubit.dart';
import 'package:weather_app/models/city_model.dart';
import 'package:weather_app/widgets/weather_text.dart';

class CityTile extends StatelessWidget {
  final CityModel city;
  final VoidCallback onTap;
  const CityTile(this.city, {super.key, required this.onTap});
  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    leading: const CircleAvatar(
      backgroundColor: mist,
      child: Icon(Icons.location_on_outlined, color: blue),
    ),
    title: Text(
      city.label(context.ar),
      style: const TextStyle(fontWeight: FontWeight.bold),
    ),
    subtitle: Text(
      city.region(context.ar),
      style: const TextStyle(color: muted),
    ),
    trailing: SaveCityButton(city),
  );
}

class SaveCityButton extends StatelessWidget {
  final CityModel city;
  final bool white;
  const SaveCityButton(this.city, {super.key, this.white = false});
  @override
  Widget build(BuildContext context) {
    final saved = context.select<SettingsCubit, bool>(
      (cubit) => cubit.state.saved(city),
    );
    return IconButton(
      tooltip: saved
          ? context.tr('Remove from saved', 'إزالة من المحفوظات')
          : context.tr('Save city', 'حفظ المدينة'),
      onPressed: () {
        context.read<SettingsCubit>().toggle(city);
        notify(
          context,
          saved
              ? context.tr('City removed', 'تم حذف المدينة')
              : context.tr('City saved', 'تم حفظ المدينة'),
        );
      },
      icon: Icon(
        saved ? Icons.star_rounded : Icons.star_outline_rounded,
        color: saved
            ? const Color(0xffffbc22)
            : white
            ? Colors.white
            : blue,
        size: 27,
      ),
    );
  }
}
