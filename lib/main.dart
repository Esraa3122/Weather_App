import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/cubits/get_weather_cubit/get_weather_cubit.dart';
import 'package:weather_app/cubits/settings_cubit.dart';
import 'package:weather_app/services/local_storage.dart';
import 'package:weather_app/services/weather_services.dart';
import 'package:weather_app/views/splash_view.dart';
import 'package:weather_app/widgets/weather_text.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = LocalStorage(await SharedPreferences.getInstance());
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );
  runApp(WeatherApp(storage: storage, services: WeatherServices(dio)));
}

class WeatherApp extends StatelessWidget {
  final LocalStorage storage;
  final WeatherServices services;
  const WeatherApp({super.key, required this.storage, required this.services});
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => SettingsCubit(
            storage,
            arabic:
                WidgetsBinding
                    .instance
                    .platformDispatcher
                    .locale
                    .languageCode ==
                'ar',
          ),
        ),
        BlocProvider(
          lazy: false,
          create: (_) => GetWeatherCubit(services, storage)..getWeather(),
        ),
      ],
      child: BlocBuilder<SettingsCubit, SettingsState>(
        buildWhen: (previous, current) => previous.arabic != current.arabic,
        builder: (context, state) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Breeze',
          locale: Locale(state.arabic ? 'ar' : 'en'),
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: ThemeData(
            useMaterial3: true,
            scaffoldBackgroundColor: mist,
            colorScheme: ColorScheme.fromSeed(
              seedColor: blue,
            ).copyWith(primary: blue, onSurface: ink, surface: Colors.white),
            fontFamily: state.arabic ? 'Tajawal' : 'Roboto',
            fontFamilyFallback: const ['Tajawal', 'Roboto'],
            appBarTheme: const AppBarTheme(
              backgroundColor: mist,
              surfaceTintColor: Colors.transparent,
              centerTitle: false,
              titleTextStyle: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: ink,
                fontFamilyFallback: ['Tajawal', 'Roboto'],
              ),
            ),
            snackBarTheme: const SnackBarThemeData(
              behavior: SnackBarBehavior.floating,
              backgroundColor: ink,
            ),
            dividerTheme: const DividerThemeData(color: mist),
          ),
          home: const SplashPage(),
        ),
      ),
    );
  }
}
