import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/auth/controllers/auth_controller.dart';
import 'package:unipp/routes/app_routes.dart';
import 'package:unipp/shared/models/user_model.dart';

class UniversityLinkScreen extends StatefulWidget {
  static const String id = 'university_link';
  const UniversityLinkScreen({super.key});

  @override
  State<UniversityLinkScreen> createState() => _UniversityLinkScreenState();
}

class _UniversityLinkScreenState extends State<UniversityLinkScreen> {
  final _uniEmailController = TextEditingController();
  late final AuthController _authController;
  late final Worker _otpWorker;
  late final Worker _errorWorker;
  String? _detectedUniversity;

  @override
  void initState() {
    super.initState();
    _authController = Get.find<AuthController>();
    _setupListeners();
  }

  void _setupListeners() {
    _otpWorker = ever(_authController.otpSentEmail, (email) {
      if (email != null && email == _uniEmailController.text.trim()) {
        Get.toNamed(
          Routes.otp,
          arguments: {
            'email': email,
            'mode': 'register', // uni link her zaman yeni doğrulama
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
    _uniEmailController.dispose();
    super.dispose();
  }

  void _onEmailChanged(String value) {
    setState(() {
      _detectedUniversity = University.nameFromEmail(value.trim());
    });
  }

  bool get _isValidEduEmail {
    return University.domainFromEmail(_uniEmailController.text.trim()) != null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        foregroundColor: AppColors.black,
        leading: IconButton(
          icon: const Icon(CupertinoIcons.back),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28.0),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 48),
                    Text(
                      'Üniversiteni bağla',
                      style: AppTextStyles.h1.copyWith(
                        color: AppColors.black,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Üniversite içeriklerine erişmek ve "In University" akışını görmek için .edu.tr mailinle doğrulama yapman gerekiyor.',
                      style: AppTextStyles.bodyMd.copyWith(
                        color: AppColors.iconDefault,
                      ),
                    ),
                    const SizedBox(height: 36),
                    TextField(
                      controller: _uniEmailController,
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
                          borderSide:
                              const BorderSide(color: AppColors.black, width: 1.5),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 16),
                        suffixIcon: _isValidEduEmail
                            ? const Icon(Icons.verified, color: AppColors.verified)
                            : null,
                      ),
                    ),
                    if (_detectedUniversity != null) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(Icons.school,
                              size: 16, color: AppColors.universityBlue),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              _detectedUniversity!,
                              style: const TextStyle(
                                fontSize: 14,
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
                    const Spacer(),
                    Obx(() {
                      final isLoading = _authController.isLoading.value;
                      return Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              onPressed: _isValidEduEmail && !isLoading
                                  ? () => _authController.linkUniversityEmail(
                                      _uniEmailController.text.trim())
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
                                          strokeWidth: 2, color: AppColors.white),
                                    )
                                  : Text(
                                      'Doğrulama Kodu Gönder',
                                      style: AppTextStyles.h5,
                                    ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: () {
                              Get.offAllNamed(Routes.nav);
                            },
                            child: Text(
                              'Şimdi değil (sadece Between Universities görünür)',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.subtitleText,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      );
                    }),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
