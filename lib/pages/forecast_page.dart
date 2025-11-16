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

  List<Forecast>? _forecasts;
  bool _isLoading = false;
  String? _errorMessage;

  String getBackgroundImage() {
    if (_forecasts == null || _forecasts!.isEmpty) {
      return 'assets/images/default.jpg';
    }

    final condition = _forecasts!.first.condition.toLowerCase();
    if (condition.contains('pluie') ||
        condition.contains('averse') ||
        condition.contains('orage')) {
      return 'assets/images/rainy.jpg';
    } else if (condition.contains('nuage')) {
      return 'assets/images/cloudy.jpg';
    } else if (condition.contains('soleil') || condition.contains('clair')) {
      return 'assets/images/sunny.jpg';
    } else {
      return 'assets/images/default.jpg';
    }
  }

  @override
  void initState() {
    super.initState();
    fetchForecast();
  }

  Future<void> fetchForecast() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final forecasts = await _weatherService.fetchForecast(widget.city);
      setState(() {
        _forecasts = forecasts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = "Erreur lors du chargement des prévisions.";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true, // Image sous l’AppBar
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
          color: Colors.black.withOpacity(0.35), // Lisibilité améliorée
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Colors.white))
                  : _errorMessage != null
                      ? Center(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(color: Colors.red, fontSize: 18),
                            textAlign: TextAlign.center,
                          ),
                        )
                      : _forecasts == null || _forecasts!.isEmpty
                          ? const Center(
                              child: Text(
                                "Aucune donnée disponible.",
                                style: TextStyle(color: Colors.white, fontSize: 18),
                              ),
                            )
                          : ListView.builder(
                              physics: const BouncingScrollPhysics(),
                              itemCount: _forecasts!.length,
                              itemBuilder: (context, index) {
                                final forecast = _forecasts![index];
                                return _buildForecastCard(forecast);
                              },
                            ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForecastCard(Forecast forecast) {
    return Card(
      color: Colors.white.withOpacity(0.9),
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // 📅 Date
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  forecast.date,
                  style: const TextStyle(
                    fontSize: 18,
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

            // 🌡️ Températures et icône
            Column(
              children: [
                Image.network(
                  "https:${forecast.iconUrl}",
                  width: 60,
                  height: 60,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.cloud, size: 50, color: Colors.grey),
                ),
                const SizedBox(height: 6),
                Text(
                  "${forecast.maxTemp}° / ${forecast.minTemp}°",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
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
