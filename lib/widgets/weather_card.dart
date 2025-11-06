// lib/widgets/weather_card.dart
import 'package:flutter/material.dart';
import '../theme/app_text_styles.dart';

class WeatherCard extends StatelessWidget {
  final String city;
  final String condition;
  final String temperature;
  final String iconUrl;

  const WeatherCard({
    super.key,
    required this.city,
    required this.condition,
    required this.temperature,
    required this.iconUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.black.withOpacity(0.3),
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(city, style: AppTextStyles.headline),
            const SizedBox(height: 8),
            if (iconUrl.isNotEmpty)
              Image.network('https:$iconUrl', width: 80, height: 80),
            const SizedBox(height: 8),
            Text('$temperature°C', style: AppTextStyles.temp),
            Text(condition, style: AppTextStyles.condition),
          ],
        ),
      ),
    );
  }
}
