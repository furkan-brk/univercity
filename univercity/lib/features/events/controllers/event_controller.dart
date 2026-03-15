import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_exception.dart';
import 'package:unipp/features/events/models/event_model.dart';
import 'package:unipp/features/events/services/event_service.dart';
import 'package:unipp/features/gamification/controllers/gamification_controller.dart';
import 'package:unipp/shared/widgets/app_snackbar.dart';

class EventController extends GetxController {
  final EventService _eventService = Get.find<EventService>();

  final events = <Event>[].obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();
  final selectedEvent = Rxn<Event>();

  final offset = 0.obs;
  final hasMore = true.obs;
  final currentUniversityId = RxnString();

  @override
  void onInit() {
    super.onInit();
    fetchEvents(refresh: true);
  }

  Future<void> fetchEvents({bool refresh = false}) async {
    if (isLoading.value) return;
    if (refresh) {
      offset.value = 0;
      hasMore.value = true;
      events.clear();
    }
    if (!hasMore.value) return;

    isLoading.value = true;
    errorMessage.value = null;
    try {
      final results = await _eventService.getEvents(
        universityId: currentUniversityId.value,
        limit: 20,
        offset: offset.value,
      );
      events.addAll(results);
      offset.value += results.length;
      if (results.length < 20) hasMore.value = false;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Beklenmeyen bir hata oluştu';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadEventDetail(String id) async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      selectedEvent.value = await _eventService.getEvent(id);
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      AppSnackbar.error(e.message);
    } catch (e) {
      debugPrint('EventController.loadEventDetail unexpected error: $e');
      errorMessage.value = 'Etkinlik detayı yüklenemedi';
      AppSnackbar.error('Etkinlik detayı yüklenemedi');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleAttendance(Event event) async {
    try {
      final index = events.indexWhere((e) => e.id == event.id);
      bool success;
      if (event.isAttending) {
        success = await _eventService.cancelAttendance(event.id);
      } else {
        success = await _eventService.attendEvent(event.id);
      }
      if (success) {
        final updated = event.copyWith(
          isAttending: !event.isAttending,
        );
        if (index >= 0) events[index] = updated;
        if (selectedEvent.value?.id == event.id) {
          selectedEvent.value = updated;
        }
        // XP hook: refresh points when user attends an event (+15 XP)
        if (!event.isAttending &&
            Get.isRegistered<GamificationController>()) {
          Get.find<GamificationController>().refreshPoints().ignore();
        }
      }
    } on ApiException catch (e) {
      AppSnackbar.error(e.message);
    } catch (e) {
      debugPrint('EventController.toggleAttendance unexpected error: $e');
      AppSnackbar.error('Katılım durumu güncellenemedi');
    }
  }

  void filterByUniversity(String? universityId) {
    currentUniversityId.value = universityId;
    fetchEvents(refresh: true);
  }

  Future<void> createEvent({
    required String title,
    required DateTime eventDate,
    String? description,
    String? location,
    String? clubId,
    int? maxAttendees,
  }) async {
    try {
      await _eventService.createEvent(
        title: title,
        eventDate: eventDate,
        description: description,
        location: location,
        clubId: clubId,
        maxAttendees: maxAttendees,
      );
      await fetchEvents(refresh: true);
    } on ApiException catch (e) {
      AppSnackbar.error(e.message);
    } catch (e) {
      debugPrint('EventController.createEvent unexpected error: $e');
      AppSnackbar.error('Etkinlik oluşturulamadı');
    }
  }
}
