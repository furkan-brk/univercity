import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubits/auth/auth_cubit.dart';
import '../../cubits/auth/auth_state.dart';
import '../../models/user_model.dart';
import 'otp_screen.dart';

class EmailAuthScreen extends StatefulWidget {
  static const String id = 'email_auth';

  const EmailAuthScreen({super.key});

  @override
  State<EmailAuthScreen> createState() => _EmailAuthScreenState();
}

class _EmailAuthScreenState extends State<EmailAuthScreen> {
  final _emailController = TextEditingController();
  String? _detectedUniversity;
  bool _isEduEmail = false;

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

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthOtpSent) {
          Navigator.pushNamed(
            context,
            OtpScreen.id,
            arguments: {
              'email': state.email,
              'detected_university': state.detectedUniversity,
              'is_edu_email': state.isEduEmail,
            },
          );
        } else if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red.shade700,
            ),
          );
        }
      },
      child: Scaffold(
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
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28.0),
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
              BlocBuilder<AuthCubit, AuthState>(
                builder: (context, state) {
                  final isLoading = state is AuthLoading;
                  return SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isValidEmail && !isLoading
                          ? () => context
                              .read<AuthCubit>()
                              .sendOtp(_emailController.text.trim())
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
                },
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
