import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/favourites_provider.dart';
import '../providers/order_provider.dart';
import '../providers/profile_provider.dart';
import 'home_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadAndContinue();
      }
    });
  }

  Future<void> _loadAndContinue() async {
    final cart = context.read<CartProvider>();
    final favorites = context.read<FavoritesProvider>();
    final orders = context.read<OrderProvider>();
    final profile = context.read<ProfileProvider>();

    await Future.wait([
      cart.loadFromDb().catchError((e) {
        debugPrint('Splash: cart.loadFromDb failed: $e');
      }),
      favorites.loadFromDb().catchError((e) {
        debugPrint('Splash: favorites.loadFromDb failed: $e');
      }),
      orders.loadFromDb().catchError((e) {
        debugPrint('Splash: orders.loadFromDb failed: $e');
      }),
      profile.loadAllProfiles().catchError((e) {
        debugPrint('Splash: profile.loadAllProfiles failed: $e');
      }),
      Future.delayed(const Duration(milliseconds: 6)),
    ]);

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const HomePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1512),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(
                color: Color(0xFFE0704A),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.local_cafe,
                  color: Color(0xFF1C1512), size: 40),
            ),
            const SizedBox(height: 20),
            const Text(
              'Brew House',
              style: TextStyle(
                color: Color(0xFFF5EBE3),
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 24),
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                valueColor: AlwaysStoppedAnimation(Color(0xFFE0704A)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}