import 'package:flutter/material.dart';
import '../models/forecast.dart';
import '../services/weather_services.dart';

class ForecastPage extends StatefulWidget {
  final String city;
  const ForecastPage({super.key, required this.city});

  @override
  State<ForecastPage> createState() => _ForecastPageState();
}

class _ForecastPageState extends State<ForecastPage> {
  final WeatherServices _weatherService = WeatherServices();
  List<ForecastDay> _forecasts = [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    fetchForecast(widget.city);
  }

  Future<void> fetchForecast(String city) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final forecasts = await _weatherService.fetchForecast(city);
      setState(() {
        _forecasts = forecasts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = "Erreur lors du chargement des prévisions";
        _isLoading = false;
      });
    }
  }

  // 🌤️ Déterminer l'image de fond selon la condition météo
  String getBackgroundImage() {
    if (_forecasts.isEmpty) return 'assets/images/default.jpg';
    final condition = _forecasts.first.conditionText.toLowerCase();

    if (condition.contains('pluie') ||
        condition.contains('averse') ||
        condition.contains('orage')) {
      return 'assets/images/rainy.jpg';
    } else if (condition.contains('nuage')) {
      return 'assets/images/cloudy.jpg';
    } else if (condition.contains('soleil') || condition.contains('clair')) {
      return 'assets/images/sunny.jpg';
    } else if (condition.contains('nuit')) {
      return 'assets/images/night.jpg';
    } else {
      return 'assets/images/default.jpg';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 🌄 Fond d’écran dynamique
          Positioned.fill(
            child: Image.asset(
              getBackgroundImage(),
              fit: BoxFit.cover,
            ),
          ),

          // 🌫️ Filtre sombre pour lisibilité
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.4),
            ),
          ),

          // 🌤️ Contenu principal
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // 🔙 Bouton retour
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "Prévisions sur 3 jours - ${widget.city}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // 📆 Liste des prévisions
                  Expanded(
                    child: _isLoading
                        ? const Center(
                            child:
                                CircularProgressIndicator(color: Colors.white),
                          )
                        : _errorMessage != null
                            ? Center(
                                child: Text(
                                  _errorMessage!,
                                  style: const TextStyle(
                                    color: Colors.redAccent,
                                    fontSize: 18,
                                  ),
                                ),
                              )
                            : _forecasts.isEmpty
                                ? const Center(
                                    child: Text(
                                      "Aucune prévision disponible.",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                      ),
                                    ),
                                  )
                                : ListView.builder(
                                    itemCount: _forecasts.length,
                                    itemBuilder: (context, index) {
                                      final forecast = _forecasts[index];
                                      return Card(
                                        color: Colors.white.withOpacity(0.85),
                                        margin: const EdgeInsets.symmetric(
                                            vertical: 8),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                        child: ListTile(
                                          leading: Image.network(
                                            "https:${forecast.icon}",
                                            width: 50,
                                            height: 50,
                                            errorBuilder:
                                                (context, error, stackTrace) =>
                                                    const Icon(
                                              Icons.cloud,
                                              color: Colors.blueGrey,
                                              size: 40,
                                            ),
                                          ),
                                          title: Text(
                                            forecast.date,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold),
                                          ),
                                          subtitle:
                                              Text(forecast.conditionText),
                                          trailing: Text(
                                            "${forecast.maxTemp.toStringAsFixed(1)}° / ${forecast.minTemp.toStringAsFixed(1)}°",
                                            style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w500),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
