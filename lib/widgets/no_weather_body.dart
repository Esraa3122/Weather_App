import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:weather_app/widgets/weather_text.dart';

class NoWeatherBody extends StatelessWidget {
  final String message;
  final bool loading;
  final VoidCallback? retry;
  const NoWeatherBody({
    super.key,
    required this.message,
    this.loading = false,
    this.retry,
  });
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Lottie.asset(
            loading
                ? 'assets/lottie/Weather.json'
                : 'assets/lottie/No Data.json',
            height: 118,
            repeat: loading,
          ),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: muted, fontSize: 16),
          ),
          if (retry != null) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: retry,
              icon: const Icon(Icons.refresh),
              label: Text(context.tr('Try again', 'إعادة المحاولة')),
            ),
          ],
        ],
      ),
    ),
  );
}

class WeatherStatus extends StatelessWidget {
  final String city;
  final String? error;
  final bool loading;
  final VoidCallback retry, search;
  const WeatherStatus({
    super.key,
    required this.city,
    required this.error,
    required this.loading,
    required this.retry,
    required this.search,
  });
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      children: [
        Text(
          city,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        NoWeatherBody(
          message:
              error ?? context.tr('Checking the weather…', 'جارٍ تحديث الطقس…'),
          loading: loading,
          retry: loading ? null : retry,
        ),
        TextButton.icon(
          onPressed: search,
          icon: const Icon(Icons.search),
          label: Text(context.tr('Choose a different city', 'اختر مدينة أخرى')),
        ),
      ],
    ),
  );
}
