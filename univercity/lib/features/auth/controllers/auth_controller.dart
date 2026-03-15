import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:unipp/routes/app_routes.dart';
import 'package:unipp/shared/models/user_model.dart';
import 'package:unipp/features/auth/services/auth_service.dart';
import 'package:unipp/core/notifications/notification_service.dart';

enum AuthState { initial, checking, unauthenticated, authenticated, needsUniversityLink }

class AuthController extends GetxController {
  final _authService = Get.find<AuthService>();

  // Reactive state variables
  final user = Rxn<AppUser>();
  final authState = AuthState.initial.obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();
  final otpSentEmail = RxnString();
  final detectedUniversity = RxnString();
  final isEduEmail = false.obs;
  final needsUniversityLink = false.obs;

  // Computed getters
  bool get isAuthenticated => user.value != null;
  bool get isOtpSent => otpSentEmail.value != null;

  late final Worker _authStateWorker;

  @override
  void onInit() {
    super.onInit();
    _authStateWorker = ever(authState, _onAuthStateChanged);
    checkSession();
  }

  @override
  void onClose() {
    _authStateWorker.dispose();
    super.onClose();
  }

  void _onAuthStateChanged(AuthState state) {
    final currentRoute = Get.currentRoute;
    switch (state) {
      case AuthState.authenticated:
        if (currentRoute != Routes.nav) {
          Get.offAllNamed(Routes.nav);
        }
        break;
      case AuthState.unauthenticated:
        // Don't navigate to welcome if already there — prevents infinite rebuild loop
        if (currentRoute != Routes.welcome) {
          Get.offAllNamed(Routes.welcome);
        }
        break;
      case AuthState.needsUniversityLink:
        if (currentRoute != Routes.universityLink) {
          Get.offAllNamed(Routes.universityLink);
        }
        break;
      default:
        break;
    }
  }

  /// Check if user is already logged in (called at app start)
  Future<void> checkSession() async {
    authState.value = AuthState.checking;
    try {
      final currentUser = await _authService.getCurrentUser();
      if (currentUser != null) {
        user.value = currentUser;
        authState.value = AuthState.authenticated;
      } else {
        authState.value = AuthState.unauthenticated;
      }
    } catch (e) {
      errorMessage.value = 'Oturum kontrol hatası: $e';
      authState.value = AuthState.unauthenticated;
    }
  }

  /// Step 1: Send OTP to email
  Future<void> sendOtp(String email) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final result = await _authService.sendOtp(email.trim());
      if (result.success) {
        otpSentEmail.value = email.trim();
        detectedUniversity.value =
            _authService.detectUniversity(email.trim());
        isEduEmail.value = _authService.isEduEmail(email.trim());
      } else {
        errorMessage.value = result.error ?? 'OTP gönderilemedi';
      }
    } catch (e) {
      errorMessage.value = 'OTP gönderme hatası: $e';
    } finally {
      isLoading.value = false;
    }
  }

  /// Step 2: Verify OTP + set profile (username + display name)
  Future<void> verifyOtp({
    required String email,
    required String otp,
    required String username,
    required String displayName,
  }) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final result = await _authService.verifyOtp(
        email: email,
        otp: otp,
        username: username,
        displayName: displayName,
      );

      if (result.success && result.user != null) {
        final verifiedUser = result.user!;
        user.value = verifiedUser;
        // Gmail user → needs to link university email
        if (!verifiedUser.isEduUser && !_authService.isEduEmail(email)) {
          needsUniversityLink.value = true;
          authState.value = AuthState.needsUniversityLink;
        } else {
          needsUniversityLink.value = false;
          authState.value = AuthState.authenticated;
        }
      } else {
        errorMessage.value = result.error ?? 'Doğrulama başarısız';
      }
    } catch (e) {
      errorMessage.value = 'Doğrulama hatası: $e';
    } finally {
      isLoading.value = false;
    }
  }

  /// Step for Gmail users: link university email → send OTP
  Future<void> linkUniversityEmail(String uniEmail) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final result = await _authService.linkUniversityEmail(uniEmail.trim());
      if (result.success) {
        otpSentEmail.value = uniEmail.trim();
        detectedUniversity.value =
            _authService.detectUniversity(uniEmail.trim());
        isEduEmail.value = true;
        // Do NOT set needsUniversityLink = false here;
        // only set it after successful OTP verification
      } else {
        errorMessage.value = result.error ?? 'Hata oluştu';
      }
    } catch (e) {
      errorMessage.value = 'Bağlantı hatası: $e';
    } finally {
      isLoading.value = false;
    }
  }

  /// Verify university OTP (user already logged in)
  Future<void> verifyUniversityOtp({
    required String uniEmail,
    required String otp,
  }) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final result = await _authService.verifyUniversityOtp(
        uniEmail: uniEmail,
        otp: otp,
      );

      if (result.success) {
        if (result.user != null) {
          user.value = result.user;
        }
        needsUniversityLink.value = false;
        authState.value = AuthState.authenticated;
      } else {
        errorMessage.value = result.error ?? 'Doğrulama başarısız';
      }
    } catch (e) {
      errorMessage.value = 'Doğrulama hatası: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    // Delete FCM token from backend before clearing auth state
    try {
      final notificationService = Get.find<NotificationService>();
      await notificationService.deleteTokenFromBackend();
    } catch (e) {
      debugPrint('FCM token silme hatası: $e');
    }

    try {
      await _authService.logout();
    } catch (e) {
      debugPrint('Logout storage hatası: $e');
    }
    // Clear all state
    user.value = null;
    otpSentEmail.value = null;
    detectedUniversity.value = null;
    needsUniversityLink.value = false;
    errorMessage.value = null;
    // Navigation will happen via authState listener
    authState.value = AuthState.unauthenticated;
  }

  void clearError() {
    errorMessage.value = null;
  }

  void resetOtpState() {
    otpSentEmail.value = null;
    detectedUniversity.value = null;
    isEduEmail.value = false;
  }
}
