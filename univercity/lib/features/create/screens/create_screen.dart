import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/auth/controllers/auth_controller.dart';
import 'package:unipp/features/create/controllers/file_controller.dart';
import 'package:unipp/features/create/models/location_model.dart';
import 'package:unipp/features/create/widgets/location_map_widget.dart';
import 'package:unipp/features/feed/controllers/feed_controller.dart';
import 'package:unipp/features/feed/services/post_service.dart';
import 'package:unipp/features/gamification/controllers/gamification_controller.dart';
import 'package:unipp/core/api/upload_service.dart';
import 'package:unipp/routes/app_routes.dart';
import 'package:unipp/shared/widgets/app_content_type_card.dart';
import 'package:unipp/shared/widgets/app_gradient_action_card.dart';
import 'package:unipp/shared/widgets/app_snackbar.dart';
import 'package:unipp/core/theme/app_responsive.dart';

class Create extends StatelessWidget {
  const Create({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Builder(builder: (context) {
          final r = AppResponsive.of(context);
          return SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: r.screenPadding, vertical: r.scale(24)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Text(
                'Icerik Olustur',
                style: AppTextStyles.screenTitle,
              ),
              const SizedBox(height: 6),
              Text(
                'Ne paylasmak istiyorsun?',
                style: AppTextStyles.body.copyWith(
                    color: AppColors.subtitleText),
              ),
              const SizedBox(height: 32),

              // ── Tweet ──────────────────────────────────────────────
              AppContentTypeCard(
                type: 'Tweet',
                icon: Icons.short_text,
                subtitle: 'Kisa metin paylas',
                onTap: () => _openTweetComposer(context),
              ),

              // ── Fotograf — Nallagram gradient button ──────────────
              AppGradientActionCard(
                label: 'Fotograf Paylas',
                gradientColors: AppColors.instagramGradient,
                icon: Icons.photo_outlined,
                onGalleryTap: () => _openPhotoComposer(
                    context, ImageSource.gallery),
                onCameraTap: () =>
                    _openPhotoComposer(context, ImageSource.camera),
              ),

              // ── Hikaye ─────────────────────────────────────────────
              AppGradientActionCard(
                label: 'Hikaye Paylas',
                gradientColors: AppColors.instagramGradient,
                icon: Icons.auto_stories,
                onGalleryTap: () => Get.toNamed(AppRoutes.createStory),
                onCameraTap: () => Get.toNamed(AppRoutes.createStory),
              ),

              // ── Blog ───────────────────────────────────────────────
              AppContentTypeCard(
                type: 'Blog',
                icon: Icons.article_outlined,
                subtitle: 'Uzun icerik yaz ve paylas',
                onTap: () => Get.toNamed(AppRoutes.blogEditor),
              ),

              // ── Video ─────────────────────────────────────────────
              AppGradientActionCard(
                label: 'Video Paylas',
                gradientColors: AppColors.purpleGradient,
                icon: Icons.videocam_outlined,
                comingSoon: true,
                onGalleryTap: null,
                onCameraTap: null,
              ),
            ],
          ),
        );
        }),
      ),
    );
  }

  void _openTweetComposer(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white.withValues(alpha: 0.0),
      builder: (_) => const _TweetComposer(),
    );
  }

  Future<void> _openPhotoComposer(
      BuildContext context, ImageSource source) async {
    final fileCtrl = Get.find<FileController>();
    await fileCtrl.pickImage(source);
    if (fileCtrl.pickedImage.value != null) {
      await Get.to(() => _PhotoComposer(source: source));
    }
  }
}

// ── Photo Composer (Nallagram _PostComposer style) ────────────────────────────
class _PhotoComposer extends StatefulWidget {
  final ImageSource source;
  const _PhotoComposer({required this.source});

  @override
  State<_PhotoComposer> createState() => _PhotoComposerState();
}

class _PhotoComposerState extends State<_PhotoComposer> {
  final _fileCtrl = Get.find<FileController>();
  final _captionCtrl = TextEditingController();
  String _scope = 'in_university';
  bool _isPosting = false;
  SelectedLocation? _selectedLocation;

