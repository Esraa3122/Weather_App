import 'package:flutter/material.dart';
import 'package:weather_app/views/home_view.dart';
import 'package:weather_app/widgets/weather_text.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1100), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeView()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff112bcd), blue, Color(0xff0cb5fa)],
        ),
      ),
      child: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.75, end: 1),
          curve: Curves.easeOutBack,
          duration: const Duration(milliseconds: 800),
          builder: (_, scale, child) =>
              Transform.scale(scale: scale, child: child),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(31),
                child: Image.asset('assets/sky/logo.png', width: 112),
              ),
              const SizedBox(height: 18),
              const Text(
                'Breeze',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 42,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1.5,
                ),
              ),
              Text(
                context.tr('Your weather, at a glance', 'طقس مدينتك في لمحة'),
                style: const TextStyle(color: Colors.white, fontSize: 17),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
