// lib/widgets/forecast_list.dart
import 'package:flutter/material.dart';

class ForecastList extends StatelessWidget {
  final List<dynamic> forecastDays;

  const ForecastList({super.key, required this.forecastDays});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: forecastDays.length,
      itemBuilder: (context, index) {
        final day = forecastDays[index];
        final date = day['date'];
        final info = day['day'];
        final condition = info['condition']['text'];
        final icon = 'https:${info['condition']['icon']}';
        final min = info['mintemp_c'];
        final max = info['maxtemp_c'];

        return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: ListTile(
            leading: Image.network(icon, width: 50, height: 50),
            title: Text(condition),
            subtitle: Text('📅 $date\n🌡️ $min°C - $max°C'),
          ),
        );
      },
    );
  }
}
