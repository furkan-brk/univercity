import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:pinput/pinput.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/auth/controllers/auth_controller.dart';
import 'package:unipp/routes/app_routes.dart';

class OtpScreen extends StatefulWidget {
  static const String id = 'otp';

  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _otpController = TextEditingController();
  final _usernameController = TextEditingController();
  final _displayNameController = TextEditingController();
  late final AuthController _authController;
  late final Worker _userWorker;
  late final Worker _errorWorker;

  // Route'dan gelen argümanlar — didChangeDependencies'te set edilir
  String _email = '';
  String _mode = 'register'; // 'register' | 'login'
  String? _detectedUniversity;
  bool _listenersSetUp = false;

  // Geri sayım sayacı
  static const int _resendCooldown = 60;
  int _secondsLeft = _resendCooldown;
  Timer? _timer;

  bool get _isRegister => _mode == 'register';

  @override
  void initState() {
    super.initState();
    _authController = Get.find<AuthController>();
    _startResendTimer();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_listenersSetUp) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      _email = args?['email'] as String? ?? '';
      _mode = args?['mode'] as String? ?? 'register';
      _detectedUniversity = args?['detected_university'] as String?;
      _setupListeners();
      _listenersSetUp = true;
    }
  }

  void _setupListeners() {
    _userWorker = ever(_authController.user, (user) {
      if (user != null) {
        if (_authController.needsUniversityLink.value) {
          Get.offAllNamed(Routes.universityLink);
        } else {
          Get.offAllNamed(Routes.nav);
        }
      }
    });

    _errorWorker = ever(_authController.errorMessage, (error) {
      if (error != null) {
        Get.snackbar(
          'Hata',
          error,
          backgroundColor: AppColors.error,
          colorText: AppColors.white,
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 3),
          margin: const EdgeInsets.all(12),
        );
        _authController.clearError();
      }
    });
  }

  void _startResendTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = _resendCooldown);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _userWorker.dispose();
    _errorWorker.dispose();
    _timer?.cancel();
    _otpController.dispose();
    _usernameController.dispose();
    _displayNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final defaultTheme = PinTheme(
      width: 52,
      height: 56,
      textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.iconLight),
        borderRadius: BorderRadius.circular(10),
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        foregroundColor: AppColors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Text(
              _isRegister ? 'Hesabını oluştur' : 'Kodu gir',
              style: AppTextStyles.h1.copyWith(
                color: AppColors.black,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            RichText(
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              text: TextSpan(
                style: TextStyle(fontSize: 14, color: AppColors.iconDefault),
                children: [
                  const TextSpan(text: '6 haneli kodu '),
                  TextSpan(
                    text: _email,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                    ),
                  ),
                  const TextSpan(text: ' adresine gönderdik.'),
                ],
              ),
            ),
            if (_detectedUniversity != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.school, size: 15, color: AppColors.universityBlue),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      _detectedUniversity!,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.universityBlue,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 32),
            // OTP Input
            Center(
              child: Pinput(
                controller: _otpController,
                length: 6,
                defaultPinTheme: defaultTheme,
                focusedPinTheme: defaultTheme.copyWith(
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.black, width: 1.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onCompleted: (_) {
                  HapticFeedback.lightImpact();
                  // Login modunda profil alanı yok → direkt doğrula
                  if (!_isRegister) _submit();
                },
              ),
            ),
            const SizedBox(height: 28),
            // Profil alanları sadece kayıt modunda gösterilir
            if (_isRegister) ...[
              const Divider(),
              const SizedBox(height: 16),
              Text(
                'Profilini oluştur',
                style: AppTextStyles.h5.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkText,
                ),
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _displayNameController,
                hint: 'Ad Soyad',
                icon: Icons.person_outline,
              ),
              const SizedBox(height: 10),
              _buildTextField(
                controller: _usernameController,
                hint: '@kullaniciadi',
                icon: Icons.alternate_email,
              ),
              const SizedBox(height: 24),
            ] else
              const SizedBox(height: 8),
            Obx(() {
              final isLoading = _authController.isLoading.value;
              return SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.black,
                    foregroundColor: AppColors.white,
                    disabledBackgroundColor: AppColors.disabledBg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.searchBar),
                    ),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.white,
                          ),
                        )
                      : Text(
                          _isRegister ? 'Hesap Oluştur' : 'Doğrula & Giriş Yap',
                          style: AppTextStyles.h5,
                        ),
                ),
              );
            }),
            const SizedBox(height: 16),
            Center(
              child: _secondsLeft > 0
                  ? Text(
                      'Kodu tekrar gönder ($_secondsLeft sn)',
                      style: TextStyle(
                        color: AppColors.hintText,
                        fontSize: 14,
                      ),
                    )
                  : TextButton(
                      onPressed: () {
                        _authController.sendOtp(_email);
                        _startResendTimer();
                      },
                      child: Text(
                        'Kodu tekrar gönder',
                        style: TextStyle(
                          color: AppColors.iconDefault,
                          fontSize: 14,
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  void _submit() {
    final otp = _otpController.text.trim();
    if (otp.length < 6) {
      Get.snackbar(
        'Eksik Kod',
        '6 haneli kodu giriniz',
        backgroundColor: AppColors.warningBorder,
        colorText: AppColors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
      );
      return;
    }

    if (_isRegister) {
      final username = _usernameController.text.trim();
      final displayName = _displayNameController.text.trim();
      if (username.isEmpty || displayName.isEmpty) {
        Get.snackbar(
          'Eksik Bilgi',
          'Ad Soyad ve kullanıcı adı zorunludur',
          backgroundColor: AppColors.warningBorder,
          colorText: AppColors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(12),
        );
        return;
      }
      _authController.verifyOtp(
        email: _email,
        otp: otp,
        username: username.startsWith('@') ? username.substring(1) : username,
        displayName: displayName,
      );
    } else {
      // Login: profil bilgisi gönderme, backend mevcut kullanıcıyı döner
      _authController.verifyOtp(
        email: _email,
        otp: otp,
        username: '',
        displayName: '',
      );
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: AppColors.hintText),
        prefixIcon: Icon(icon, size: 20, color: AppColors.subtitleText),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: BorderSide(color: AppColors.iconLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: BorderSide(color: AppColors.iconLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: const BorderSide(color: AppColors.black, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}
