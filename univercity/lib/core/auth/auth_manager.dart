import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:unipp/shared/models/user_model.dart';

class AuthManager {
  static const _storage = FlutterSecureStorage();

  static const _keyAccessToken = 'access_token';
  static const _keyRefreshToken = 'refresh_token';
  static const _keyUser = 'current_user';

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      _storage.write(key: _keyAccessToken, value: accessToken),
      _storage.write(key: _keyRefreshToken, value: refreshToken),
    ]);
  }

  Future<void> saveUser(AppUser user) async {
    try {
      await _storage.write(key: _keyUser, value: jsonEncode(user.toJson()));
    } catch (e) {
      debugPrint('AuthManager.saveUser hatası: $e');
    }
  }

  Future<String?> getAccessToken() => _storage.read(key: _keyAccessToken);

  Future<String?> getRefreshToken() => _storage.read(key: _keyRefreshToken);

  Future<AppUser?> getCurrentUser() async {
    try {
      final json = await _storage.read(key: _keyUser);
      if (json == null) return null;
      return AppUser.fromJson(jsonDecode(json));
    } catch (e) {
      debugPrint('AuthManager.getCurrentUser hatası: $e');
      return null;
    }
  }

  Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null;
  }

  Future<void> logout() async {
    // Delete only auth-related keys. Using deleteAll() would also wipe
    // any other secure-storage data (e.g. from third-party SDKs or
    // future features that store sensitive user preferences).
    await Future.wait([
      _storage.delete(key: _keyAccessToken),
      _storage.delete(key: _keyRefreshToken),
      _storage.delete(key: _keyUser),
    ]);
  }
}
