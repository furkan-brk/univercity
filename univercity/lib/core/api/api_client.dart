import 'dart:async';
import 'dart:io' show Platform;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart' show Get, Inst;
import 'package:hive/hive.dart';
import 'package:unipp/core/utils/app_logger.dart';
import 'package:unipp/features/auth/controllers/auth_controller.dart';

class ApiClient {
  // API Base URL Configuration:
  // Cloudflare Tunnel: flutter run --dart-define=API_BASE_URL=https://xxx.trycloudflare.com/api/v1
  // Local network:     flutter run --dart-define=API_BASE_URL=http://192.168.x.x:8000/api/v1
  // Android emulator:  Uses 10.0.2.2 automatically
  // iOS simulator:     Uses localhost automatically
  // Desktop/Web:       Uses localhost automatically
  //
  // OR set at runtime via: ApiClient.setBaseUrl("https://xxx.trycloudflare.com/api/v1")
  static const String _envUrl = String.fromEnvironment('API_BASE_URL');

  /// Runtime-overridable base URL (set via dev settings or persisted in Hive)
  static String? _runtimeUrl;

  static String get baseUrl {
    // 1. Runtime override (from dev settings / Hive)
    if (_runtimeUrl != null && _runtimeUrl!.isNotEmpty) return _runtimeUrl!;
    // 2. Compile-time override (--dart-define)
    if (_envUrl.isNotEmpty) return _ensureApiV1(_envUrl);
    // 3. Auto-detect platform
    if (!kIsWeb && Platform.isAndroid) {
      return 'http://10.0.2.2:8000/api/v1';
    }
    return 'http://localhost:8000/api/v1';
  }

  /// Change the API base URL at runtime. Persists to Hive for next app launch.
  /// Automatically appends /api/v1 if missing.
  static void setBaseUrl(String url) {
    _runtimeUrl = _ensureApiV1(url);
    try {
      final box = Hive.box('settings');
      box.put('api_base_url', _runtimeUrl);
    } catch (_) {
      // Hive not initialized yet, runtime-only
    }
  }

  /// Ensures the URL ends with /api/v1
  static String _ensureApiV1(String rawUrl) {
    final url = rawUrl.trimRight().replaceAll(RegExp(r'/+$'), '');
    if (!url.endsWith('/api/v1')) {
      return '$url/api/v1';
    }
    return url;
  }

  /// Load persisted base URL from Hive (call once at app startup)
  static void loadPersistedUrl() {
    try {
      final box = Hive.box('settings');
      final saved = box.get('api_base_url') as String?;
      if (saved != null && saved.isNotEmpty) {
        _runtimeUrl = _ensureApiV1(saved);
      }
    } catch (_) {
      // Box not open yet
    }
  }

  /// Clear the runtime override (revert to auto-detect)
  static void clearBaseUrl() {
    _runtimeUrl = null;
    try {
      final box = Hive.box('settings');
      box.delete('api_base_url');
    } catch (_) {}
  }

  late final Dio _dio;
  late final Dio _refreshDio; // Separate Dio for token refresh (no interceptors)
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  Completer<bool>? _refreshCompleter;

  ApiClient() {
    AppLogger.api('Base URL: $baseUrl');

    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Separate Dio instance for refresh — avoids infinite loop
    _refreshDio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: 'access_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        AppLogger.api('${options.method} ${options.uri}');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        AppLogger.api('${response.statusCode} ${response.requestOptions.method} ${response.requestOptions.uri}');
        return handler.next(response);
      },
      onError: (error, handler) async {
        AppLogger.error('${error.type.name}: ${error.message} → ${error.requestOptions.uri}');
        if (error.response?.statusCode == 401) {
          final refreshed = await _refreshToken();
          if (refreshed) {
            final token = await _storage.read(key: 'access_token');
            error.requestOptions.headers['Authorization'] = 'Bearer $token';
            final response = await _dio.fetch(error.requestOptions);
            return handler.resolve(response);
          } else {
            // Refresh failed — clear auth tokens and redirect to login.
            // Use AuthController.logout() so all state is cleared consistently
            // and navigation happens via the centralized authState listener.
            try {
              final authController = Get.find<AuthController>();
              await authController.logout();
            } catch (_) {
              // AuthController not yet registered (e.g. early startup) — manual fallback
              await Future.wait([
                _storage.delete(key: 'access_token'),
                _storage.delete(key: 'refresh_token'),
                _storage.delete(key: 'current_user'),
              ]);
            }
            return handler.reject(error);
          }
        }
        return handler.next(error);
      },
    ));
  }

  Future<bool> _refreshToken() async {
    // If already refreshing, wait for the same result (dedup concurrent 401s)
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }
    _refreshCompleter = Completer<bool>();
    try {
      final refreshToken = await _storage.read(key: 'refresh_token');
      if (refreshToken == null) {
        _refreshCompleter!.complete(false);
        return false;
      }
      // Use _refreshDio (no interceptors) to avoid infinite 401 loop
      final response = await _refreshDio.post(
        '/auth/refresh',
        data: {'refresh_token': refreshToken},
      );
      await _storage.write(key: 'access_token', value: response.data['access_token']);
      final newRefresh = response.data['refresh_token'] as String?;
      if (newRefresh != null) {
        await _storage.write(key: 'refresh_token', value: newRefresh);
      }
      _refreshCompleter!.complete(true);
      return true;
    } catch (_) {
      _refreshCompleter!.complete(false);
      return false;
    } finally {
      _refreshCompleter = null;
    }
  }

  Future<Response> get(String path, {Map<String, dynamic>? params}) =>
      _dio.get(path, queryParameters: params);

  Future<Response> post(String path, {dynamic data}) =>
      _dio.post(path, data: data);

  Future<Response> put(String path, {dynamic data}) =>
      _dio.put(path, data: data);

  Future<Response> delete(String path) => _dio.delete(path);

  /// Upload a file using multipart/form-data.
  /// [filePath] is the absolute path to the file on disk.
  /// [fieldName] is the form field name (defaults to 'file').
  /// [extraFields] are additional form fields to include.
  /// [onSendProgress] is called with (sent, total) bytes for upload progress.
  Future<Response> uploadFile(
    String path, {
    required String filePath,
    String fieldName = 'file',
    String? fileName,
    Map<String, dynamic>? extraFields,
    void Function(int sent, int total)? onSendProgress,
  }) async {
    final formData = FormData.fromMap({
      if (extraFields != null) ...extraFields,
      fieldName: await MultipartFile.fromFile(
        filePath,
        filename: fileName,
      ),
    });
    return _dio.post(
      path,
      data: formData,
      onSendProgress: onSendProgress,
      options: Options(
        contentType: 'multipart/form-data',
        sendTimeout: const Duration(seconds: 120),
        receiveTimeout: const Duration(seconds: 120),
      ),
    );
  }
}
