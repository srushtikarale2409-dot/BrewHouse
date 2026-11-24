import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../services/token_store.dart';

class OrderProvider extends ChangeNotifier {
  List<Order> _orders = [];

  List<Order> get orders => List.unmodifiable(_orders);

  Box? get _box =>
      Hive.isBoxOpen('orders_box') ? Hive.box('orders_box') : null;

  Uri _uri(String path) => Uri.parse('$apiBaseUrl$path');

  Future<Map<String, String>> _headers() async {
    final token = await TokenStore.getActiveToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<void> loadFromDb() async {
    final account = await TokenStore.getActiveAccount();

    // No one logged in -> clear whatever was showing and stop.
    if (account == null) {
      _orders = [];
      notifyListeners();
      return;
    }

    // NEW: cache key is unique per user, so profiles never see each other's orders.
    final cacheKey = 'orders_list_${account.user.id}';

    // 1. Load cached orders instantly from Hive (for THIS user only)
    try {
      if (_box != null) {
        final cachedJson = _box!.get(cacheKey);
        if (cachedJson != null) {
          final List cachedData = jsonDecode(cachedJson as String);
          _orders = cachedData
              .map((e) => Order.fromJson(e as Map<String, dynamic>))
              .toList();
          debugPrint(
              '📦 [HIVE] Loaded ${_orders.length} orders instantly for user ${account.user.id} from "$cacheKey"');
          notifyListeners();
        } else {
          // No cache for this user yet -> don't keep showing a previous user's orders.
          _orders = [];
          notifyListeners();
          debugPrint('📦 [HIVE] No cached orders found for user ${account.user.id}.');
        }
      }
    } catch (e) {
      debugPrint('OrderProvider: failed to load from Hive cache: $e');
    }

    // 2. Fetch fresh orders from backend
    try {
      final response = await http.get(_uri('/orders/'), headers: await _headers());
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        _orders = data.map((e) => Order.fromJson(e)).toList();

        // Cache to Hive under this user's own key
        if (_box != null) {
          await _box!.put(cacheKey, response.body);
          debugPrint(
              '🌐 [API -> HIVE] Synchronized ${_orders.length} orders for user ${account.user.id} into "$cacheKey"');
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint('OrderProvider.loadFromDb network failed (using Hive cache): $e');
    }
  }

  Future<Order> placeOrder(
    List<CartItem> cartItems,
    double total, {
    String paymentMethod = 'Cash',
  }) async {
    final response = await http.post(
      _uri('/orders/'),
      headers: await _headers(),
      body: jsonEncode({
        'items': cartItems.map((i) => i.toJson()).toList(),
        'total': total,
        'payment_method': paymentMethod,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to place order (${response.statusCode}): ${response.body}');
    }

    final order = Order.fromJson(jsonDecode(response.body));
    _orders.insert(0, order);

    // Save updated orders list into Hive under this user's own key
    try {
      final account = await TokenStore.getActiveAccount();
      if (_box != null && account != null) {
        final cacheKey = 'orders_list_${account.user.id}';
        final updatedJson = jsonEncode(_orders.map((o) => o.toJson()).toList());
        await _box!.put(cacheKey, updatedJson);
        debugPrint('📦 [HIVE] Persisted new order ${order.id} into "$cacheKey"');
      }
    } catch (e) {
      debugPrint('OrderProvider: failed to persist order to Hive: $e');
    }

    notifyListeners();
    return order;
  }
}