import 'package:get/get.dart';
import 'package:unipp/features/clubs/models/club_model.dart';
import 'package:unipp/features/clubs/services/club_service.dart';

class ClubController extends GetxController {
  final ClubService _clubService = Get.find<ClubService>();

  final clubs = <Club>[].obs;
  final selectedClub = Rxn<Club>();
  final members = <ClubMember>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchClubs();
  }

  Future<void> fetchClubs({String? universityId}) async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      final result = await _clubService.getClubs(universityId: universityId);
      clubs.assignAll(result);
    } catch (e) {
      Get.snackbar('Hata', 'Kulupler yuklenemedi');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchClub(String id) async {
    isLoading.value = true;
    try {
      final club = await _clubService.getClub(id);
      selectedClub.value = club;
      if (club != null) {
        final memberList = await _clubService.getMembers(id);
        members.assignAll(memberList);
      }
    } catch (e) {
      Get.snackbar('Hata', 'Kulup detayi yuklenemedi');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createClub({
    required String name,
    required String description,
  }) async {
    final club = await _clubService.createClub(
      name: name,
      description: description,
    );
    if (club != null) {
      clubs.insert(0, club);
      Get.back();
      Get.snackbar('Basarili', 'Kulup olusturuldu');
    } else {
      Get.snackbar('Hata', 'Kulup olusturulamadi');
    }
  }

  Future<void> joinClub(String id) async {
    final success = await _clubService.joinClub(id);
    if (success) {
      await fetchClub(id);
      await fetchClubs();
      Get.snackbar('Basarili', 'Kulube katildiniz');
    } else {
      Get.snackbar('Hata', 'Kulube katilamadi');
    }
  }

  Future<void> leaveClub(String id) async {
    final success = await _clubService.leaveClub(id);
    if (success) {
      await fetchClub(id);
      await fetchClubs();
      Get.snackbar('Basarili', 'Kulupten ayrildiniz');
    } else {
      Get.snackbar('Hata', 'Kulupten ayrilamadi');
    }
  }
}
