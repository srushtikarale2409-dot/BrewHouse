import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;           
import '../config/api_config.dart';            //contains apiBaseUrl, your backend's base URL.
import '../models/cart_item.dart';
import '../services/token_store.dart';


class CartProvider extends ChangeNotifier {
  final http.Client _client;
  List<CartItem> _items = [];

  // Allow injecting a mock HTTP client during unit tests

  CartProvider({http.Client? client}) : _client = client ?? http.Client();

  List<CartItem> get items => _items;

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice =>
      _items.fold(0.0, (sum, item) => sum + item.totalPrice);

  Uri _uri(String path) => Uri.parse('$apiBaseUrl$path');

  Future<Map<String, String>> _headers() async {
    try {
      final token = await TokenStore.getActiveToken();
      return {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };
    } catch (_) {
      return {'Content-Type': 'application/json'};
    }
  }

  Future<void> loadFromDb({bool checkAuth = true}) async {
    if (checkAuth && await TokenStore.getActiveAccount() == null) return;
    try {
      final response = await _client.get(
        _uri('/cart/'),
        headers: await _headers(),
      );
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        _items = data.map((x) => CartItem.fromJson(x)).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Cart loadFromDb error: $e');
    }
  }

  Future<void> addItem(CartItem newItem) async {
    final existingIndex =
        _items.indexWhere((i) => i.variantKey == newItem.variantKey);
    if (existingIndex != -1) {
      await incrementQuantity(existingIndex);
      return;
    }
    try {
      final response = await _client.post(
        _uri('/cart/'),
        headers: await _headers(),
        body: jsonEncode(newItem.toJson()),
      );
      if (response.statusCode == 201) {
        _items.add(CartItem.fromJson(jsonDecode(response.body)));
        notifyListeners();
      }
    } catch (e) {
      debugPrint('CartProvider.addItem failed: $e');
    }
  }

  Future<void> removeItem(int index) async {
    final item = _items[index];
    if (item.id == null) return;
    try {
      final response = await _client.delete(
        _uri('/cart/${item.id}'),
        headers: await _headers(),
      );
      if (response.statusCode == 204) {
        _items.removeAt(index);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('CartProvider.removeItem failed: $e');
    }
  }

  Future<void> _updateQuantity(int index, int quantity) async {
    final item = _items[index];
    if (item.id == null) return;
    try {
      final response = await _client.put(
        _uri('/cart/${item.id}'),
        headers: await _headers(),
        body: jsonEncode({'quantity': quantity}),
      );
      if (response.statusCode == 200) {
        _items[index] = item.copyWith(quantity: quantity);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('CartProvider.updateQuantity failed: $e');
    }
  }

  Future<void> incrementQuantity(int index) =>
      _updateQuantity(index, _items[index].quantity + 1);

  Future<void> decrementQuantity(int index) async {
    final item = _items[index];
    if (item.quantity <= 1) {
      await removeItem(index);
    } else {
      await _updateQuantity(index, item.quantity - 1);
    }
  }

  Future<void> clearCart() async {
    try {
      final response = await _client.delete(
        _uri('/cart/'),
        headers: await _headers(),
      );
      if (response.statusCode == 204) {
        _items.clear();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('CartProvider.clearCart failed: $e');
    }
  }
}