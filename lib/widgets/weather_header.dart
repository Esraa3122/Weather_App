import 'package:flutter/material.dart';
import 'package:weather_app/models/weather_model.dart';
import 'package:weather_app/widgets/city_tile.dart';
import 'package:weather_app/widgets/container_gradient.dart';
import 'package:weather_app/widgets/glass_container.dart';
import 'package:weather_app/widgets/weather_text.dart';

class WeatherHeader extends StatelessWidget {
  final WeatherModel weather;
  final VoidCallback search, settings, refresh;
  const WeatherHeader(
    this.weather, {
    super.key,
    required this.search,
    required this.settings,
    required this.refresh,
  });
  @override
  Widget build(BuildContext context) {
    final city = weather.city;
    return ContainerGradient(
      weather: weather,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 19, 20, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: search,
                      behavior: HitTestBehavior.opaque,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                city.device
                                    ? Icons.near_me_rounded
                                    : Icons.location_on_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  city.label(context.ar),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: Colors.white,
                              ),
                            ],
                          ),
                          Text(
                            [
                              if (city.country.isNotEmpty)
                                city.region(context.ar),
                              context.date(weather.date),
                            ].join('  •  '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (!city.device) SaveCityButton(city, white: true),
                  GlassContainer(
                    padding: EdgeInsets.zero,
                    child: IconButton(
                      onPressed: settings,
                      tooltip: context.tr('Settings', 'الإعدادات'),
                      icon: const Icon(Icons.tune_rounded, color: Colors.white),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: MediaQuery.sizeOf(context).width >= 560 ? 50 : 26,
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  context.temp(weather.temp),
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 94,
                    fontWeight: FontWeight.w300,
                    letterSpacing: -5,
                    height: 1.06,
                  ),
                ),
              ),
              Text(
                context.condition(weather.code, day: weather.isDay),
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                  shadows: [Shadow(color: Colors.black45, blurRadius: 8)],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.tr(
                  'Feels like ${context.temp(weather.feelsLike, full: true)}',
                  'المحسوسة ${context.temp(weather.feelsLike, full: true)}',
                ),
                style: const TextStyle(
                  fontSize: 16,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 6)],
                ),
              ),
              const SizedBox(height: 26),
              GlassContainer(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 1,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.arrow_upward_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                    Text(
                      context.temp(weather.maxTemp),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Icon(
                      Icons.arrow_downward_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                    Text(
                      context.temp(weather.minTemp),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        context.tr(
                          'As of ${context.clock(weather.date)}',
                          'تحديث ${context.clock(weather.date)}',
                        ),
                        textAlign: TextAlign.end,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                    IconButton(
                      onPressed: refresh,
                      tooltip: context.tr('Refresh', 'تحديث'),
                      icon: const Icon(
                        Icons.refresh_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
