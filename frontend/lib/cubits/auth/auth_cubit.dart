import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_state.dart';
import '../../services/auth_service.dart';
import '../../core/di/service_locator.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthService _authService;

  AuthCubit() : _authService = sl<AuthService>(), super(AuthInitial());

  /// Check if user is already logged in (called at app start)
  Future<void> checkSession() async {
    final user = await _authService.getCurrentUser();
    if (user != null) {
      emit(AuthAuthenticated(user: user));
    } else {
      emit(AuthUnauthenticated());
    }
  }

  /// Step 1: Send OTP to email
  Future<void> sendOtp(String email) async {
    emit(AuthLoading());
    final result = await _authService.sendOtp(email.trim());
    if (result.success) {
      emit(AuthOtpSent(
        email: email.trim(),
        detectedUniversity: _authService.detectUniversity(email.trim()),
        isEduEmail: _authService.isEduEmail(email.trim()),
      ));
    } else {
      emit(AuthError(message: result.error ?? 'OTP gönderilemedi'));
    }
  }

  /// Step 2: Verify OTP + set profile (username + display name)
  Future<void> verifyOtp({
    required String email,
    required String otp,
    required String username,
    required String displayName,
  }) async {
    emit(AuthLoading());
    final result = await _authService.verifyOtp(
      email: email,
      otp: otp,
      username: username,
      displayName: displayName,
    );
    if (result.success && result.user != null) {
      final user = result.user!;
      // Gmail user → needs to link university email
      if (!user.isEduUser && !_authService.isEduEmail(email)) {
        emit(AuthNeedsUniversityLink(user: user));
      } else {
        emit(AuthAuthenticated(user: user));
      }
    } else {
      emit(AuthError(message: result.error ?? 'Doğrulama başarısız'));
    }
  }

  /// Step for Gmail users: link university email → send OTP
  Future<void> linkUniversityEmail(String uniEmail) async {
    emit(AuthLoading());
    final result = await _authService.linkUniversityEmail(uniEmail.trim());
    if (result.success) {
      emit(AuthOtpSent(
        email: uniEmail.trim(),
        detectedUniversity: _authService.detectUniversity(uniEmail.trim()),
        isEduEmail: true,
      ));
    } else {
      emit(AuthError(message: result.error ?? 'Hata oluştu'));
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    emit(AuthUnauthenticated());
  }

  void resetError() {
    if (state is AuthError) emit(AuthUnauthenticated());
  }
}
