import 'package:flutter/material.dart';
import 'package:weather_app/models/weather_model.dart';
import 'package:weather_app/widgets/weather_text.dart';

class ContainerGradient extends StatelessWidget {
  final WeatherModel weather;
  final Widget child;
  const ContainerGradient({
    super.key,
    required this.weather,
    required this.child,
  });
  String get scene => switch (weather.code) {
    71 || 73 || 75 || 77 || 85 || 86 => 'snow',
    >= 51 => 'storm',
    _ => weather.isDay ? 'day' : 'night',
  };
  @override
  Widget build(BuildContext context) {
    final cloudy =
        weather.code == 3 || weather.code == 45 || weather.code == 48;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(34)),
      child: Stack(
        children: [
          Positioned.fill(
            child: Transform.flip(
              flipX: context.ar,
              child: Image.asset(
                'assets/sky/$scene.webp',
                fit: BoxFit.cover,
                alignment: Alignment(.35, scene == "night" ? -1 : -.35),
                color: cloudy ? const Color(0xbb64758a) : null,
                colorBlendMode: BlendMode.srcOver,
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.centerStart,
                  end: AlignmentDirectional.centerEnd,
                  colors: const [Color(0x98112654), Color(0x08062245)],
                ),
              ),
            ),
          ),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x55061d48),
                    Colors.transparent,
                    Color(0x90041c39),
                  ],
                  stops: [0, .42, 1],
                ),
              ),
            ),
          ),
          DefaultTextStyle(
            style: TextStyle(
              fontFamily: context.ar ? 'Tajawal' : 'Roboto',
              color: Colors.white,
              fontSize: 15,
            ),
            child: child,
          ),
        ],
      ),
    );
  }
}
