/*import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../data/drinks_data.dart' as static_data;

class DrinkProvider extends ChangeNotifier {
  List<Map<String, Object>> _drinks = static_data.drinks;
  bool _isLoading = false;

  List<Map<String, Object>> get drinks => _drinks;
  bool get isLoading => _isLoading;

  Uri _uri(String path) => Uri.parse('$apiBaseUrl$path');

  Future<void> loadFromDb() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await http.get(_uri('/drinks/'));
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        if (data.isNotEmpty) {
          _drinks = data.map<Map<String, Object>>((e) {
            final priceVal = (e['price_value'] as num).toDouble();
            return {
              'id': e['id'],
              'name': e['name'] as String,
              'price': priceVal.toStringAsFixed(1),
              'priceValue': priceVal,
              'image': e['image'] as String,
              'category': e['category'] as int,
            };
          }).toList();
        }
      }
    } catch (e) {
      debugPrint('DrinkProvider.loadFromDb failed: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
*/
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart'; // Contains apiBaseUrl (e.g. http://127.0.0.1:8000)

// DrinkProvider manages the state of drinks fetched dynamically from the PostgreSQL/FastAPI backend and cached in Hive.
class DrinkProvider extends ChangeNotifier {
  List<Map<String, Object>> _drinks = []; // Stores all drinks fetched from backend / Hive cache
  bool _isLoading = false;                // Tracks loading state for UI spinners/placeholders

  List<Map<String, Object>> get drinks => _drinks; // Getter to access drinks list in UI
  bool get isLoading => _isLoading;                // Getter to check if data is currently loading

  Box? get _box =>
      Hive.isBoxOpen('drinks_box') ? Hive.box('drinks_box') : null;

  // Helper method to construct full backend API URIs (e.g. http://127.0.0.1:8000/drinks/)
  Uri _uri(String path) => Uri.parse('$apiBaseUrl$path');

  List<Map<String, Object>> _parseDrinks(List data) {
    return data.map<Map<String, Object>>((e) {
      final priceVal = (e['price_value'] as num).toDouble();
      return {
        'id': e['id'],
        'name': e['name'] as String,
        'price': priceVal.toStringAsFixed(1),
        'priceValue': priceVal,
        'image': e['image'] as String,
        'category': e['category'] as int,
      };
    }).toList();
  }

  // Fetches drinks list dynamically from the backend database (GET /drinks/) with Hive caching
  Future<void> loadFromDb() async {
    // 1. Load instantly from local Hive cache if available
    try {
      if (_box != null) {
        final cachedJson = _box!.get('drinks_list');
        if (cachedJson != null) {
          final List cachedData = jsonDecode(cachedJson as String);
          _drinks = _parseDrinks(cachedData);
          debugPrint('📦 [HIVE] Loaded ${_drinks.length} drinks instantly from local Hive box ("drinks_box")');
          notifyListeners();
        } else {
          debugPrint('📦 [HIVE] No cached drinks found in Hive yet.');
        }
      }
    } catch (e) {
      debugPrint('DrinkProvider: failed to load from Hive cache: $e');
    }

    if (_drinks.isEmpty) {
      _isLoading = true;
      notifyListeners();
    }

    // 2. Fetch fresh drinks from backend API
    try {
      final response = await http.get(_uri('/drinks/'));
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        _drinks = _parseDrinks(data);

        // Cache fresh data in Hive
        if (_box != null) {
          await _box!.put('drinks_list', response.body);
          debugPrint('🌐 [API -> HIVE] Fetched latest ${_drinks.length} drinks from server and updated Hive cache!');
        }
      }
    } catch (e) {
      debugPrint('DrinkProvider.loadFromDb network failed (using Hive cache): $e');
    } finally {
      _isLoading = false;
      notifyListeners(); // Notify widgets to re-render UI with latest drinks
    }
  }
}



