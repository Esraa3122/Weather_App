import 'package:flutter/material.dart';
import 'package:weather_app/models/forecast_model.dart';
import 'package:weather_app/models/weather_model.dart';
import 'package:weather_app/widgets/hourly_forecast.dart';
import 'package:weather_app/widgets/weather_card.dart';
import 'package:weather_app/widgets/weather_info_body.dart';
import 'package:weather_app/widgets/weather_text.dart';

class WeekView extends StatelessWidget {
  final WeatherModel weather;
  const WeekView(this.weather, {super.key});
  @override
  Widget build(BuildContext context) {
    final days = weather.days;
    final low = days.map((day) => day.minTemp).reduce((a, b) => a < b ? a : b);
    final high = days.map((day) => day.maxTemp).reduce((a, b) => a > b ? a : b);
    return WeatherCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Column(
        children: [
          for (final day in days) ...[
            if (day != days.first) const Divider(height: 1),
            InkWell(
              onTap: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                showDragHandle: true,
                useSafeArea: true,
                backgroundColor: mist,
                builder: (_) => DayDetails(weather, day),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.date(day.date, 'EEE'),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),
                          Text(
                            context.date(day.date, 'd MMM'),
                            style: const TextStyle(color: muted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        WeatherIcon(day.code, size: 32),
                        Text(
                          percent(day.rain),
                          style: const TextStyle(color: blue, fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 9,
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(
                          children: [
                            Text(
                              context.temp(day.minTemp),
                              style: const TextStyle(
                                color: muted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                ),
                                child: TemperatureRange(day, low, high),
                              ),
                            ),
                            Text(
                              context.temp(day.maxTemp),
                              style: const TextStyle(
                                color: ink,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: muted,
                      size: 19,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class TemperatureRange extends StatelessWidget {
  final DayModel day;
  final double low, high;
  const TemperatureRange(this.day, this.low, this.high, {super.key});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final scale =
          (bounds.maxWidth - 5).clamp(0, double.infinity) /
          ((high - low).abs() + 0.01);
      return Container(
        height: 7,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          color: mist,
        ),
        child: Stack(
          children: [
            Positioned(
              left: scale * (day.minTemp - low),
              right: scale * (high - day.maxTemp),
              top: 0,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xff40bde9),
                      Color(0xfffbc251),
                      Color(0xfffa895c),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class DayDetails extends StatelessWidget {
  final WeatherModel weather;
  final DayModel day;
  const DayDetails(this.weather, this.day, {super.key});
  @override
  Widget build(BuildContext context) {
    final hours = weather.forDay(day);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: Column(
          children: [
            Text(
              context.date(day.date, 'EEEE, d MMMM'),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            WeatherIcon(day.code, size: 52),
            Text(
              context.condition(day.code),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.arrow_upward_rounded, color: blue, size: 19),
                Text(
                  context.temp(day.maxTemp),
                  style: const TextStyle(fontSize: 17),
                ),
                const SizedBox(width: 16),
                const Icon(
                  Icons.arrow_downward_rounded,
                  color: muted,
                  size: 19,
                ),
                Text(
                  context.temp(day.minTemp),
                  style: const TextStyle(fontSize: 17),
                ),
              ],
            ),
            const SizedBox(height: 15),
            if (hours.isNotEmpty) HourlyForecast(hours, today: false),
            const SizedBox(height: 14),
            MetricGrid(
              children: [
                Metric(
                  Icons.umbrella_outlined,
                  context.tr('Precipitation', 'فرصة الهطول'),
                  percent(day.rain),
                ),
                Metric(
                  Icons.air,
                  context.tr('Max wind', 'أقصى رياح'),
                  context.speed(day.wind),
                ),
                Metric(
                  Icons.wb_twilight,
                  context.tr('Sunrise', 'الشروق'),
                  context.clock(day.sunrise),
                ),
                Metric(
                  Icons.nightlight_outlined,
                  context.tr('Sunset', 'الغروب'),
                  context.clock(day.sunset),
                ),
                Metric(
                  Icons.light_mode_outlined,
                  context.tr('Peak UV', 'أقصى مؤشر UV'),
                  day.uv?.toStringAsFixed(1) ?? '—',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
