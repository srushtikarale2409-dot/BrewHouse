import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/drinks_data.dart';
import '../providers/drink_provider.dart';
import '../providers/favourites_provider.dart';
import '../widgets/drink_card.dart';
import 'customize_page.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final drinks = context.watch<DrinkProvider>().drinks;
    final favorites = context.watch<FavoritesProvider>();
    final favoriteDrinks = drinks
        .where((d) => favorites.isFavorite(d['name'] as String))
        .toList();

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 108, 79, 67),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1C1512),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFFF5EBE3)),
        title: const Text(
          'Favorites',
          style: TextStyle(
            color: Color(0xFFF5EBE3),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: favoriteDrinks.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: const BoxDecoration(
                      color: Color(0xFF2A211C),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.favorite_border,
                      color: Color(0xFF8A7466),
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No favorites yet',
                    style: TextStyle(
                      color: Color(0xFFF5EBE3),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Tap the heart on a drink to add it here',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFFF5EBE3), fontSize: 13),
                  ),
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: GridView.builder(
                itemCount: favoriteDrinks.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.78,
                ),
                itemBuilder: (context, index) {
                  final drink = favoriteDrinks[index];
                  final name = drink['name'] as String;
                  return DrinkCard(
                    name: name,
                    price: drink['price'] as String,
                    imagePath: drink['image'] as String,
                    isFavorite: true,
                    onFavoriteToggle: () => favorites.toggleFavorite(name),
                    onAdd: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CustomizePage(
                            name: name,
                            imagePath: drink['image'] as String,
                            basePrice: drink['priceValue'] as double,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
    );
  }
}