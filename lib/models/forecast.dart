class Forecast {
  final String date;
  final double maxTemp;
  final double minTemp;
  final String condition;
  final String iconUrl;

  Forecast({
    required this.date,
    required this.maxTemp,
    required this.minTemp,
    required this.condition,
    required this.iconUrl,
  });

  factory Forecast.fromJson(Map<String, dynamic> json) {
    final day = json['day'];
    final condition = day['condition'];

    return Forecast(
      date: json['date'] ?? '',
      maxTemp: (day['maxtemp_c'] ?? 0).toDouble(),
      minTemp: (day['mintemp_c'] ?? 0).toDouble(),
      condition: condition['text'] ?? 'Inconnu',
      iconUrl: condition['icon'] ?? '',
    );
  }
}
