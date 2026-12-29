import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:weather_app/cubits/get_weather_cubit/get_weather_cubit.dart';
import 'package:weather_app/cubits/search_cubit.dart';
import 'package:weather_app/services/location_services.dart';
import 'package:weather_app/widgets/city_tile.dart';
import 'package:weather_app/widgets/no_weather_body.dart';
import 'package:weather_app/widgets/weather_card.dart';
import 'package:weather_app/widgets/weather_text.dart';

class SearchView extends StatelessWidget {
  const SearchView({super.key});
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => SearchCubit(context.read<GetWeatherCubit>().services),
    child: Scaffold(
      appBar: AppBar(title: Text(context.tr('Find a city', 'البحث عن مدينة'))),
      body: const SafeArea(child: SearchBody()),
    ),
  );
}

class SearchBody extends StatefulWidget {
  const SearchBody({super.key});
  @override
  State<SearchBody> createState() => _SearchBodyState();
}

class _SearchBodyState extends State<SearchBody> {
  final controller = TextEditingController();
  bool locating = false;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> locate() async {
    setState(() => locating = true);
    try {
      final city = await LocationServices().getLocation();
      if (mounted && ModalRoute.of(context)!.isCurrent) {
        Navigator.pop(context, city);
      }
    } catch (error) {
      if (!mounted) return;
      final message = error is PermissionDeniedException
          ? context.tr(
              'Allow location access or search for a city.',
              'اسمحي بالوصول للموقع أو ابحثي عن مدينة.',
            )
          : context.tr(
              'Location unavailable. Enable location services or search manually.',
              'الموقع غير متاح. فعّلي خدمة الموقع أو ابحثي بالاسم.',
            );
      notify(context, message);
    } finally {
      if (mounted) setState(() => locating = false);
    }
  }

  void search(String value) =>
      context.read<SearchCubit>().search(value, context.language);
  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 690),
      child: BlocBuilder<SearchCubit, SearchState>(
        builder: (context, state) {
          final query = controller.text.trim();
          return ListView(
            padding: const EdgeInsets.all(16),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              TextField(
                controller: controller,
                onChanged: search,
                textInputAction: TextInputAction.search,
                onSubmitted: (value) {
                  if (!state.loading &&
                      state.cities.isNotEmpty &&
                      query.isNotEmpty) {
                    Navigator.pop(context, state.cities.first);
                  }
                },
                decoration: InputDecoration(
                  hintText: context.tr(
                    'Search by city name',
                    'اكتب اسم المدينة',
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: const Icon(Icons.search, color: blue),
                  suffixIcon: query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            controller.clear();
                            search('');
                          },
                        ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(19),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              if (state.loading) const LinearProgressIndicator(),
              const SizedBox(height: 12),
              ListTile(
                enabled: !locating,
                onTap: locating ? null : locate,
                leading: locating
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(),
                      )
                    : const Icon(Icons.my_location, color: blue),
                title: Text(
                  context.tr('Use my location', 'استخدام موقعي'),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: blue,
                  ),
                ),
                subtitle: Text(
                  context.tr(
                    'Approximate location only. Never saved.',
                    'موقع تقريبي فقط، ولا يتم حفظه.',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SectionTitle(
                Icons.public,
                query.isEmpty
                    ? context.tr('Popular cities', 'مدن مقترحة')
                    : context.tr('Results', 'نتائج البحث'),
              ),
              const SizedBox(height: 12),
              if (state.failed)
                ListTile(
                  title: Text(
                    context.tr(
                      'Online search unavailable. Showing local matches.',
                      'تعذّر البحث عبر الإنترنت. نعرض النتائج المحلية.',
                    ),
                  ),
                  trailing: IconButton(
                    onPressed: () => search(query),
                    icon: const Icon(Icons.refresh),
                  ),
                ),
              if (state.cities.isNotEmpty)
                WeatherCard(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    children: [
                      for (final city in state.cities)
                        CityTile(
                          city,
                          onTap: () => Navigator.pop(context, city),
                        ),
                    ],
                  ),
                )
              else if (!state.loading)
                NoWeatherBody(
                  message: query.length < 2
                      ? context.tr(
                          'Type at least two letters',
                          'اكتب حرفين على الأقل',
                        )
                      : context.tr(
                          'No cities found. Try a different spelling.',
                          'لم نجد مدينة بهذا الاسم. جرّب كتابة مختلفة.',
                        ),
                ),
            ],
          );
        },
      ),
    ),
  );
}
