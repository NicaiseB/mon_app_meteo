class ForecastDay {
  final String date;
  final String conditionText;
  final String icon;
  final double maxTemp;
  final double minTemp;

  ForecastDay({
    required this.date,
    required this.conditionText,
    required this.icon,
    required this.maxTemp,
    required this.minTemp,
  });

  factory ForecastDay.fromJson(Map<String, dynamic> json) {
    return ForecastDay(
      date: json['date'] ?? '',
      conditionText: json['day']?['condition']?['text'] ?? 'Non disponible',
      icon: json['day']?['condition']?['icon'] ?? '',
      maxTemp: (json['day']?['maxtemp_c'] ?? 0).toDouble(),
      minTemp: (json['day']?['mintemp_c'] ?? 0).toDouble(),
    );
  }
}
