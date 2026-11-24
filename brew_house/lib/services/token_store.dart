import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user.dart';

/// One account you've logged into on this device, remembered together
/// with its JWT so ProfilePage's "Switch Profile" can hop between
/// accounts without re-entering a password each time.
class StoredAccount {
  final String token;
  final User user;
  StoredAccount({required this.token, required this.user});

  factory StoredAccount.fromJson(Map<String, dynamic> json) => StoredAccount(
        token: json['token'] as String,
        user: User.fromJson(json['user'] as Map<String, dynamic>),
      );

  Map<String, dynamic> toJson() => {
        'token': token,
        'user': {
          'id': user.id,
          'name': user.name,
          'email': user.email,
          'phone': user.phone,
          'address': user.address,
        },
      };
}

class TokenStore {
  TokenStore._();
  static const _storage = FlutterSecureStorage();
  static const _accountsKey = 'brewhouse_accounts';
  static const _activeIdKey = 'brewhouse_active_id';

  static Future<List<StoredAccount>> getAccounts() async {
    final raw = await _storage.read(key: _accountsKey);
    if (raw == null || raw.isEmpty) return [];
    final List list = jsonDecode(raw);
    return list.map((e) => StoredAccount.fromJson(e)).toList();
  }

  static Future<void> _saveAccounts(List<StoredAccount> accounts) async {
    await _storage.write(
      key: _accountsKey,
      value: jsonEncode(accounts.map((a) => a.toJson()).toList()),
    );
  }

  /// Adds/updates an account after a successful login or register,
  /// and marks it as the currently active one.
  static Future<void> upsertAndActivate(StoredAccount account) async {
    final accounts = await getAccounts();
    final idx = accounts.indexWhere((a) => a.user.id == account.user.id);
    if (idx == -1) {
      accounts.add(account);
    } else {
      accounts[idx] = account;
    }
    await _saveAccounts(accounts);
    await _storage.write(key: _activeIdKey, value: account.user.id.toString());
  }

  static Future<void> setActive(int userId) async {
    await _storage.write(key: _activeIdKey, value: userId.toString());
  }

  static Future<StoredAccount?> getActiveAccount() async {
    final activeId = await _storage.read(key: _activeIdKey);
    if (activeId == null) return null;
    final accounts = await getAccounts();
    try {
      return accounts.firstWhere((a) => a.user.id.toString() == activeId);
    } catch (_) {
      return null;
    }
  }

  static Future<String?> getActiveToken() async {
    return (await getActiveAccount())?.token;
  }

  static Future<void> clearActive() async {
    await _storage.delete(key: _activeIdKey);
  }
}