import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
  String? _detectedUniversity;

  @override
  void initState() {
    super.initState();
    _authController = Get.find<AuthController>();
    _setupListeners();
  }

  void _setupListeners() {
    ever(_authController.otpSentEmail, (email) {
      if (email != null && email == _uniEmailController.text.trim()) {
        Get.toNamed(
          Routes.otp,
          arguments: {
            'email': email,
            'detected_university': _authController.detectedUniversity.value,
            'is_edu_email': _authController.isEduEmail.value,
          },
        );
      }
    });

    ever(_authController.errorMessage, (error) {
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error),
            backgroundColor: Colors.red.shade700,
          ),
        );
        _authController.clearError();
      }
    });
  }

  @override
  void dispose() {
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
      backgroundColor: Colors.white,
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
                    const Text(
                      'Üniversiteni bağla',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Üniversite içeriklerine erişmek ve "In University" akışını görmek için .edu.tr mailinle doğrulama yapman gerekiyor.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                        height: 1.5,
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
                        hintStyle: TextStyle(color: Colors.grey.shade400),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: Colors.black, width: 1.5),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 16),
                        suffixIcon: _isValidEduEmail
                            ? const Icon(Icons.verified, color: Colors.green)
                            : null,
                      ),
                    ),
                    if (_detectedUniversity != null) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(Icons.school,
                              size: 16, color: Colors.blue.shade600),
                          const SizedBox(width: 6),
                          Text(
                            _detectedUniversity!,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.blue.shade700,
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
                                backgroundColor: Colors.black,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor: Colors.grey.shade300,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: isLoading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2, color: Colors.white),
                                    )
                                  : const Text(
                                      'Doğrulama Kodu Gönder',
                                      style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600),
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
                                color: Colors.grey.shade500,
                              ),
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
