import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConstant {
  static String baseUrl = dotenv.env['BASE_URL'] ?? 'https://api.weatherapi.com/v1';
  static String apiKey = dotenv.env['WEATHER_API_KEY'] ?? 'clé_introuvable';
}
