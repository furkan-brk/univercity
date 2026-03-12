import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_client.dart';
import 'package:unipp/core/api/api_exception.dart';
import 'package:unipp/features/events/models/event_model.dart';

class EventService {
  final ApiClient _api = Get.find<ApiClient>();

  Future<List<Event>> getEvents({
    String? universityId,
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final params = <String, dynamic>{
        'limit': limit,
        'offset': offset,
      };
      if (universityId != null) params['university_id'] = universityId;
      final response = await _api.get('/event/events', params: params);
      final data = response.data as Map<String, dynamic>;
      final list = data['events'] as List<dynamic>? ?? [];
      return list
          .map((e) => Event.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Event?> getEvent(String id) async {
    try {
      final response = await _api.get('/event/events/$id');
      return Event.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Event?> createEvent({
    required String title,
    required DateTime eventDate,
    String? description,
    String? location,
    String? clubId,
    int? maxAttendees,
  }) async {
    try {
      final response = await _api.post('/event/events', data: {
        'title': title,
        'event_date': eventDate.toIso8601String(),
        if (description != null) 'description': description,
        if (location != null) 'location': location,
        if (clubId != null) 'club_id': clubId,
        if (maxAttendees != null) 'max_attendees': maxAttendees,
      });
      return Event.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<bool> attendEvent(String id) async {
    try {
      await _api.post('/event/events/$id/attend');
      return true;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<bool> cancelAttendance(String id) async {
    try {
      await _api.delete('/event/events/$id/attend');
      return true;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
