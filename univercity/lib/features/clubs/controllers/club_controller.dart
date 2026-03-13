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
      errorMessage.value = 'Beklenmeyen bir hata olustu';
      AppSnackbar.error('Beklenmeyen bir hata olustu');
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
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      AppSnackbar.error(msg);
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
    } catch (_) {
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
    } catch (_) {
      AppSnackbar.error('Kulüpten ayrılırken hata oluştu');
    }
  }
}
