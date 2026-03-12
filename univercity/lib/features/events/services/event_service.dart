import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_client.dart';
import 'package:unipp/features/events/models/event_model.dart';

class EventService {
  final ApiClient _api = Get.find<ApiClient>();

  Future<List<Event>> getEvents({
    String scope = 'in_university',
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final response = await _api.get('/events', params: {
        'scope': scope,
        'limit': limit,
        'offset': offset,
      });
      final data = response.data as Map<String, dynamic>;
      final list = data['events'] as List<dynamic>? ?? [];
      return list
          .map((e) => Event.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (_) {
      return [];
    }
  }

  Future<Event?> getEvent(String id) async {
    try {
      final response = await _api.get('/events/$id');
      return Event.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (_) {
      return null;
    }
  }

  Future<Event?> createEvent({
    required String title,
    required String description,
    required DateTime startDate,
    required DateTime endDate,
    String? location,
    String? imageUrl,
    int? maxAttendees,
    String scope = 'in_university',
  }) async {
    try {
      final response = await _api.post('/events', data: {
        'title': title,
        'description': description,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate.toIso8601String(),
        if (location != null) 'location': location,
        if (imageUrl != null) 'image_url': imageUrl,
        if (maxAttendees != null) 'max_attendees': maxAttendees,
        'scope': scope,
      });
      return Event.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (_) {
      return null;
    }
  }

  Future<bool> attendEvent(String id) async {
    try {
      await _api.post('/events/$id/attend');
      return true;
    } on DioException catch (_) {
      return false;
    }
  }

  Future<bool> cancelAttendance(String id) async {
    try {
      await _api.delete('/events/$id/attend');
      return true;
    } on DioException catch (_) {
      return false;
    }
  }
}