  @override
  void dispose() {
    _captionCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickLocation() async {
    final result = await Get.toNamed(AppRoutes.locationPicker);
    if (result is SelectedLocation) {
      setState(() => _selectedLocation = result);
    }
  }

  Future<void> _post() async {
    setState(() => _isPosting = true);
    try {
      // Upload image via MinIO
      String? imageUrl;
      final image = _fileCtrl.pickedImage.value;
      if (image != null) {
        final uploadService = Get.find<UploadService>();
        imageUrl = await uploadService.uploadPostImage(image.path);
      }

      final postService = Get.find<PostService>();
      final post = await postService.createPost(
        content: _captionCtrl.text.trim(),
        type: 'photo',
        scope: _scope,
        latitude: _selectedLocation?.latitude,
        longitude: _selectedLocation?.longitude,
        locationName: _selectedLocation?.displayName,
        imageUrl: imageUrl,
      );
      if (post != null) {
        if (Get.isRegistered<FeedController>()) {
          Get.find<FeedController>().addPost(post);
        }
        // XP hook: refresh points after post creation (+10 XP)
        if (Get.isRegistered<GamificationController>()) {
          Get.find<GamificationController>().refreshPoints().ignore();
        }
        _fileCtrl.clearImage();
        Get.back();
        AppSnackbar.success('Paylaşıldı!', message: 'Fotoğrafın yayınlandı');
      }
    } catch (e) {
      AppSnackbar.error('Hata', message: 'Gönderi yayınlanamadı: $e');
    } finally {
      if (mounted) setState(() => _isPosting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        foregroundColor: AppColors.darkText,
        title: Text(
          'Yeni Fotograf',
          style: AppTextStyles.h4.copyWith(fontSize: 18),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: _isPosting
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2)),
                  )
                : TextButton(
                    onPressed: _post,
                    child: Text(
                      'Paylas',
                      style: AppTextStyles.buttonLabel.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
          ),
        ],
      ),
      body: Obx(() {
        final image = _fileCtrl.pickedImage.value;
        return Builder(builder: (context) {
          final r = AppResponsive.of(context);
          final previewSize = r.wp(52).clamp(160.0, 240.0); // ~52% of width, clamped
          return SingleChildScrollView(
          padding: EdgeInsets.all(r.screenPadding),
          child: Column(
            children: [
              // Image preview
              GestureDetector(
                onTap: () => _fileCtrl.pickImage(widget.source),
                child: Container(
                  width: previewSize,
                  height: previewSize,
                  decoration: BoxDecoration(
                    color: AppColors.avatarFallbackBg,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  child: image != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.xl),
                          child: Image.file(
                            File(image.path),
                            width: previewSize,
                            height: previewSize,
                            fit: BoxFit.cover,
                          ),
                        )
                      : Icon(Icons.camera_alt, color: AppColors.black.withValues(alpha: 0.54)),
                ),
              ),
              const SizedBox(height: 24),

              // Caption
              TextField(
                controller: _captionCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Bir baslik yaz...',
                  hintStyle: AppTextStyles.body.copyWith(
                      color: AppColors.hintText),
                  filled: true,
                  fillColor: AppColors.inputFill,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.input),
                    borderSide: BorderSide.none,
                  ),
                ),
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 12),

              // Location picker
              GestureDetector(
                onTap: _pickLocation,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.inputFill,
                    borderRadius: BorderRadius.circular(AppRadius.input),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        color: _selectedLocation != null
                            ? AppColors.error
                            : AppColors.hintText,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _selectedLocation?.displayName ?? 'Konum ekle (istege bagli)',
                          style: AppTextStyles.body.copyWith(
                            color: _selectedLocation != null
                                ? AppColors.bodyText
                                : AppColors.hintText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (_selectedLocation != null)
                        GestureDetector(
                          onTap: () => setState(() => _selectedLocation = null),
                          child: const Icon(Icons.close, size: 18, color: AppColors.subtitleText),
                        ),
                    ],
                  ),
                ),
              ),
              if (_selectedLocation != null) ...[
                const SizedBox(height: 8),
                LocationMapWidget(
                  latitude: _selectedLocation!.latitude,
                  longitude: _selectedLocation!.longitude,
                ),
              ],
              const SizedBox(height: 12),

              // Scope selector
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AppColors.inputFill,
                  borderRadius: BorderRadius.circular(AppRadius.input),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.public,
                        size: 18, color: AppColors.iconDefault),
                    const SizedBox(width: 8),
                    DropdownButton<String>(
                      value: _scope,
                      underline: const SizedBox.shrink(),
                      items: [
                        DropdownMenuItem(
                            value: 'in_university',
                            child: Text('Universitemde',
                                style: AppTextStyles.bodySm)),
                        DropdownMenuItem(
                            value: 'between',
                            child: Text('Herkese',
                                style: AppTextStyles.bodySm)),
                      ],
                      onChanged: (v) => setState(() => _scope = v!),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
        });
      }),
    );
  }
}

