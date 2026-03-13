import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_client.dart';
import 'package:unipp/core/auth/auth_manager.dart';
import 'package:unipp/shared/models/user_model.dart';

class AuthResult {
  final bool success;
  final String? error;
  final AppUser? user;

  const AuthResult({required this.success, this.error, this.user});
}

class AuthService {
  final ApiClient _api;
  final AuthManager _authManager = Get.find<AuthManager>();

  AuthService(this._api);

  /// Safely extract error message from DioException response
  String? _extractError(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      return data['error'] as String?;
    }
    if (data is String && data.isNotEmpty) {
      return data;
    }
    return null;
  }

  /// Returns university name if email is edu.tr, null otherwise
  String? detectUniversity(String email) => University.nameFromEmail(email);

  String? extractUniversityDomain(String email) =>
      University.domainFromEmail(email);

  bool isEduEmail(String email) =>
      email.toLowerCase().contains('@') &&
      email.split('@').last.toLowerCase().endsWith('.edu.tr');

  bool isGmailEmail(String email) =>
      email.toLowerCase().endsWith('@gmail.com');

  /// Send OTP to given email (edu.tr or gmail)
  Future<AuthResult> sendOtp(String email) async {
    try {
      await _api.post('/auth/send-otp', data: {'email': email});
      return const AuthResult(success: true);
    } on DioException catch (e) {
      return AuthResult(
        success: false,
        error: _extractError(e) ?? 'Bağlantı hatası',
      );
    }
  }

  /// Verify OTP and complete registration/login
  Future<AuthResult> verifyOtp({
    required String email,
    required String otp,
    required String username,
    required String displayName,
  }) async {
    try {
      final response = await _api.post('/auth/verify-otp', data: {
        'email': email,
        'otp': otp,
        'username': username,
        'display_name': displayName,
      });

      final data = response.data as Map<String, dynamic>;

      if (data['user'] == null || data['access_token'] == null || data['refresh_token'] == null) {
        return const AuthResult(
          success: false,
          error: 'Sunucudan eksik veri geldi',
        );
      }

      // Enrich user data with university info
      final userJson = Map<String, dynamic>.from(data['user'] as Map);
      final domain = extractUniversityDomain(email);
      if (domain != null) {
        userJson['university_domain'] = domain;
        userJson['university_name'] = detectUniversity(email);
        userJson['uni_email'] = email;
        userJson['uni_email_verified'] = true;
      }

      final user = AppUser.fromJson(userJson);

      await _authManager.saveTokens(
        accessToken: data['access_token'] as String,
        refreshToken: data['refresh_token'] as String,
      );
      await _authManager.saveUser(user);

      return AuthResult(success: true, user: user);
    } on DioException catch (e) {
      return AuthResult(
        success: false,
        error: _extractError(e) ?? 'OTP doğrulama hatası',
      );
    }
  }

  /// Link university email for Gmail users — sends OTP to uni email
  Future<AuthResult> linkUniversityEmail(String uniEmail) async {
    try {
      await _api.post('/auth/link-university', data: {'uni_email': uniEmail});
      return const AuthResult(success: true);
    } on DioException catch (e) {
      return AuthResult(
        success: false,
        error: _extractError(e) ?? 'Hata oluştu',
      );
    }
  }

  /// Verify university OTP (user is already logged in, uses Bearer token)
  Future<AuthResult> verifyUniversityOtp({
    required String uniEmail,
    required String otp,
  }) async {
    try {
      final response = await _api.post('/auth/verify-university-otp', data: {
        'uni_email': uniEmail,
        'otp': otp,
      });

      final data = response.data as Map<String, dynamic>;

      // Save new tokens if returned
      final accessToken = data['access_token'] as String?;
      final refreshToken = data['refresh_token'] as String?;
      if (accessToken != null && refreshToken != null) {
        await _authManager.saveTokens(
          accessToken: accessToken,
          refreshToken: refreshToken,
        );
      }

      // Update current user with university info
      final currentUser = await _authManager.getCurrentUser();
      if (currentUser != null) {
        final domain = extractUniversityDomain(uniEmail);
        final universityName = detectUniversity(uniEmail);
        final userJson = currentUser.toJson();
        userJson['uni_email'] = uniEmail;
        userJson['uni_email_verified'] = true;
        if (domain != null) userJson['university_domain'] = domain;
        if (universityName != null) userJson['university_name'] = universityName;

        // Merge server user data if available (preserve local enrichment)
        if (data['user'] != null) {
          final serverUser = Map<String, dynamic>.from(data['user'] as Map);
          // Remove null values from server response so they don't overwrite local enrichment
          serverUser.removeWhere((key, value) => value == null);
          userJson.addAll(serverUser);
        }

        final updatedUser = AppUser.fromJson(userJson);
        await _authManager.saveUser(updatedUser);
        return AuthResult(success: true, user: updatedUser);
      }

      return const AuthResult(success: true);
    } on DioException catch (e) {
      return AuthResult(
        success: false,
        error: _extractError(e) ?? 'Üniversite OTP doğrulama hatası',
      );
    }
  }

  Future<void> logout() => _authManager.logout();

  Future<AppUser?> getCurrentUser() => _authManager.getCurrentUser();

  Future<bool> isLoggedIn() => _authManager.isLoggedIn();
}
