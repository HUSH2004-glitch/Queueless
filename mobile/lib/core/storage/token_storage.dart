import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage();
});

class TokenStorage {
  TokenStorage({FlutterSecureStorage? secureStorage})
    : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  static const _tokenKey = 'queueless.access_token';
  final FlutterSecureStorage _secureStorage;

  Future<String?> read() async {
    if (kIsWeb) {
      return (await SharedPreferences.getInstance()).getString(_tokenKey);
    }
    return _secureStorage.read(key: _tokenKey);
  }

  Future<void> write(String token) async {
    if (kIsWeb) {
      await (await SharedPreferences.getInstance()).setString(_tokenKey, token);
      return;
    }
    await _secureStorage.write(key: _tokenKey, value: token);
  }

  Future<void> delete() async {
    if (kIsWeb) {
      await (await SharedPreferences.getInstance()).remove(_tokenKey);
      return;
    }
    await _secureStorage.delete(key: _tokenKey);
  }
}