// ── Tweet Composer ─────────────────────────────────────────────────────────────
class _TweetComposer extends StatefulWidget {
  const _TweetComposer();

  @override
  State<_TweetComposer> createState() => _TweetComposerState();
}

class _TweetComposerState extends State<_TweetComposer> {
  final _contentCtrl = TextEditingController();
  String _scope = 'in_university';
  bool _isPosting = false;
  SelectedLocation? _selectedLocation;

  @override
  void dispose() {
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickLocation() async {
    final result = await Get.toNamed(AppRoutes.locationPicker);
    if (result is SelectedLocation) {
      setState(() => _selectedLocation = result);
    }
  }

  Future<void> _post() async {
    final content = _contentCtrl.text.trim();
    if (content.isEmpty) return;
    setState(() => _isPosting = true);
    try {
      final postService = Get.find<PostService>();
      final post = await postService.createPost(
        content: content,
        type: 'tweet',
        scope: _scope,
        latitude: _selectedLocation?.latitude,
        longitude: _selectedLocation?.longitude,
        locationName: _selectedLocation?.displayName,
      );
      if (post != null) {
        if (Get.isRegistered<FeedController>()) {
          Get.find<FeedController>().addPost(post);
        }
        // XP hook: refresh points after tweet creation (+10 XP)
        if (Get.isRegistered<GamificationController>()) {
          Get.find<GamificationController>().refreshPoints().ignore();
        }
        Get.back();
        AppSnackbar.success('Paylaşıldı!', message: 'Gönderin yayınlandı');
      } else {
        AppSnackbar.error('Hata', message: 'Gönderi yayınlanamadı');
      }
    } catch (e) {
      AppSnackbar.error('Hata', message: 'Gönderi yayınlanamadı: $e');
    } finally {
      if (mounted) setState(() => _isPosting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Get.find<AuthController>().user.value;
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.chip)),
      ),
      child: Column(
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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Text('Yeni Gonderi',
                    style: AppTextStyles.cardTitle),
                const Spacer(),
                ElevatedButton(
                  onPressed: _isPosting
                      ? null
                      : () {
                          if (_contentCtrl.text.trim().isNotEmpty) _post();
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.followBlue,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.chip)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 8),
                  ),
                  child: _isPosting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: AppColors.white))
                      : Text('Paylas',
                          style: AppTextStyles.buttonLabel),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 12,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: AppColors.cardBorder,
                          child: Text(
                            user?.displayName.isNotEmpty == true
                                ? user!.displayName[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 14),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _contentCtrl,
                            autofocus: true,
                            maxLines: null,
                            maxLength: 500,
                            decoration: InputDecoration(
                              hintText: 'Ne dusunuyorsun?',
                              hintStyle: AppTextStyles.body.copyWith(color: AppColors.hintText),
                              border: InputBorder.none,
                              counterText: '',
                            ),
                            style: AppTextStyles.bodyLg.copyWith(height: 1.4),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Location chip
                  if (_selectedLocation != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.inputFill,
                        borderRadius: BorderRadius.circular(AppRadius.chip),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.location_on, size: 14, color: AppColors.error),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              _selectedLocation!.displayName,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.bodyText,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: () => setState(() => _selectedLocation = null),
                            child: const Icon(Icons.close, size: 14, color: AppColors.subtitleText),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: const BoxDecoration(
              border:
                  Border(top: BorderSide(color: AppColors.divider)),
            ),
            child: Row(
              children: [
                // Location button
                GestureDetector(
                  onTap: _pickLocation,
                  child: Icon(
                    _selectedLocation != null
                        ? Icons.location_on
                        : Icons.location_on_outlined,
                    size: 20,
                    color: _selectedLocation != null
                        ? AppColors.error
                        : AppColors.iconDefault,
                  ),
                ),
                const SizedBox(width: 16),
                const Icon(Icons.public, size: 18, color: AppColors.iconDefault),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: _scope,
                  underline: const SizedBox.shrink(),
                  items: [
                    DropdownMenuItem(
                        value: 'in_university',
                        child: Text('Universitemde',
                            style: AppTextStyles.bodySm)),
                    DropdownMenuItem(
                        value: 'between',
                        child: Text('Herkese',
                            style: AppTextStyles.bodySm)),
                  ],
                  onChanged: (v) => setState(() => _scope = v!),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
