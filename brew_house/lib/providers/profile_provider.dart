import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/user.dart';
import '../services/token_store.dart';

class ProfileProvider extends ChangeNotifier {
  User? _currentUser;
  List<User> _allUsers = [];
  bool _isLoading = false;

  User? get currentUser => _currentUser;
  List<User> get allUsers => _allUsers;
  bool get isLoading => _isLoading;

  Uri _uri(String path) => Uri.parse('$apiBaseUrl$path');


  Future<void> loadAllProfiles() async {
  try {
    final response = await http.get(_uri('/auth/users'));
    if (response.statusCode == 200) {
      final List<dynamic> json = jsonDecode(response.body);
      _allUsers = json.map((e) => User.fromJson(e)).toList();
    }

    final active = await TokenStore.getActiveAccount();
    if (active != null) {
      final meResponse = await http.get(
        _uri('/auth/me'),
        headers: {'Authorization': 'Bearer ${active.token}'},
      );
      if (meResponse.statusCode == 200) {
        _currentUser = User.fromJson(jsonDecode(meResponse.body));
      } else {
        await TokenStore.clearActive();
        _currentUser = null;
      }
    }
  } catch (e) {
    debugPrint('Error loading profiles: $e');
  } finally {
    _isLoading = false;
    notifyListeners();
  }
}
/*
  // Load all user profiles for switching
  Future<void> loadAllProfiles() async {
    try {
      final stored = await TokenStore.getAccounts();
      _allUsers = stored.map((e) => e.user).toList();
      final active = await TokenStore.getActiveAccount();
      if(active != null){
        final response = await http.get(
          _uri('/auth/me'),
          headers: {'Authorization': 'Bearer ${active.token}'}
          );
        if(response.statusCode == 200){
          _currentUser = User.fromJson(jsonDecode(response.body));
        }
        else {
          await TokenStore.clearActive();
          _currentUser = null;
        }
      }

    } catch (e) {
      debugPrint('Error loading profiles: $e');
    } finally{
      _isLoading = false;
      notifyListeners();
    }
  }
  */






  // Sign up new user profile in PostgreSQL database
  Future<bool> signup(
    String name, String email, String password, String phone, String address
    ) async {
    try {
      final response = await http.post(
        _uri('/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'phone': phone,
          'address': address,
        }),
      );
      if (response.statusCode == 201) {
        final json = jsonDecode(response.body);
        final user = User.fromJson(json['user']);
        await TokenStore.upsertAndActivate(
          StoredAccount(token: json['access_token'], user: user),
          );
        _currentUser = user;
        await loadAllProfiles();
        return true;
      }
    } catch (e) {
      debugPrint('Signup error: $e');
    }
    return false;
  }

Future<bool> login(String email, String password) async {
  try {
    final response = await http.post(
      _uri('/auth/login'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email.trim(),
        'password': password,
      }),
    );

    debugPrint('LOGIN');
    debugPrint('URL: ${_uri('/auth/login')}');
    debugPrint('Email: $email');
    debugPrint('Status: ${response.statusCode}');
    debugPrint('Response: ${response.body}');
  

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final user = User.fromJson(json['user']);

      await TokenStore.upsertAndActivate(
        StoredAccount(
          token: json['access_token'],
          user: user,
        ),
      );

      _currentUser = user;
      await loadAllProfiles();
      return true;
    }
  } catch (e) {
    debugPrint('Login error: $e');
  }

  return false;
}
/*
  // Login existing user profile from PostgreSQL database
  Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        _uri('/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final user = User.fromJson(json['user']);
        await TokenStore.upsertAndActivate(
          StoredAccount(token: json['access_token'], user: user),
        );
        _currentUser = user;
        await loadAllProfiles();
        return true;
      }
    } catch (e) {
      debugPrint('Login error: $e');
    }
    return false;
  }
*/
  // Switch active profile
  void switchProfile(User selectedUser) async{
    await TokenStore.setActive(selectedUser.id);
    _currentUser = selectedUser;
    notifyListeners();
  }

  Future<bool> updateProfile({
    String? name, String? email, String? phone, String? address,
  }) async {
    final token = await TokenStore.getActiveToken();
    if (token == null || _currentUser == null) return false;
    try {
      final response = await http.put(
        _uri('/auth/me'),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
        body: jsonEncode({
          if (name != null) 'name': name,
          if (email != null) 'email': email,
          if (phone != null) 'phone': phone,
          if (address != null) 'address': address,
        }),
      );
      if (response.statusCode == 200) {
        final user = User.fromJson(jsonDecode(response.body));
        _currentUser = user;
        await TokenStore.upsertAndActivate(StoredAccount(token: token, user: user));
        await loadAllProfiles();
        return true;
      }
    } catch (e) {
      debugPrint('Update profile error: $e');
    }
    return false;
  }
// logout current 
  void logout() {
    TokenStore.clearActive();
    _currentUser = null;
    notifyListeners();
  }
}