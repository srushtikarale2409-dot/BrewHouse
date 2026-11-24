import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../services/token_store.dart';

class FavoritesProvider extends ChangeNotifier {
  // 1. Private data store
  Set<String> _favoriteNames = {};  // set are used for storing unique values

  Set<String> get favoriteNames => _favoriteNames;

  bool isFavorite(String name) => _favoriteNames.contains(name);
// Combines base URL + path -> "http://127.0.0.1:8000/favorites/"
  Uri _uri(String path) => Uri.parse('$apiBaseUrl$path');

  Future<Map<String, String>> _headers() async {
    final token = await TokenStore.getActiveToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<void> loadFromDb() async {
    if(await TokenStore.getActiveAccount() == null) return;
    try {
      final response = await http.get(_uri('/favorites'), headers: await _headers());
      if (response.statusCode == 200) {
        final jsonList = jsonDecode(response.body);
        _favoriteNames = Set<String>.from(jsonList['favorite_names']as List);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('FavoritesProvider.loadFromDb failed: $e');
    }
  }

  Future<void> toggleFavorite(String name) async {
    final isCurrentlyFavorite = _favoriteNames.contains(name);
    final path = "/favorites/${Uri.encodeComponent(name)}";
    try {
      final response = isCurrentlyFavorite
          ? await http.delete(_uri(path), headers: await _headers())
          : await http.post(_uri(path), headers: await _headers());

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        _favoriteNames = Set<String>.from(json['favorite_names']as List);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('FavoritesProvider.toggleFavorite failed: $e');
    }
  }
}