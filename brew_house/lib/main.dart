import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'providers/cart_provider.dart';
import 'providers/drink_provider.dart';
import 'providers/favourites_provider.dart';
import 'providers/order_provider.dart';
import 'providers/profile_provider.dart';
import 'screens/splash_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive and pre-open storage boxes
  await Hive.initFlutter();
  await Hive.openBox('orders_box');
  await Hive.openBox('drinks_box');

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DrinkProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
      ],
      child: const BrewHouseApp(),
    ),
  );
}

class BrewHouseApp extends StatelessWidget {
  const BrewHouseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Brew House',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color.fromARGB(255, 120, 94, 83),
        primaryColor: const Color(0xFFE0704A),
        fontFamily: GoogleFonts.poppins().fontFamily,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE0704A),
          brightness: Brightness.dark,
          background: const Color(0xFF1C1512),
        ),
      ),
      home: const SplashPage(),
    );
  }
}