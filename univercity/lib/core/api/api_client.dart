import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:unipp/core/utils/app_logger.dart';

class ApiClient {
  // API Base URL Configuration:
  // Cloudflare Tunnel: flutter run --dart-define=API_BASE_URL=https://your-tunnel.trycloudflare.com/api/v1
  // Local network:     flutter run --dart-define=API_BASE_URL=http://192.168.x.x:8000/api/v1
  // Android emulator:  flutter run (uses default below)
  // iOS simulator:     flutter run --dart-define=API_BASE_URL=http://localhost:8000/api/v1
  static const String _baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1',
  );

  late final Dio _dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  ApiClient() {
    AppLogger.api('Base URL: $_baseUrl');

    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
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
          }
        }
        return handler.next(error);
      },
    ));
  }

  Future<bool> _refreshToken() async {
    try {
      final refreshToken = await _storage.read(key: 'refresh_token');
      if (refreshToken == null) return false;
      final response = await _dio.post(
        '/auth/refresh',
        data: {'refresh_token': refreshToken},
      );
      await _storage.write(key: 'access_token', value: response.data['access_token']);
      return true;
    } catch (_) {
      return false;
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
  Future<Response> uploadFile(
    String path, {
    required String filePath,
    String fieldName = 'file',
    String? fileName,
    Map<String, dynamic>? extraFields,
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
      options: Options(
        contentType: 'multipart/form-data',
        sendTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
      ),
    );
  }
}
