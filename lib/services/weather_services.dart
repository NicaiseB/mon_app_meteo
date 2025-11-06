import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/forecast.dart';
import '../models/weather.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class WeatherServices {
  final String baseUrl = "https://api.weatherapi.com/v1";
  final String apiKey = dotenv.env['WEATHER_API_KEY'] ?? "";

  // 🌤️ Météo actuelle
  Future<Weather> fetchCurrentWeather(String city) async {
    final url = Uri.parse("$baseUrl/current.json?key=$apiKey&q=$city&lang=fr");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Weather.fromJson(data);
    } else {
      print("❌ Erreur API météo actuelle : ${response.body}");
      throw Exception("Erreur météo actuelle");
    }
  }

  // 🌦️ Prévision sur 3 jours
  Future<List<ForecastDay>> fetchForecast(String city) async {
    final url = Uri.parse("$baseUrl/forecast.json?key=$apiKey&q=$city&days=3&lang=fr");
    final response = await http.get(url);

    print("🔍 URL utilisée : $url");
    print("📦 Réponse brute : ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['forecast'] == null || data['forecast']['forecastday'] == null) {
        print("⚠️ Aucune donnée de prévision trouvée !");
        throw Exception("Pas de prévision disponible");
      }

      final forecastDays = data['forecast']['forecastday'] as List;
      return forecastDays.map((day) => ForecastDay.fromJson(day)).toList();
    } else {
      print("❌ Erreur API prévision : ${response.statusCode} - ${response.body}");
      throw Exception("Erreur lors de la récupération des prévisions");
    }
  }

  // 🔍 Recherche d'une ville
  Future<List<Map<String, dynamic>>> searchCity(String query) async {
    final url = Uri.parse("$baseUrl/search.json?key=$apiKey&q=$query");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return List<Map<String, dynamic>>.from(data);
    } else {
      print("❌ Erreur lors de la recherche : ${response.body}");
      throw Exception("Erreur recherche ville");
    }
  }
}
