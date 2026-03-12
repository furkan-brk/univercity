import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/auth/controllers/auth_controller.dart';
import 'package:unipp/routes/app_routes.dart';
import 'package:unipp/shared/models/user_model.dart';

class EmailAuthScreen extends StatefulWidget {
  static const String id = 'email_auth';

  const EmailAuthScreen({super.key});

  @override
  State<EmailAuthScreen> createState() => _EmailAuthScreenState();
}

class _EmailAuthScreenState extends State<EmailAuthScreen> {
  final _emailController = TextEditingController();
  late final AuthController _authController;
  late final Worker _otpWorker;
  late final Worker _errorWorker;
  String? _detectedUniversity;
  bool _isEduEmail = false;
  // Route'dan gelen mode ('register' | 'login') — didChangeDependencies'te set edilir
  String _mode = 'register';
  bool _listenersSetUp = false;

  @override
  void initState() {
    super.initState();
    _authController = Get.find<AuthController>();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_listenersSetUp) {
      _mode = (ModalRoute.of(context)?.settings.arguments
          as Map<String, dynamic>?)?['mode'] as String? ?? 'register';
      _setupListeners();
      _listenersSetUp = true;
    }
  }

  void _setupListeners() {
    _otpWorker = ever(_authController.otpSentEmail, (email) {
      if (email != null && email == _emailController.text.trim()) {
        Get.toNamed(
          Routes.otp,
          arguments: {
            'email': email,
            'mode': _mode,
            'detected_university': _authController.detectedUniversity.value,
            'is_edu_email': _authController.isEduEmail.value,
          },
        );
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

  @override
  void dispose() {
    _otpWorker.dispose();
    _errorWorker.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _onEmailChanged(String value) {
    final uni = University.nameFromEmail(value.trim());
    final domain = University.domainFromEmail(value.trim());
    setState(() {
      _detectedUniversity = uni;
      _isEduEmail = domain != null;
    });
  }

  bool get _isValidEmail {
    final email = _emailController.text.trim();
    final isEdu = University.domainFromEmail(email) != null;
    final isGmail = email.toLowerCase().endsWith('@gmail.com');
    return isEdu || isGmail;
  }

  @override
  Widget build(BuildContext context) {
    final isRegister = _mode == 'register';

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        foregroundColor: AppColors.black,
        title: Text(
          isRegister ? 'Kayıt Ol' : 'Giriş Yap',
          style: AppTextStyles.h4.copyWith(
            color: AppColors.darkText,
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28.0),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: IntrinsicHeight(
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 32),
            Text(
              isRegister
                  ? 'Mail adresini\ngir'
                  : 'Tekrar\nhoş geldin 👋',
              style: AppTextStyles.authHeading.copyWith(
                height: 1.15,
                color: AppColors.black,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isRegister
                  ? 'Üniversite (.edu.tr) veya Gmail ile devam et.\nOtomatik üniversite tespiti yapılır.'
                  : 'Mail adresine bir doğrulama kodu göndereceğiz.',
              style: AppTextStyles.bodyMd.copyWith(color: AppColors.subtitleText),
            ),
            const SizedBox(height: 36),
            // Email field
            TextField(
              controller: _emailController,
              onChanged: _onEmailChanged,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: InputDecoration(
                hintText: 'örn. 22soft1038@isik.edu.tr',
                hintStyle: TextStyle(color: AppColors.hintText),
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
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                suffixIcon: _isEduEmail
                    ? const Icon(Icons.verified, color: AppColors.verified)
                    : null,
              ),
            ),
            // University detection chip
            if (_detectedUniversity != null) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.school, size: 16, color: AppColors.universityBlue),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      _detectedUniversity!,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.universityBlue,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.check_circle,
                      size: 14, color: AppColors.universityAccent),
                ],
              ),
            ] else if (_emailController.text.isNotEmpty &&
                _isEduEmail == false &&
                !_emailController.text.toLowerCase().endsWith('@gmail.com') &&
                _emailController.text.contains('@')) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.info_outline,
                      size: 16, color: AppColors.warningBorder),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Üniversiteniz listede yok - eklenebilir',
                      style: AppTextStyles.bodySm.copyWith(
                        color: AppColors.warningBorder,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
            if (_emailController.text.toLowerCase().endsWith('@gmail.com')) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.warningLight,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                  border: Border.all(color: AppColors.warningBorder),
                ),
                child: const Text(
                  'Gmail ile devam etmek için ilerleyen adımda üniversite mailinizi doğrulamanız gerekecek.',
                  style: TextStyle(fontSize: 13),
                ),
              ),
            ],
            const Spacer(),
            Obx(() {
              final isLoading = _authController.isLoading.value;
              return SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isValidEmail && !isLoading
                      ? () => _authController.sendOtp(_emailController.text.trim())
                      : null,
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
                          'Devam Et',
                          style: AppTextStyles.h5,
                        ),
                ),
              );
            }),
            const SizedBox(height: 32),
          ],
        ),
          ),
        ),
      ),
        ),
    );
  }
}
