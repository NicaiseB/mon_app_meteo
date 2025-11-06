import 'package:flutter/material.dart';
import '../models/weather.dart';
import '../services/weather_services.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  final WeatherServices _weatherService = WeatherServices();

  // ignore: unused_field
  Weather? _weather;
  bool _isLoading = false;

  Future<void> _searchWeather() async {
    final city = _controller.text.trim();
    if (city.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final weather = await _weatherService.fetchCurrentWeather(city);
      setState(() {
        _weather = weather;
        _isLoading = false;
      });

      // ✅ Retour automatique vers HomePage avec la ville trouvée
      Navigator.pop(context, weather.cityName);
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Ville introuvable. Vérifie le nom et réessaie."),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Rechercher une ville"),
        backgroundColor: Colors.green,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: "Nom de la ville",
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _searchWeather,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onSubmitted: (_) => _searchWeather(),
            ),
            const SizedBox(height: 30),
            if (_isLoading)
              const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
