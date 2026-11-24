// test/providers/cart_provider_test.dart
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:brew_house/models/cart_item.dart';
import 'package:brew_house/providers/cart_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CartProvider Unit Tests', () {
    test('loadFromDb populates items on 200 response', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode([
            {
              'id': 1,
              'name': 'Latte',
              'image_path': 'l.jpg',
              'size': 'M',
              'milk': 'Oat',
              'extra_shot': false,
              'price': 100.0,
              'quantity': 2,
            }
          ]),
          200,
        );
      });
      //Mocking HTTP requests and setting up a fake server response.

      final cart = CartProvider(client: mockClient);
      await cart.loadFromDb(checkAuth: false);
      //Check if only 1 item is added

      expect(cart.items.length, 1);
      expect(cart.items.first.name, 'Latte');
      expect(cart.itemCount, 2);
      expect(cart.totalPrice, 200.0);
    });

    test('loadFromDb keeps items empty on 500 server error', () async {
      final mockClient = MockClient((request) async => http.Response('', 500));
      final cart = CartProvider(client: mockClient);
      await cart.loadFromDb(checkAuth: false);
      expect(cart.items, isEmpty);
      expect(cart.itemCount, 0);
      expect(cart.totalPrice, 0.0);
    });

    test('loadFromDb catches network exception gracefully', () async {
      final mockClient =
          MockClient((request) async => throw Exception('Connection refused'));
      final cart = CartProvider(client: mockClient);
      await expectLater(cart.loadFromDb(checkAuth: false), completes);
      expect(cart.items, isEmpty);
    });

    test('addItem sends POST and appends item on 201 response', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'POST');
        return http.Response(
          jsonEncode({
            'id': 10,
            'name': 'Cappuccino',
            'image_path': 'c.jpg',
            'size': 'S',
            'milk': 'Almond',
            'extra_shot': true,
            'price': 150.0,
            'quantity': 1,
          }),
          201,
        );
      });

      final cart = CartProvider(client: mockClient);
      final newItem = CartItem(
        name: 'Cappuccino',
        imagePath: 'c.jpg',
        size: 'S',
        milk: 'Almond',
        extraShot: true,
        price: 150.0,
      );

      await cart.addItem(newItem);

      expect(cart.items.length, 1);
      expect(cart.items.first.name, 'Cappuccino');
      expect(cart.items.first.id, 10);
      expect(cart.totalPrice, 150.0);
    });

    test('clearCart sends DELETE and empties items list', () async {
      final mockClient = MockClient((request) async {
        return http.Response('', 204);
      });

      final cart = CartProvider(client: mockClient);
      await cart.clearCart();
      expect(cart.items, isEmpty);
    });
  });
}