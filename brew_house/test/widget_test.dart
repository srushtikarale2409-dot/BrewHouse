import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:brew_house/main.dart';
import 'package:brew_house/providers/cart_provider.dart';
import 'package:brew_house/providers/drink_provider.dart';
import 'package:brew_house/providers/favourites_provider.dart';
import 'package:brew_house/providers/order_provider.dart';
import 'package:brew_house/providers/profile_provider.dart';

void main() {
  testWidgets('Brew House App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      //Arrange: Set up test environment by wrapping BrewHouseApp with necessary providers and mock services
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

    // Verify Brew House branding is present on startup
    expect(find.text('Brew House'), findsOneWidget);

    // Advance frame
    await tester.pump(const Duration(milliseconds: 100));
  });
}
