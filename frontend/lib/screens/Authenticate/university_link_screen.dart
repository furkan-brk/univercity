import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubits/auth/auth_cubit.dart';
import '../../cubits/auth/auth_state.dart';
import '../../models/user_model.dart';
import 'otp_screen.dart';

class UniversityLinkScreen extends StatefulWidget {
  static const String id = 'university_link';
  const UniversityLinkScreen({super.key});

  @override
  State<UniversityLinkScreen> createState() => _UniversityLinkScreenState();
}

class _UniversityLinkScreenState extends State<UniversityLinkScreen> {
  final _uniEmailController = TextEditingController();
  String? _detectedUniversity;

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
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthOtpSent) {
          Navigator.pushNamed(context, OtpScreen.id, arguments: {
            'email': state.email,
            'detected_university': state.detectedUniversity,
            'is_edu_email': state.isEduEmail,
          });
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
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28.0),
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
                BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) {
                    final isLoading = state is AuthLoading;
                    return Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _isValidEduEmail && !isLoading
                                ? () => context
                                    .read<AuthCubit>()
                                    .linkUniversityEmail(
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
                            // Skip for now, can link later from profile
                            Navigator.pushReplacementNamed(
                                context, '/nav');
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
                  },
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
