import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_client.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/auth/controllers/auth_controller.dart';
import 'package:unipp/routes/app_routes.dart';
import 'package:unipp/shared/widgets/app_snackbar.dart';

class Welcome extends StatefulWidget {
  static const String id = 'welcome';
  const Welcome({super.key});

  @override
  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> with SingleTickerProviderStateMixin {
  late final AuthController _authController;
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;
  Worker? _authStateWorker;
  bool _sessionChecked = false;

  @override
  void initState() {
    super.initState();
    _authController = Get.find<AuthController>();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));

    // Do NOT call checkSession() here — AuthController.onInit() already calls it.
    // Calling it twice causes a race condition where two navigation events fire.
    // Instead, observe the authState that onInit's checkSession will eventually set.
    _authStateWorker = ever(_authController.authState, (AuthState state) {
      if (!mounted) return;
      if (state == AuthState.unauthenticated) {
        setState(() => _sessionChecked = true);
        _animController.forward();
      }
      // If authenticated/needsUniversityLink, the centralized ever() in
      // AuthController handles navigation — nothing to do here.
    });
    // Also handle the case where authState was already set before this listener
    // was attached (e.g., cached session check completed synchronously).
    if (_authController.authState.value == AuthState.unauthenticated) {
      _sessionChecked = true;
      _animController.forward();
    }
  }

  void _showServerDialog() {
    final urlCtrl = TextEditingController(text: ApiClient.baseUrl);
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md)),
        title: const Text('Sunucu Ayarı'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: urlCtrl,
              style: AppTextStyles.bodySm.copyWith(color: AppColors.darkText),
              decoration: InputDecoration(
                hintText: 'https://xxx.trycloudflare.com/api/v1',
                fillColor: AppColors.sectionBg,
                suffixIcon: IconButton(
                  icon: const Icon(Icons.paste, size: 18),
                  onPressed: () async {
                    final data = await Clipboard.getData('text/plain');
                    if (data?.text != null) {
                      var url = data!.text!.trim();
                      if (!url.contains('/api/')) {
                        url = url.endsWith('/')
                            ? '${url}api/v1'
                            : '$url/api/v1';
                      }
                      urlCtrl.text = url;
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Fiziksel cihazda test için Cloudflare\ntunnel URL\'ini yapıştırınız.',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.subtitleText,
                fontSize: 11,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              ApiClient.clearBaseUrl();
              Get.back();
              AppSnackbar.info('Sıfırlandı', message: 'Varsayılana dönüldü. Uygulamayı yeniden başlatın.');
            },
            child: const Text('Sıfırla'),
          ),
          ElevatedButton(
            onPressed: () {
              final url = urlCtrl.text.trim();
              if (url.isNotEmpty) {
                ApiClient.setBaseUrl(url);
                Get.back();
                AppSnackbar.success('Kaydedildi', message: 'Uygulamayı yeniden başlatın.');
              }
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _authStateWorker?.dispose();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.black,
      body: Stack(
        children: [
          // Dekoratif arka plan halkaları
          Positioned(
            top: -60,
            right: -40,
            child: _GlowCircle(
              size: size.width * 0.7,
              color: AppColors.white.withValues(alpha: 0.04),
            ),
          ),
          Positioned(
            top: size.height * 0.15,
            left: -80,
            child: _GlowCircle(
              size: size.width * 0.5,
              color: AppColors.white.withValues(alpha: 0.03),
            ),
          ),

          // Server config button (top-right, subtle) — debug only
          if (kDebugMode)
            Positioned(
              top: 50,
              right: 16,
              child: SafeArea(
                child: GestureDetector(
                  onTap: _showServerDialog,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.dns_outlined,
                      color: AppColors.white.withValues(alpha: 0.4),
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),

          SafeArea(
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

                        // Üst rozet — "Türkiye'nin üniversite platformu"
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(AppRadius.chip),
                            border: Border.all(color: AppColors.white.withValues(alpha: 0.15)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const _PulseDot(),
                              const SizedBox(width: 7),
                              Flexible(
                                child: Text(
                                  'Türkiye\'nin üniversite platformu',
                                  style: AppTextStyles.smallLabel.copyWith(
                                    color: AppColors.authTextPrimary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: 0.2,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 28),

                        // Ana başlık
                        Builder(builder: (context) {
                          final r = AppResponsive.of(context);
                          return Text(
                            'Kampüsün\nsosyal sesi.',
                            style: AppTextStyles.authHero.copyWith(
                              fontSize: r.sp(46),
                              height: 1.1,
                              letterSpacing: -1.5,
                            ),
                          );
                        }),

                        const SizedBox(height: 16),

                        // Alt açıklama
                        Builder(builder: (context) {
                          final r = AppResponsive.of(context);
                          return Text(
                            'Üniversite doğrulu hesabınla kendi kampüsünden\nve diğer üniversitelerden içerikleri keşfet.',
                            style: AppTextStyles.authBody.copyWith(
                              fontSize: r.sp(14),
                              color: AppColors.authTextSecondary,
                              height: 1.55,
                              letterSpacing: 0.1,
                            ),
                          );
                        }),

                        const SizedBox(height: 40),

                        // Özellik satırları
                        const _FeatureRow(
                          icon: Icons.school_rounded,
                          iconColor: AppColors.universityAccent,
                          label: 'IN UNI',
                          description: 'Sadece kendi üniversitenden gelen içerikler',
                        ),
                        const SizedBox(height: 16),
                        const _FeatureRow(
                          icon: Icons.public_rounded,
                          iconColor: AppColors.accent,
                          label: 'BETWEEN',
                          description: 'Tüm Türkiye üniversitelerinden gündem',
                        ),
                        const SizedBox(height: 16),
                        const _FeatureRow(
                          icon: Icons.groups_rounded,
                          iconColor: AppColors.success,
                          label: 'KULÜPLER & ETKİNLİKLER',
                          description: 'Kulüplere katıl, etkinlikleri kaçırma',
                        ),

                        const Spacer(),

                        // CTA butonları
                        FadeTransition(
                          opacity: _fadeAnim,
                          child: SlideTransition(
                            position: _slideAnim,
                            child: Column(
                              children: [
                                // Birincil CTA — beyaz, güçlü
                                SizedBox(
                                  width: double.infinity,
                                  height: 54,
                                  child: ElevatedButton(
                                    onPressed: _sessionChecked
                                        ? () => Get.toNamed(
                                              Routes.emailAuth,
                                              arguments: {'mode': 'register'},
                                            )
                                        : null,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.white,
                                      foregroundColor: AppColors.darkText,
                                      disabledBackgroundColor: AppColors.glassWhiteLight,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(AppRadius.searchBar),
                                      ),
                                    ),
                                    child: !_sessionChecked
                                        ? SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: AppColors.black.withValues(alpha: 0.4),
                                            ),
                                          )
                                        : Text(
                                            'Ücretsiz Başla',
                                            style: AppTextStyles.h5.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color: null,
                                              letterSpacing: 0.1,
                                            ),
                                          ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                // İkincil CTA — link stili, görsel hiyerarşide geri planda
                                GestureDetector(
                                  onTap: _sessionChecked
                                      ? () => Get.toNamed(
                                            Routes.emailAuth,
                                            arguments: {'mode': 'login'},
                                          )
                                      : null,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                    child: Text(
                                      'Zaten hesabım var  →',
                                      style: AppTextStyles.authBody.copyWith(
                                        color: _sessionChecked
                                            ? AppColors.authTextSecondary
                                            : AppColors.white.withValues(alpha: 0.25),
                                        fontWeight: FontWeight.w500,
                                        letterSpacing: 0.2,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 28),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Yardımcı widget'lar ────────────────────────────────────────────────────

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String description;

  const _FeatureRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = Color.fromARGB(
      31, // ~12% opacity
      (iconColor.r * 255.0).round() & 0xff,
      (iconColor.g * 255.0).round() & 0xff,
      (iconColor.b * 255.0).round() & 0xff,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.smallLabel.copyWith(
                  color: iconColor,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: AppTextStyles.bodySm.copyWith(
                  color: AppColors.white.withValues(alpha: 0.65),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GlowCircle extends StatelessWidget {
  final double size;
  final Color color;
  const _GlowCircle({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class _PulseDot extends StatelessWidget {
  const _PulseDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: const BoxDecoration(
        color: AppColors.success,
        shape: BoxShape.circle,
      ),
    );
  }
}
