import 'package:dio/dio.dart';

/// Custom exception for API errors. Thrown by service classes instead of
/// silently swallowing DioExceptions and returning empty/null.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  /// Factory to create from a DioException.
  factory ApiException.fromDio(DioException e) {
    final data = e.response?.data;
    String message = 'Baglanti hatasi';
    if (data is Map<String, dynamic> && data['error'] != null) {
      message = data['error'].toString();
    } else if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      message = 'Sunucu yanitlamiyor';
    } else if (e.type == DioExceptionType.connectionError) {
      message = 'Internet baglantisi yok';
    }
    return ApiException(message, statusCode: e.response?.statusCode);
  }

  @override
  String toString() => 'ApiException: $message (status: $statusCode)';
}
