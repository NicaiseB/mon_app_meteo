import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/forecast.dart';
import '../services/weather_services.dart';

extension StringCasingExtension on String {
  String capitalize() =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
}

class ForecastPage extends StatefulWidget {
  final String city;
  const ForecastPage({super.key, required this.city});

  @override
  State<ForecastPage> createState() => _ForecastPageState();
}

class _ForecastPageState extends State<ForecastPage> {
  final WeatherServices _weatherService = WeatherServices();
  List<Forecast>? _forecasts;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    fetchForecast();
  }

  /// 🔄 Récupère les prévisions via WeatherServices
  Future<void> fetchForecast() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Appel compatible avec WeatherServices (days = 5 par défaut)
      final forecasts = await _weatherService.fetchForecast(widget.city);
      setState(() {
        _forecasts = forecasts.take(5).toList(); // Limite à 5 jours
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = "Erreur lors du chargement des prévisions.";
        _isLoading = false;
      });
      print("❌ Erreur ForecastPage.fetchForecast: $e");
    }
  }

  /// Formate la date pour affichage : Aujourd’hui, Demain, nom du jour
  String formatForecastDate(String dateString, int index) {
    DateTime date = DateTime.parse(dateString);

    if (index == 0) return "Aujourd’hui";
    if (index == 1) return "Demain";

    final formatter = DateFormat.EEEE('fr_FR');
    return formatter.format(date).capitalize();
  }

  /// Retourne l'image de fond selon la météo du premier jour
  String getBackgroundImage() {
    if (_forecasts == null || _forecasts!.isEmpty) {
      return 'assets/images/default.jpg';
    }

    final condition = _forecasts!.first.condition.toLowerCase();
    if (condition.contains("pluie") ||
        condition.contains("averse") ||
        condition.contains("orage")) {
      return 'assets/images/rainy.jpg';
    } else if (condition.contains("nuage")) {
      return 'assets/images/cloudy.jpg';
    } else if (condition.contains("soleil") ||
        condition.contains("ensoleillé") ||
        condition.contains("clair")) {
      return 'assets/images/sunny.jpg';
    }
    return 'assets/images/default.jpg';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("Prévisions - ${widget.city}"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(getBackgroundImage()),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          color: Colors.black.withOpacity(0.35),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.white))
                  : _errorMessage != null
                      ? Center(
                          child: Text(
                            _errorMessage!,
                            style:
                                const TextStyle(color: Colors.red, fontSize: 18),
                            textAlign: TextAlign.center,
                          ),
                        )
                      : _forecasts == null || _forecasts!.isEmpty
                          ? const Center(
                              child: Text(
                                "Aucune donnée disponible.",
                                style: TextStyle(
                                    color: Colors.white, fontSize: 18),
                              ),
                            )
                          : ListView.builder(
                              itemCount: _forecasts!.length,
                              physics: const BouncingScrollPhysics(),
                              itemBuilder: (context, index) {
                                final forecast = _forecasts![index];
                                return _buildForecastCard(forecast, index);
                              },
                            ),
            ),
          ),
        ),
      ),
    );
  }

  /// Carte individuelle d'une prévision
  Widget _buildForecastCard(Forecast forecast, int index) {
    return Card(
      color: Colors.white.withOpacity(0.90),
      elevation: 6,
      margin: const EdgeInsets.only(bottom: 18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // DATE + CONDITION
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatForecastDate(forecast.date, index),
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  forecast.condition,
                  style: const TextStyle(color: Colors.black54),
                ),
              ],
            ),

            // TEMPÉRATURE + ICÔNE METEO
            Column(
              children: [
                Image.network(
                  "https:${forecast.iconUrl}",
                  width: 50,
                  height: 50,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.cloud, size: 44, color: Colors.grey),
                ),
                const SizedBox(height: 6),
                Text(
                  "${forecast.maxTemp.round()}° / ${forecast.minTemp.round()}°",
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
