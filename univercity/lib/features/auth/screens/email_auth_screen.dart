import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
  String? _detectedUniversity;
  bool _isEduEmail = false;

  @override
  void initState() {
    super.initState();
    _authController = Get.find<AuthController>();
    _setupListeners();
  }

  void _setupListeners() {
    // Listen for OTP sent state
    ever(_authController.otpSentEmail, (email) {
      if (email != null && email == _emailController.text.trim()) {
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

    // Listen for errors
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
    final mode = (ModalRoute.of(context)?.settings.arguments
        as Map<String, dynamic>?)?['mode'] as String? ?? 'register';
    final isRegister = mode == 'register';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        title: Text(
          isRegister ? 'Kayıt Ol' : 'Giriş Yap',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.black,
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
                  ? 'Üniversite mailinle veya\nGmail ile devam et'
                  : 'Mailinle giriş yap',
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                height: 1.2,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '.edu.tr ile otomatik üniversite tespiti yapılır',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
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
                  borderSide: const BorderSide(color: Colors.black, width: 1.5),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                suffixIcon: _isEduEmail
                    ? const Icon(Icons.verified, color: Colors.green)
                    : null,
              ),
            ),
            // University detection chip
            if (_detectedUniversity != null) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.school, size: 16, color: Colors.blue.shade600),
                  const SizedBox(width: 6),
                  Text(
                    _detectedUniversity!,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.blue.shade700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.check_circle,
                      size: 14, color: Colors.blue.shade400),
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
                      size: 16, color: Colors.orange.shade600),
                  const SizedBox(width: 6),
                  Text(
                    'Üniversiteniz listede yok - eklenebilir',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.orange.shade700,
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
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber.shade200),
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
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'OTP Gönder',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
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
