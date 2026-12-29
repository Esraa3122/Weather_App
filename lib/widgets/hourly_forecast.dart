import 'package:flutter/material.dart';
import 'package:weather_app/models/forecast_model.dart';
import 'package:weather_app/widgets/weather_card.dart';
import 'package:weather_app/widgets/weather_text.dart';

class HourlyForecast extends StatefulWidget {
  final List<HourModel> hours;
  final bool today;
  const HourlyForecast(this.hours, {super.key, this.today = true});
  @override
  State<HourlyForecast> createState() => _HourlyForecastState();
}

class _HourlyForecastState extends State<HourlyForecast> {
  int selected = 0;
  final controller = ScrollController();
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void move(int sign) {
    controller.animateTo(
      (controller.offset + sign * 218).clamp(
        0,
        controller.position.maxScrollExtent,
      ),
      duration: const Duration(milliseconds: 330),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final hour = widget.hours[selected.clamp(0, widget.hours.length - 1)];
    return WeatherCard(
      padding: const EdgeInsets.fromLTRB(15, 9, 15, 16),
      child: Column(
        children: [
          SectionTitle(
            Icons.schedule_rounded,
            widget.today
                ? context.tr('Next 24 hours', 'الـ ٢٤ ساعة القادمة')
                : context.tr('Hourly', 'الطقس بالساعة'),
            action: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: () => move(-1),
                  tooltip: context.tr('Earlier', 'السابق'),
                  icon: const Icon(Icons.chevron_left_rounded, color: muted),
                ),
                IconButton(
                  onPressed: () => move(1),
                  tooltip: context.tr('Later', 'التالي'),
                  icon: const Icon(Icons.chevron_right_rounded, color: blue),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          SingleChildScrollView(
            controller: controller,
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (int i = 0; i < widget.hours.length; i++)
                  HourTile(
                    widget.hours[i],
                    active: selected == i,
                    onTap: () => setState(() => selected = i),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 14,
            runSpacing: 4,
            alignment: WrapAlignment.center,
            children: [
              Text(
                context.date(hour.time, 'EEE HH:mm'),
                style: const TextStyle(color: muted),
              ),
              HourValue(
                Icons.umbrella_rounded,
                percent(hour.rain),
                context.tr('Precipitation probability', 'احتمال الهطول'),
              ),
              HourValue(
                Icons.air_rounded,
                context.speed(hour.wind),
                context.tr('Wind', 'الرياح'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class HourTile extends StatelessWidget {
  final HourModel hour;
  final bool active;
  final VoidCallback onTap;
  const HourTile(
    this.hour, {
    super.key,
    required this.active,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsetsDirectional.only(end: 7),
      constraints: const BoxConstraints(minWidth: 60),
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
      decoration: BoxDecoration(
        color: active ? blue : const Color(0xfff4f7fc),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(
            context.clock(hour.time),
            style: TextStyle(
              fontSize: 13,
              color: active ? Colors.white : muted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          WeatherIcon(hour.code, day: hour.isDay, size: 31),
          const SizedBox(height: 9),
          Text(
            context.temp(hour.temp),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : ink,
            ),
          ),
        ],
      ),
    ),
  );
}

class HourValue extends StatelessWidget {
  final IconData icon;
  final String value, label;
  const HourValue(this.icon, this.value, this.label, {super.key});
  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: blue, semanticLabel: label),
        const SizedBox(width: 4),
        Text(
          value,
          style: const TextStyle(color: ink, fontWeight: FontWeight.w500),
        ),
      ],
    ),
  );
}
