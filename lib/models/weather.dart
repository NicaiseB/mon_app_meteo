// lib/models/weather.dart
class Weather {
  final String cityName;
  final double temperature;
  final String condition;
  final String iconUrl;
  final double windSpeed;
  final int humidity;
  final int isDay; // 1 = jour, 0 = nuit

  Weather({
    required this.cityName,
    required this.temperature,
    required this.condition,
    required this.iconUrl,
    required this.windSpeed,
    required this.humidity,
    required this.isDay,
  });

  // Méthode pour créer une instance à partir du JSON de WeatherAPI
  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      cityName: json['location']['name'],
      temperature: json['current']['temp_c'].toDouble(),
      condition: json['current']['condition']['text'],
      iconUrl: "https:${json['current']['condition']['icon']}",
      windSpeed: json['current']['wind_kph'].toDouble(),
      humidity: json['current']['humidity'],
      isDay: json['current']['is_day'], // <-- ajouté ici
    );
  }
}
