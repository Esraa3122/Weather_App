import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/cubits/get_weather_cubit/get_weather_cubit.dart';
import 'package:weather_app/cubits/get_weather_cubit/get_weather_states.dart';
import 'package:weather_app/views/cities_view.dart';
import 'package:weather_app/models/city_model.dart';
import 'package:weather_app/views/search_view.dart';
import 'package:weather_app/views/settings_view.dart';
import 'package:weather_app/views/briefing_view.dart';
import 'package:weather_app/views/week_view.dart';
import 'package:weather_app/widgets/weather_header.dart';
import 'package:weather_app/widgets/weather_info_body.dart';

import 'package:weather_app/widgets/weather_text.dart';
import 'package:weather_app/widgets/no_weather_body.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});
  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> with WidgetsBindingObserver {
  int index = 0;
  late final Timer _refreshTimer;
  GetWeatherCubit get cubit => context.read<GetWeatherCubit>();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        _refreshIfNeeded();
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshIfNeeded();
  }

  void _refreshIfNeeded() {
    final last = cubit.lastAttempt;
    if (last != null && DateTime.now().difference(last).inMinutes >= 15) {
      refresh();
    }
  }

  void select(CityModel city) {
    setState(() => index = 0);
    cubit.getWeather(city: city);
  }

  Future<void> search() async {
    final city = await Navigator.push<CityModel>(
      context,
      MaterialPageRoute(builder: (_) => const SearchView()),
    );
    if (mounted && city != null) select(city);
  }

  void settings() => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const SettingsView()),
  );
  Future<void> refresh() async {
    if (cubit.state is! LoadingWeatherState) await cubit.getWeather();
  }

  @override
  Widget build(BuildContext context) {
    final titles = [
      context.tr('Today', 'اليوم'),
      context.tr('7 days', 'الأسبوع'),
      context.tr('Briefing', 'النشرة'),
      context.tr('Cities', 'المدن'),
    ];
    const icons = [
      Icons.wb_sunny_rounded,
      Icons.calendar_month_rounded,
      Icons.newspaper_rounded,
      Icons.location_city_rounded,
    ];
    return BlocBuilder<GetWeatherCubit, GetWeatherStates>(
      builder: (context, state) {
        final weather = cubit.weatherModel;
        final loading = state is LoadingWeatherState;
        final error = state is FailureWeatherState
            ? switch (state.errorMessage) {
                'limit' => context.tr(
                  'Too many requests. Try again later.',
                  'طلبات كثيرة. حاول مرة أخرى لاحقًا.',
                ),
                'data' => context.tr(
                  'Forecast data incomplete.',
                  'بيانات الطقس غير مكتملة.',
                ),
                _ => context.tr(
                  'Could not update. Check your connection.',
                  'تعذّر التحديث. تحقق من الاتصال.',
                ),
              }
            : null;
        return Scaffold(
          extendBodyBehindAppBar: false,
          appBar: index == 0 && weather != null
              ? null
              : AppBar(
                  title: Text(index == 0 ? 'Breeze' : titles[index]),
                  actions: [
                    IconButton(
                      onPressed: search,
                      tooltip: context.tr('Search', 'بحث'),
                      icon: const Icon(Icons.search),
                    ),
                    IconButton(
                      onPressed: settings,
                      tooltip: context.tr('Settings', 'الإعدادات'),
                      icon: const Icon(Icons.tune_rounded),
                    ),
                  ],
                ),
          bottomNavigationBar: NavigationBar(
            height: 72,
            backgroundColor: Colors.white,
            indicatorColor: const Color(0xffe2edff),
            selectedIndex: index,
            onDestinationSelected: (i) => setState(() => index = i),
            destinations: [
              for (int i = 0; i < 4; i++)
                NavigationDestination(
                  icon: Icon(icons[i], color: index == i ? blue : muted),
                  label: titles[i],
                ),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 740),
              child: index == 3
                  ? CitiesBody(select: select, search: search)
                  : weather == null
                  ? WeatherStatus(
                      city: cubit.selectedCity.label(context.ar),
                      error: error,
                      loading: loading,
                      retry: refresh,
                      search: search,
                    )
                  : RefreshIndicator(
                      onRefresh: refresh,
                      child: ListView(
                        key: ValueKey('${weather.city.id}-$index'),
                        padding: EdgeInsets.zero,
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          if (index == 0)
                            WeatherHeader(
                              weather,
                              search: search,
                              settings: settings,
                              refresh: refresh,
                            )
                          else
                            ListTile(
                              onTap: search,
                              leading: const Icon(
                                Icons.pin_drop_outlined,
                                color: blue,
                              ),
                              title: Text(
                                weather.city.label(context.ar),
                                style: const TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                context.date(weather.date, 'EEE d MMM, HH:mm'),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.refresh),
                                onPressed: refresh,
                              ),
                            ),

                          if (loading) const LinearProgressIndicator(),
                          if (error != null || weather.cached)
                            ListTile(
                              tileColor: const Color(0xffffefd5),
                              leading: const Icon(Icons.history),
                              title: Text(
                                error ??
                                    context.tr(
                                      'Saved forecast',
                                      'توقعات محفوظة',
                                    ),
                              ),
                              subtitle: Text(
                                context.tr(
                                  'Last data • ${context.date(weather.date, 'd MMM yyyy HH:mm')}',
                                  'آخر بيانات • ${context.date(weather.date, 'd MMM yyyy HH:mm')}',
                                ),
                              ),
                              trailing: IconButton(
                                onPressed: loading ? null : refresh,
                                icon: const Icon(Icons.refresh),
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 15, 16, 0),
                            child: switch (index) {
                              1 => WeekView(weather),
                              2 => BriefingView(weather),
                              _ => WeatherInfoBody(
                                weatherModel: weather,
                                openWeek: () => setState(() => index = 1),
                              ),
                            },
                          ),
                          TextButton(
                            onPressed: settings,
                            child: Text(
                              'Open-Meteo  ·  CAMS  ·  ${weather.timezone}',
                              style: const TextStyle(
                                color: muted,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}
