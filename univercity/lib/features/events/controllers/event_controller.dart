import 'package:get/get.dart';
import 'package:unipp/features/events/models/event_model.dart';
import 'package:unipp/features/events/services/event_service.dart';
import 'package:unipp/features/gamification/controllers/gamification_controller.dart';

class EventController extends GetxController {
  final EventService _eventService = Get.find<EventService>();

  final events = <Event>[].obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();
  final selectedEvent = Rxn<Event>();

  final offset = 0.obs;
  final hasMore = true.obs;
  final currentScope = 'in_university'.obs;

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
        scope: currentScope.value,
        limit: 20,
        offset: offset.value,
      );
      events.addAll(results);
      offset.value += results.length;
      if (results.length < 20) hasMore.value = false;
    } catch (e) {
      errorMessage.value = 'Etkinlikler yuklenemedi';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadEventDetail(String id) async {
    isLoading.value = true;
    selectedEvent.value = await _eventService.getEvent(id);
    isLoading.value = false;
  }

  Future<void> toggleAttendance(Event event) async {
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
        attendeeCount: event.isAttending
            ? event.attendeeCount - 1
            : event.attendeeCount + 1,
      );
      if (index >= 0) events[index] = updated;
      if (selectedEvent.value?.id == event.id) {
        selectedEvent.value = updated;
      }
      // XP hook: refresh points when user attends an event (+15 XP)
      if (!event.isAttending) {
        Get.find<GamificationController>().refreshPoints().ignore();
      }
    }
  }

  void switchScope(String scope) {
    if (currentScope.value == scope) return;
    currentScope.value = scope;
    fetchEvents(refresh: true);
  }

  Future<void> createEvent({
    required String title,
    required String description,
    String? location,
    required DateTime startDate,
    required DateTime endDate,
    int? maxAttendees,
    required String scope,
  }) async {
    await _eventService.createEvent(
      title: title,
      description: description,
      location: location,
      startDate: startDate,
      endDate: endDate,
      maxAttendees: maxAttendees,
      scope: scope,
    );
    await fetchEvents(refresh: true);
  }
}
