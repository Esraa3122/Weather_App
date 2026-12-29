import 'package:flutter/material.dart';
import 'package:weather_app/widgets/weather_text.dart';

class WeatherCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const WeatherCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(17),
  });
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      boxShadow: const [
        BoxShadow(
          color: Color(0x060e3578),
          offset: Offset(0, 5),
          blurRadius: 18,
        ),
      ],
    ),
    child: child,
  );
}

class SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget? action;
  const SectionTitle(this.icon, this.title, {super.key, this.action});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: blue, size: 21),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          title,
          style: const TextStyle(
            color: ink,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      ?action,
    ],
  );
}

class WeatherIcon extends StatelessWidget {
  final int code;
  final bool day;
  final double size;
  const WeatherIcon(this.code, {super.key, this.day = true, this.size = 36});
  @override
  Widget build(BuildContext context) {
    if (code < 2 && !day) {
      return Icon(
        Icons.nightlight_round,
        color: const Color(0xffedb636),
        size: size,
        semanticLabel: context.condition(code, day: day),
      );
    }
    if (code == 3 || code == 45 || code == 48) {
      return Icon(
        code == 3 ? Icons.cloud_rounded : Icons.foggy,
        size: size,
        color: const Color(0xff96b0d0),
        semanticLabel: context.condition(code),
      );
    }
    final image = switch (code) {
      0 || 1 => 'clear',
      2 => 'cloudy',
      71 || 73 || 75 || 77 || 85 || 86 => 'snow',
      >= 95 => 'thunderstorm',
      _ => 'rainy',
    };
    if (!day && code == 2) {
      return SizedBox.square(
        dimension: size,
        child: Stack(
          children: [
            Icon(
              Icons.nightlight_round,
              size: size * .72,
              color: const Color(0xffedb636),
            ),
            Align(
              alignment: Alignment.bottomRight,
              child: Icon(
                Icons.cloud_rounded,
                size: size * .84,
                color: const Color(0xffafc7ed),
              ),
            ),
          ],
        ),
      );
    }
    return Image.asset(
      'assets/images/$image.png',
      width: size,
      height: size,
      semanticLabel: context.condition(code, day: day),
    );
  }
}
