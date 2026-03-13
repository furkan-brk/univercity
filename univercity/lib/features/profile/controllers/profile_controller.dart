import 'package:get/get.dart';
import 'package:unipp/core/api/api_exception.dart';
import 'package:unipp/features/auth/controllers/auth_controller.dart';
import 'package:unipp/features/feed/models/post_model.dart';
import 'package:unipp/features/feed/services/post_service.dart';
import 'package:unipp/features/profile/services/user_service.dart';
import 'package:unipp/shared/models/user_model.dart';

class ProfileController extends GetxController {
  final UserService _userService = Get.find<UserService>();
  final PostService _postService = Get.find<PostService>();
  final AuthController _authController = Get.find<AuthController>();

  // Own profile state (synced from AuthController + backend)
  final myPosts = <Post>[].obs;
  final myPostsLoading = false.obs;

  // Viewed user profile state
  final viewedUser = Rxn<AppUser>();
  final viewedUserPosts = <Post>[].obs;
  final viewedUserLoading = false.obs;
  final isFollowing = false.obs;

  final isUpdating = false.obs;
  final errorMessage = RxnString();

  AppUser? get currentUser => _authController.user.value;

  @override
  void onInit() {
    super.onInit();
    loadMyPosts();
  }

  Future<void> loadMyPosts({bool refresh = false}) async {
    final user = currentUser;
    if (user == null) return;

    myPostsLoading.value = true;
    errorMessage.value = null;
    try {
      final posts = await _postService.getUserPosts(user.id);
      myPosts.assignAll(posts);
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Beklenmeyen bir hata olustu';
    } finally {
      myPostsLoading.value = false;
    }
  }

  /// Refresh own profile data from backend
  Future<void> refreshMyProfile() async {
    try {
      final updated = await _userService.getMe();
      if (updated != null) {
        _authController.user.value = updated;
        await _authController.checkSession();
      }
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Profil yenilenemedi';
    }
  }

  Future<bool> updateProfile({
    required String displayName,
    required String bio,
  }) async {
    isUpdating.value = true;
    errorMessage.value = null;

    try {
      final updated = await _userService.updateProfile(
        displayName: displayName,
        bio: bio,
      );
      if (updated != null) {
        _authController.user.value = updated;
        return true;
      }
      errorMessage.value = 'Güncelleme başarısız';
      return false;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      return false;
    } catch (_) {
      errorMessage.value = 'Beklenmeyen bir hata olustu';
      return false;
    } finally {
      isUpdating.value = false;
    }
  }

  Future<void> loadUserProfile(String username) async {
    viewedUserLoading.value = true;
    errorMessage.value = null;
    viewedUser.value = null;
    viewedUserPosts.clear();

    try {
      final user = await _userService.getByUsername(username);
      viewedUser.value = user;

      if (user != null) {
        // Check follow status
        isFollowing.value = await _userService.isFollowing(user.id);
        // Load user posts
        final posts = await _postService.getUserPosts(user.id);
        viewedUserPosts.assignAll(posts);
      }
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Beklenmeyen bir hata olustu';
    } finally {
      viewedUserLoading.value = false;
    }
  }

  Future<void> toggleFollow(String userID) async {
    try {
      if (isFollowing.value) {
        await _userService.unfollow(userID);
        isFollowing.value = false;
      } else {
        await _userService.follow(userID);
        isFollowing.value = true;
      }
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Beklenmeyen bir hata olustu';
    }
  }
}
