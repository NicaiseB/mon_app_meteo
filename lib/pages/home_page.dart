import 'package:flutter/material.dart';
import '../models/weather.dart';
import '../services/weather_services.dart';
import 'forecast_page.dart';
import 'settings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final WeatherServices _weatherService = WeatherServices();
  final TextEditingController _searchController = TextEditingController();

  Weather? _currentWeather;
  bool _isLoading = false;
  String? _errorMessage;
  String _city = "Yaoundé";

  String getBackgroundImage() {
    if (_currentWeather == null) return 'assets/images/default.jpg';
    final condition = _currentWeather!.condition.toLowerCase();

    if (condition.contains('pluie') ||
        condition.contains('averse') ||
        condition.contains('orage')) {
      return 'assets/images/rainy.jpg';
    } else if (condition.contains('nuage')) {
      return 'assets/images/cloudy.jpg';
    } else if (condition.contains('soleil') || condition.contains('clair')) {
      return 'assets/images/sunny.jpg';
    } else if (_currentWeather!.isDay == 0) {
      return 'assets/images/night.jpg';
    } else {
      return 'assets/images/default.jpg';
    }
  }

  @override
  void initState() {
    super.initState();
    fetchWeather(_city);
  }

  Future<void> fetchWeather(String city) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final weather = await _weatherService.fetchCurrentWeather(city);
      setState(() {
        _currentWeather = weather;
        _city = city;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = "Erreur lors du chargement de la météo";
        _isLoading = false;
      });
    }
  }

  void _onSearch() {
    final city = _searchController.text.trim();
    if (city.isNotEmpty) {
      fetchWeather(city);
      _searchController.clear();
      FocusScope.of(context).unfocus();
    }
  }

  void _onRefresh() => fetchWeather(_city);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      extendBodyBehindAppBar: true, // <-- Important : l'image va sous l'AppBar
      appBar: AppBar(
        title: const Text("🌦️ Météo actuelle"),
        backgroundColor: Colors.transparent, // <-- transparent
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: "Paramètres",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsPage()),
              );
            },
          ),
        ],
      ),
      body: Container(
        height: MediaQuery.of(context).size.height,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(getBackgroundImage()),
            fit: BoxFit.cover, // <-- Couvre tout l’écran
          ),
        ),
        child: Container(
          color: Colors.black.withOpacity(0.3), // Légère teinte lisible
          child: SafeArea(
            child: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                  top: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // 🔍 Barre de recherche
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            style: const TextStyle(color: Colors.black),
                            decoration: InputDecoration(
                              hintText: "Rechercher une ville",
                              hintStyle: const TextStyle(color: Colors.black54),
                              fillColor: Colors.white.withOpacity(0.9),
                              filled: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              prefixIcon: const Icon(Icons.search),
                            ),
                            onSubmitted: (_) => _onSearch(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _onSearch,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueAccent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text("OK"),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    if (_isLoading)
                      const Padding(
                        padding: EdgeInsets.only(top: 100),
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    else if (_errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 100),
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.red,
                          ),
                        ),
                      )
                    else if (_currentWeather != null)
                      Column(
                        children: [
                          Text(
                            _city,
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Image.network(
                            "https:${_currentWeather!.iconUrl}",
                            width: 100,
                            height: 100,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(
                              Icons.cloud,
                              size: 80,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            "${_currentWeather!.temperature.toStringAsFixed(1)}°C",
                            style: const TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            _currentWeather!.condition,
                            style: const TextStyle(
                              fontSize: 20,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 15),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildWeatherInfo(Icons.air,
                                  "${_currentWeather!.windSpeed} km/h"),
                              const SizedBox(width: 20),
                              _buildWeatherInfo(Icons.water_drop,
                                  "${_currentWeather!.humidity}%"),
                              const SizedBox(width: 20),
                              _buildWeatherInfo(
                                  Icons.access_time,
                                  _currentWeather!.isDay == 1
                                      ? "Jour"
                                      : "Nuit"),
                            ],
                          ),
                          const SizedBox(height: 25),
                          Wrap(
                            spacing: 12,
                            runSpacing: 10,
                            alignment: WrapAlignment.center,
                            children: [
                              ElevatedButton.icon(
                                onPressed: _onRefresh,
                                icon: const Icon(Icons.refresh),
                                label: const Text("Actualiser"),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          ForecastPage(city: _city),
                                    ),
                                  );
                                },
                                child:
                                    const Text("Voir prévisions sur 3 jours"),
                              ),
                            ],
                          ),
                        ],
                      )
                    else
                      const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWeatherInfo(IconData icon, String text) {
    return Column(
      children: [
        Icon(icon, color: Colors.white),
        const SizedBox(height: 5),
        Text(
          text,
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
      ],
    );
  }
}
