// lib/pages/favorites_page.dart
import 'package:flutter/material.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  final List<String> favoriteCities = const [
    'Yaoundé',
    'Douala',
    'Paris',
    'New York',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Villes favorites'), backgroundColor: Colors.orange),
      body: ListView.builder(
        itemCount: favoriteCities.length,
        itemBuilder: (context, index) {
          final city = favoriteCities[index];
          return ListTile(
            title: Text(city),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () {
              // Naviguer vers HomePage pour cette ville
            },
          );
        },
      ),
    );
  }
}
