import 'package:flutter/material.dart';
import 'package:weather_app/models/weather_model.dart';
import 'package:weather_app/widgets/weather_card.dart';
import 'package:weather_app/widgets/weather_text.dart';

class BriefingView extends StatelessWidget {
  final WeatherModel weather;
  const BriefingView(this.weather, {super.key});
  @override
  Widget build(BuildContext context) {
    final hours = weather.upcoming;
    final wet = hours.where((h) => h.rain != null).toList()
      ..sort((a, b) => b.rain!.compareTo(a.rain!));
    final wind = hours.reduce((a, b) => a.wind >= b.wind ? a : b);
    final warm = weather.days.reduce((a, b) => a.maxTemp >= b.maxTemp ? a : b);
    final rain = wet.isEmpty ? null : wet.first;
    final next = weather.days.elementAtOrNull(1);
    String when(DateTime t) => context.date(t, 'EEE HH:mm');
    return Column(
      children: [
        if (next != null)
          BriefCard(
            Icons.calendar_today_rounded,
            context.date(next.date, 'EEEE, d MMMM'),
            context.tr(
              '${context.condition(next.code)} with a high of ${context.temp(next.maxTemp)} and a low of ${context.temp(next.minTemp)}.',
              '${context.condition(next.code)}، العظمى ${context.temp(next.maxTemp)} والصغرى ${context.temp(next.minTemp)}.',
            ),
          ),
        if (rain != null)
          BriefCard(
            Icons.umbrella_rounded,
            context.tr('Precipitation • 24 h', 'الهطول خلال ٢٤ ساعة'),
            rain.rain == 0
                ? context.tr(
                    'No precipitation expected in this forecast window.',
                    'لا يُتوقع هطول خلال هذه الفترة.',
                  )
                : context.tr(
                    'The highest chance is ${percent(rain.rain)} around ${when(rain.time)}.',
                    'أعلى احتمال للهطول ${percent(rain.rain)}، حوالي ${when(rain.time)}.',
                  ),
          ),
        BriefCard(
          Icons.air,
          context.tr('Wind • 24 h', 'الرياح خلال ٢٤ ساعة'),
          context.tr(
            'Wind speeds peak at ${context.speed(wind.wind)} around ${when(wind.time)}.',
            'تصل سرعة الرياح إلى ${context.speed(wind.wind)} حوالي ${when(wind.time)}.',
          ),
        ),
        BriefCard(
          Icons.thermostat_rounded,
          context.tr('Warmest day', 'أدفأ أيام الأسبوع'),
          context.tr(
            'The highest temperature this week is ${context.temp(warm.maxTemp)} on ${context.date(warm.date, 'EEEE')}.',
            'تُسجل أعلى حرارة هذا الأسبوع يوم ${context.date(warm.date, 'EEEE')} وتصل إلى ${context.temp(warm.maxTemp)}.',
          ),
        ),
        Text(
          context.tr(
            'Summary based on forecast data. For official warnings, check your local weather authority.',
            'النشرة ملخص مبني على التوقعات. للتحذيرات الرسمية راجع هيئة الأرصاد المحلية.',
          ),
          style: const TextStyle(color: muted),
        ),
      ],
    );
  }
}

class BriefCard extends StatelessWidget {
  final IconData icon;
  final String title, description;
  const BriefCard(this.icon, this.title, this.description, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: WeatherCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(icon, title),
          const SizedBox(height: 9),
          Text(
            description,
            style: const TextStyle(fontSize: 16, height: 1.55, color: muted),
          ),
        ],
      ),
    ),
  );
}
