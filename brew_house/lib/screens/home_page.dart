import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/drinks_data.dart';
import '../providers/cart_provider.dart';
import '../providers/drink_provider.dart';
import '../providers/favourites_provider.dart';
import '../widgets/category_chip.dart';
import '../widgets/drink_card.dart';
import '../widgets/fade_in_item.dart';
import '../utils/page_transitions.dart';
import 'customize_page.dart';
import 'cart_page.dart';
import 'favorites_page.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedCategory = 0;
  int selectedNavIndex = 0;
  String searchQuery = '';
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<DrinkProvider>().loadFromDb();
      }
    });
  }

  List<Map<String, Object>> getFilteredDrinks(List<Map<String, Object>> allDrinks) {
    final query = searchQuery.trim().toLowerCase();
    return allDrinks.where((d) {
      final matchesCategory = query.isNotEmpty || d['category'] == selectedCategory;
      final matchesQuery =
          query.isEmpty || (d['name'] as String).toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openTab(int index) {
    setState(() => selectedNavIndex = index);

    Widget? destination;
    if (index == 1) destination = const FavoritesPage();
    if (index == 2) destination = const CartPage();
    //if (index == 3) destination = const CartPage();
    if (index == 3) destination = const ProfilePage();

    if (destination != null) {
      Navigator.push(
        context,
        fadeSlideRoute(destination),
      ).then((_) {
        setState(() => selectedNavIndex = 0);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final allDrinks = context.watch<DrinkProvider>().drinks;
    final filteredDrinks = getFilteredDrinks(allDrinks);
    final cartItemCount = context.watch<CartProvider>().itemCount;
    final favorites = context.watch<FavoritesProvider>();
    final isSearching = searchQuery.trim().isNotEmpty;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Good evening',
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.black, //Color.fromARGB(255, 162, 76, 23),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'What\'s brewing?',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFF5EBE3),
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => _openTab(3),
                    child: const CircleAvatar(
                      radius: 22,
                      backgroundColor: Color(0xFFE0704A),
                      child: Icon(
                        Icons.person,
                        color: Color(0xFF1C1512),
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => searchQuery = value),
                style: const TextStyle(color: Color(0xFFF5EBE3)),
                decoration: InputDecoration(
                  hintText: 'Search drinks',
                  hintStyle: const TextStyle(color: Color(0xFF8A7466)),
                  prefixIcon: const Icon(Icons.search, color: Color(0xFF8A7466)),
                  suffixIcon: isSearching
                      ? IconButton(
                          icon: const Icon(Icons.close, color: Color(0xFF8A7466)),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => searchQuery = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: const Color(0xFF2A211C),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (!isSearching) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(
                    'assets/images/banner.jpg',
                    height: 150,
                    fit: BoxFit.contain,
                    alignment: Alignment.centerLeft,
                    width: double.infinity,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 110,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A211C),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.local_cafe,
                          color: Color(0xFFE0704A),
                          size: 32,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (!isSearching) ...[
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      return CategoryChip(
                        label: categories[index],
                        isSelected: selectedCategory == index,
                        onTap: () => setState(() => selectedCategory = index),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Expanded(
                child: filteredDrinks.isEmpty
                    ? Center(
                        child: Text(
                          isSearching
                              ? 'No drinks match "$searchQuery"'
                              : 'No drinks in this category yet',
                          style: const TextStyle(color: Color(0xFF8A7466)),
                        ),
                      )
                    : GridView.builder(
                        itemCount: filteredDrinks.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.78,
                        ),
                        itemBuilder: (context, index) {
                          final drink = filteredDrinks[index];
                          final name = drink['name'] as String;
                          return FadeInItem(
                            index: index,
                            child: DrinkCard(
                              name: name,
                              price: drink['price'] as String,
                              imagePath: drink['image'] as String,
                              isFavorite: favorites.isFavorite(name),
                              onFavoriteToggle: () =>
                                  favorites.toggleFavorite(name),
                              onAdd: () {
                                Navigator.push(
                                  context,
                                  fadeSlideRoute(CustomizePage(
                                    name: name,
                                    imagePath: drink['image'] as String,
                                    basePrice: drink['priceValue'] as double,
                                  )),
                                );
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedNavIndex,
        backgroundColor: const Color(0xFF1C1512),
        selectedItemColor: const Color(0xFFE0704A),
        unselectedItemColor: const Color(0xFF5C4C42),
        showSelectedLabels: false,
        showUnselectedLabels: false,
        onTap: _openTab,
        items: [
          const BottomNavigationBarItem(
              icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Badge(
              label: Text('${favorites.favoriteNames.length}'),
              isLabelVisible: favorites.favoriteNames.isNotEmpty,
              child: const Icon(Icons.favorite_border),
            ),
            label: 'Favorites',
          ),
          BottomNavigationBarItem(
            icon: Badge(
              label: Text('$cartItemCount'),
              isLabelVisible: cartItemCount > 0,
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            label: 'Cart',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}