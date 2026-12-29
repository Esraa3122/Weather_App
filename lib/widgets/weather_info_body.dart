import 'package:flutter/material.dart';
import 'package:weather_app/models/weather_model.dart';
import 'package:weather_app/widgets/hourly_forecast.dart';
import 'package:weather_app/widgets/weather_card.dart';
import 'package:weather_app/widgets/weather_text.dart';

class WeatherInfoBody extends StatelessWidget {
  final WeatherModel weatherModel;
  final VoidCallback openWeek;
  const WeatherInfoBody({
    super.key,
    required this.weatherModel,
    required this.openWeek,
  });
  @override
  Widget build(BuildContext context) {
    final w = weatherModel;
    final hour = w.upcoming.first;
    final day = w.days.first;
    final air = w.air;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HourlyForecast(w.upcoming, key: ValueKey('${w.city.id}${hour.time}')),
        const SizedBox(height: 15),
        WeatherCard(
          padding: EdgeInsets.zero,
          child: ListTile(
            onTap: openWeek,
            leading: const Icon(Icons.calendar_month_rounded, color: blue),
            title: Text(
              context.tr('7-day forecast', 'توقعات الأسبوع'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            trailing: const Icon(Icons.arrow_forward_rounded, color: blue),
          ),
        ),
        const SizedBox(height: 20),
        SectionTitle(
          Icons.tune_rounded,
          context.tr('Today’s details', 'تفاصيل اليوم'),
        ),
        const SizedBox(height: 12),
        MetricGrid(
          children: [
            Metric(
              Icons.water_drop_outlined,
              context.tr('Humidity', 'الرطوبة'),
              percent(w.humidity),
            ),
            Metric(
              Icons.air_rounded,
              context.tr('Wind', 'الرياح'),
              context.speed(w.wind),
              extra: w.direction == null ? null : '${w.direction!.round()}°',
            ),
            Metric(
              Icons.wb_sunny_outlined,
              context.tr('UV index', 'الأشعة فوق البنفسجية'),
              hour.uv?.toStringAsFixed(1) ?? '—',
            ),
            Metric(
              Icons.visibility_outlined,
              context.tr('Visibility', 'الرؤية'),
              hour.visibility == null
                  ? '—'
                  : '${(hour.visibility! / 1000).toStringAsFixed(1)} ${context.tr('km', 'كم')}',
            ),
            Metric(
              Icons.speed,
              context.tr('Pressure', 'الضغط'),
              w.pressure == null ? '—' : '${w.pressure!.round()} hPa',
            ),
            Metric(
              Icons.cloud_outlined,
              context.tr('Cloud cover', 'الغيوم'),
              percent(w.cloud),
            ),
            Metric(
              Icons.grain,
              context.tr('Precipitation', 'الهطول'),
              w.precipitation == null
                  ? '—'
                  : '${w.precipitation} ${context.tr('mm', 'مم')}',
            ),
            Metric(
              Icons.waves,
              context.tr('Gusts', 'هبات الرياح'),
              context.speed(w.gusts),
            ),
            Metric(
              Icons.wb_twilight,
              context.tr('Sunrise', 'الشروق'),
              context.clock(day.sunrise),
            ),
            Metric(
              Icons.nights_stay_outlined,
              context.tr('Sunset', 'الغروب'),
              context.clock(day.sunset),
            ),
          ],
        ),
        const SizedBox(height: 14),
        WeatherCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionTitle(
                Icons.eco_outlined,
                context.tr('Air quality', 'جودة الهواء'),
              ),
              const SizedBox(height: 10),
              if (w.loadingAir)
                const LinearProgressIndicator()
              else if (air == null)
                Text(
                  context.tr(
                    'Air quality is unavailable here right now.',
                    'بيانات جودة الهواء غير متاحة حاليًا.',
                  ),
                )
              else ...[
                Text(
                  '${context.aqi(air.index)}   ·   ${air.index} US AQI',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: (air.index / 300).clamp(0, 1),
                  color: air.index <= 50
                      ? Colors.teal
                      : air.index <= 100
                      ? Colors.orange
                      : Colors.deepOrange,
                  backgroundColor: mist,
                  borderRadius: BorderRadius.circular(9),
                  minHeight: 7,
                ),
                const SizedBox(height: 10),
                Text(
                  'PM2.5  ${air.pm25 ?? '—'}    ·    PM10  ${air.pm10 ?? '—'}  µg/m³',
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(color: muted),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class MetricGrid extends StatelessWidget {
  final List<Widget> children;
  const MetricGrid({super.key, required this.children});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final columns = bounds.maxWidth >= 570
          ? 4
          : bounds.maxWidth < 290
          ? 1
          : 2;
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final child in children)
            SizedBox(
              width: (bounds.maxWidth - 12 * (columns - 1)) / columns,
              child: child,
            ),
        ],
      );
    },
  );
}

class Metric extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final String? extra;
  const Metric(this.icon, this.label, this.value, {super.key, this.extra});
  @override
  Widget build(BuildContext context) => WeatherCard(
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: blue, size: 19),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  color: muted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 19,
                color: ink,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (extra != null)
              Text(extra!, style: const TextStyle(color: muted, fontSize: 12)),
          ],
        ),
      ],
    ),
  );
}
