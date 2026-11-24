// test/models/cart_item_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:brew_house/models/cart_item.dart';

void main() {
  group('CartItem', () {
    test('totalPrice multiplies price by quantity', () {
      // 1. ARRANGE: Set up the test data
      final item = CartItem(
        name: 'Latte', imagePath: 'x.jpg', size: 'M',
        milk: 'Oat', extraShot: false, price: 100.0, quantity: 3,
      );
      // 2. ACT: Execute the method under test
      //Check if 100 * 3 equals 300.0
      expect(item.totalPrice, 300.0);
    });

    test('variantKey combines name/size/milk/extraShot', () {
      final item = CartItem(
        name: 'Latte', imagePath: 'x.jpg', size: 'L',
        milk: 'Oat', extraShot: true, price: 100.0,
      );
      // 3. ASSERT: Verify the result is correct
      expect(item.variantKey, 'Latte|L|Oat|true');
    });

    test('fromJson/toJson round-trip', () {
      final json = {
        'id': 1, 'name': 'Mocha', 'image_path': 'm.jpg', 'size': 'S',
        'milk': 'Whole', 'extra_shot': false, 'price': 250.0, 'quantity': 2,
      };
      final item = CartItem.fromJson(json);
      expect(item.name, 'Mocha');
      expect(item.toJson()['name'], 'Mocha');
    });
  });
}