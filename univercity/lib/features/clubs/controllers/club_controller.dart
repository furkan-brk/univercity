import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_exception.dart';
import 'package:unipp/features/clubs/models/club_model.dart';
import 'package:unipp/features/clubs/services/club_service.dart';
import 'package:unipp/shared/widgets/app_snackbar.dart';

class ClubController extends GetxController {
  final ClubService _clubService = Get.find<ClubService>();

  final clubs = <Club>[].obs;
  final selectedClub = Rxn<Club>();
  final members = <ClubMember>[].obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    fetchClubs();
  }

  Future<void> fetchClubs({String? universityId}) async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final result = await _clubService.getClubs(universityId: universityId);
      clubs.assignAll(result);
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      AppSnackbar.error(e.message);
    } catch (_) {
      errorMessage.value = 'Beklenmeyen bir hata oluştu';
      AppSnackbar.error('Beklenmeyen bir hata oluştu');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchClub(String id) async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final club = await _clubService.getClub(id);
      selectedClub.value = club;
      if (club != null) {
        final memberList = await _clubService.getMembers(id);
        members.assignAll(memberList);
      }
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      AppSnackbar.error(e.message);
    } catch (e) {
      debugPrint('ClubController.fetchClub unexpected error: $e');
      errorMessage.value = 'Kulüp detayı yüklenemedi';
      AppSnackbar.error('Kulüp detayı yüklenemedi');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createClub({
    required String name,
    required String description,
  }) async {
    try {
      final club = await _clubService.createClub(
        name: name,
        description: description,
      );
      clubs.insert(0, club);
      Get.back();
      AppSnackbar.success('Kulüp oluşturuldu');
    } on ApiException catch (e) {
      AppSnackbar.error(e.message);
      rethrow;
    } catch (e) {
      debugPrint('ClubController.createClub unexpected error: $e');
      AppSnackbar.error('Kulüp oluşturulamadı');
      rethrow;
    }
  }

  Future<void> joinClub(String id) async {
    try {
      final success = await _clubService.joinClub(id);
      if (success) {
        await fetchClub(id);
        await fetchClubs();
        AppSnackbar.success('Kulübe katıldınız');
      } else {
        AppSnackbar.error('Kulübe katılamadı');
      }
    } on ApiException catch (e) {
      AppSnackbar.error(e.message);
    } catch (e) {
      debugPrint('ClubController.joinClub unexpected error: $e');
      AppSnackbar.error('Kulübe katılırken hata oluştu');
    }
  }

  Future<void> leaveClub(String id) async {
    try {
      final success = await _clubService.leaveClub(id);
      if (success) {
        await fetchClub(id);
        await fetchClubs();
        AppSnackbar.success('Kulüpten ayrıldınız');
      } else {
        AppSnackbar.error('Kulüpten ayrılamadı');
      }
    } on ApiException catch (e) {
      AppSnackbar.error(e.message);
    } catch (e) {
      debugPrint('ClubController.leaveClub unexpected error: $e');
      AppSnackbar.error('Kulüpten ayrılırken hata oluştu');
    }
  }
}
