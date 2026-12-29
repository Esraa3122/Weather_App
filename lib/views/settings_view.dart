import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:weather_app/cubits/settings_cubit.dart';
import 'package:weather_app/widgets/weather_card.dart';
import 'package:weather_app/widgets/weather_text.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});
  @override
  Widget build(BuildContext context) {
    final settings = context.read<SettingsCubit>();
    final state = context.watch<SettingsCubit>().state;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Settings', 'الإعدادات'))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              WeatherCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionTitle(
                      Icons.translate,
                      context.tr('Language', 'اللغة'),
                    ),
                    const SizedBox(height: 16),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: false, label: Text('English')),
                        ButtonSegment(value: true, label: Text('العربية')),
                      ],
                      selected: {state.arabic},
                      onSelectionChanged: (s) => settings.language(s.first),
                    ),
                    const SizedBox(height: 26),
                    SectionTitle(
                      Icons.thermostat,
                      context.tr('Temperature', 'درجة الحرارة'),
                    ),
                    const SizedBox(height: 16),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: false,
                          label: Text('°C', textDirection: TextDirection.ltr),
                        ),
                        ButtonSegment(
                          value: true,
                          label: Text('°F', textDirection: TextDirection.ltr),
                        ),
                      ],
                      selected: {state.fahrenheit},
                      onSelectionChanged: (s) => settings.units(s.first),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              WeatherCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionTitle(
                      Icons.info_outline,
                      context.tr('About Breeze', 'عن Breeze'),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      context.tr(
                        'Forecasts use the city’s local time. Saved cities and recent forecasts stay on this device. Using your location sends approximate coordinates to Open-Meteo.',
                        'التوقعات بتوقيت المدينة المحلي. تُحفظ المدن وآخر التوقعات على جهازك فقط. عند استخدام الموقع نرسل إحداثيات تقريبية إلى Open-Meteo.',
                      ),
                    ),
                    const Divider(height: 26),
                    const SourceLink(
                      'Weather • Open-Meteo',
                      'https://open-meteo.com/',
                    ),
                    const SourceLink(
                      'Air quality • CAMS / Open-Meteo',
                      'https://open-meteo.com/en/docs/air-quality-api',
                    ),
                    const SourceLink(
                      'Cities • GeoNames',
                      'https://www.geonames.org/',
                    ),
                    const SourceLink(
                      'CC BY 4.0',
                      'https://creativecommons.org/licenses/by/4.0/',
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

class SourceLink extends StatelessWidget {
  final String title, url;
  const SourceLink(this.title, this.url, {super.key});
  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: () async {
      try {
        if (await launchUrl(Uri.parse(url))) return;
      } catch (_) {}
      if (context.mounted) notify(context, url);
    },
    icon: const Icon(Icons.open_in_new, size: 17),
    label: Text(title),
  );
}
