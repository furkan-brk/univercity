import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pinput/pinput.dart';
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
  bool _showProfileFields = true;
  late final AuthController _authController;

  @override
  void initState() {
    super.initState();
    _authController = Get.find<AuthController>();
    _setupListeners();
  }

  void _setupListeners() {
    // Listen for authentication success
    ever(_authController.user, (user) {
      if (user != null && !_authController.needsUniversityLink.value) {
        Get.offAllNamed(Routes.nav);
      } else if (user != null && _authController.needsUniversityLink.value) {
        Get.offAllNamed(Routes.universityLink);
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
    _otpController.dispose();
    _usernameController.dispose();
    _displayNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final email = args?['email'] as String? ?? '';
    final detectedUniversity = args?['detected_university'] as String?;

    final defaultTheme = PinTheme(
      width: 52,
      height: 56,
      textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(10),
      ),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            const Text(
              'Kodu gir',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            RichText(
              text: TextSpan(
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                children: [
                  const TextSpan(text: '6 haneli kodu '),
                  TextSpan(
                    text: email,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  const TextSpan(text: ' adresine gönderdik.'),
                ],
              ),
            ),
            if (detectedUniversity != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.school, size: 15, color: Colors.blue.shade600),
                  const SizedBox(width: 5),
                  Text(
                    detectedUniversity,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.blue.shade700,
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
                    border: Border.all(color: Colors.black, width: 1.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onCompleted: (_) => _submit(email),
              ),
            ),
            const SizedBox(height: 28),
            // Profile fields (for new users)
            if (_showProfileFields) ...[
              const Divider(),
              const SizedBox(height: 16),
              Text(
                'Profilini oluştur',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade800,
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
            ],
            Obx(() {
              final isLoading = _authController.isLoading.value;
              return SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: isLoading ? null : () => _submit(email),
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
                          'Doğrula & Devam Et',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              );
            }),
            const SizedBox(height: 16),
            Center(
              child: TextButton(
                onPressed: () => _authController.sendOtp(email),
                child: Text(
                  'Kodu tekrar gönder',
                  style: TextStyle(
                    color: Colors.grey.shade600,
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

  void _submit(String email) {
    final otp = _otpController.text.trim();
    if (otp.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('6 haneli kodu giriniz')),
      );
      return;
    }
    final username = _usernameController.text.trim();
    final displayName = _displayNameController.text.trim();
    if (username.isEmpty || displayName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ad ve kullanıcı adı zorunludur')),
      );
      return;
    }

    _authController.verifyOtp(
      email: email,
      otp: otp,
      username: username.startsWith('@') ? username.substring(1) : username,
      displayName: displayName,
    );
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
        hintStyle: TextStyle(color: Colors.grey.shade400),
        prefixIcon: Icon(icon, size: 20, color: Colors.grey.shade500),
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}
