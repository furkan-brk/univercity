import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:unipp/core/api/upload_service.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/auth/controllers/auth_controller.dart';
import 'package:unipp/features/profile/controllers/profile_controller.dart';
import 'package:unipp/shared/widgets/app_avatar.dart';
import 'package:unipp/shared/widgets/app_snackbar.dart';

class EditProfile extends StatefulWidget {
  const EditProfile({super.key});

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  late final TextEditingController _displayNameCtrl;
  late final TextEditingController _bioCtrl;
  final _formKey = GlobalKey<FormState>();

  bool _isUploadingAvatar = false;
  double _uploadProgress = 0;
  String? _newAvatarUrl;

  @override
  void initState() {
    super.initState();
    final user = Get.find<AuthController>().user.value;
    _displayNameCtrl = TextEditingController(text: user?.displayName ?? '');
    _bioCtrl = TextEditingController(text: user?.bio ?? '');
  }

  @override
  void dispose() {
    _displayNameCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final source = await _showImageSourceDialog();
    if (source == null) return;

    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: source,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );
    if (image == null) return;

    setState(() {
      _isUploadingAvatar = true;
      _uploadProgress = 0;
    });

    try {
      final uploadService = Get.find<UploadService>();
      final url = await uploadService.uploadAvatar(
        image.path,
        onProgress: (progress) {
          if (mounted) {
            setState(() => _uploadProgress = progress);
          }
        },
      );
      if (url != null) {
        setState(() => _newAvatarUrl = url);
        AppSnackbar.success('Basarili', message: 'Fotograf yuklendi');
      } else {
        AppSnackbar.error('Hata', message: 'Fotograf yuklenemedi');
      }
    } catch (e) {
      AppSnackbar.error('Hata', message: 'Fotograf yuklenemedi');
    } finally {
      if (mounted) {
        setState(() {
          _isUploadingAvatar = false;
          _uploadProgress = 0;
        });
      }
    }
  }

  Future<ImageSource?> _showImageSourceDialog() async {
    return showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.disabledBg,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text('Fotograf Sec', style: AppTextStyles.cardTitle),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined,
                  color: AppColors.primary),
              title: Text('Galeriden Sec', style: AppTextStyles.body),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined,
                  color: AppColors.primary),
              title: Text('Kamera', style: AppTextStyles.body),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final profileController = Get.find<ProfileController>();
    final success = await profileController.updateProfile(
      displayName: _displayNameCtrl.text.trim(),
      bio: _bioCtrl.text.trim(),
      avatarUrl: _newAvatarUrl,
    );
    if (success) {
      Get.back();
      AppSnackbar.success('Basarili', message: 'Profilin guncellendi');
    } else {
      AppSnackbar.error('Hata',
          message:
              profileController.errorMessage.value ?? 'Guncelleme basarisiz');
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileController = Get.find<ProfileController>();
    final authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: Text('Profili Duzenle', style: AppTextStyles.h4),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.darkText,
        elevation: 0,
        actions: [
          Obx(() => TextButton(
                onPressed: profileController.isUpdating.value ||
                        _isUploadingAvatar
                    ? null
                    : _save,
                child: profileController.isUpdating.value
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text('Kaydet',
                        style: AppTextStyles.h6
                            .copyWith(color: AppColors.primary)),
              )),
        ],
      ),
      body: Builder(builder: (context) {
        final r = AppResponsive.of(context);
        return Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.all(r.screenPadding),
            children: [
              // ── Avatar section ──────────────────────────────────
              Center(
                child: GestureDetector(
                  onTap: _isUploadingAvatar ? null : _pickAvatar,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Obx(() {
                        final user = authController.user.value;
                        final avatarUrl = _newAvatarUrl ?? user?.avatarUrl;
                        return AppAvatar(
                          url: avatarUrl,
                          displayName: user?.displayName ?? '?',
                          radius: r.scale(52),
                        );
                      }),
                      // Upload progress overlay
                      if (_isUploadingAvatar)
                        Container(
                          width: r.scale(104),
                          height: r.scale(104),
                          decoration: BoxDecoration(
                            color: AppColors.black.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: SizedBox(
                              width: r.scale(40),
                              height: r.scale(40),
                              child: CircularProgressIndicator(
                                value: _uploadProgress > 0
                                    ? _uploadProgress
                                    : null,
                                strokeWidth: 3,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ),
                      // Camera icon badge
                      if (!_isUploadingAvatar)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: r.scale(32),
                            height: r.scale(32),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: AppColors.white, width: 2),
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              size: 16,
                              color: AppColors.textOnPrimary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'Degistirmek icin dokun',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.subtitleText,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ── Name field ──────────────────────────────────────
              Text('Ad Soyad',
                  style: AppTextStyles.caption
                      .copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _displayNameCtrl,
                decoration: InputDecoration(
                  hintText: 'Ad Soyad',
                  filled: true,
                  fillColor: AppColors.sectionBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.input),
                    borderSide:
                        const BorderSide(color: AppColors.borderLight),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.input),
                    borderSide:
                        const BorderSide(color: AppColors.borderLight),
                  ),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Ad zorunlu' : null,
              ),
              const SizedBox(height: 20),

              // ── Bio field ───────────────────────────────────────
              Text('Biyografi',
                  style: AppTextStyles.caption
                      .copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _bioCtrl,
                maxLines: 4,
                maxLength: 200,
                decoration: InputDecoration(
                  hintText: 'Kendini tanit...',
                  filled: true,
                  fillColor: AppColors.sectionBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.input),
                    borderSide:
                        const BorderSide(color: AppColors.borderLight),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.input),
                    borderSide:
                        const BorderSide(color: AppColors.borderLight),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
