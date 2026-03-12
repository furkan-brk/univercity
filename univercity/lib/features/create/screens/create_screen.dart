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

class Create extends StatelessWidget {
  const Create({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Text(
                'İçerik Oluştur',
                style: AppTextStyles.screenTitle,
              ),
              const SizedBox(height: 6),
              Text(
                'Ne paylaşmak istiyorsun?',
                style: AppTextStyles.body.copyWith(
                    color: AppColors.subtitleText),
              ),
              const SizedBox(height: 32),

              // ── Tweet ──────────────────────────────────────────────
              _ContentTypeCard(
                type: 'Tweet',
                icon: Icons.short_text,
                subtitle: 'Kısa metin paylaş',
                onTap: () => _openTweetComposer(context),
              ),

              // ── Fotoğraf — Nallagram gradient button ──────────────
              _GradientActionCard(
                label: 'Fotoğraf Paylaş',
                gradientColors: AppColors.instagramGradient,
                icon: Icons.photo_outlined,
                onGalleryTap: () => _openPhotoComposer(
                    context, ImageSource.gallery),
                onCameraTap: () =>
                    _openPhotoComposer(context, ImageSource.camera),
              ),

              // ── Hikaye ─────────────────────────────────────────────
              _GradientActionCard(
                label: 'Hikaye Paylas',
                gradientColors: const [
                  Color(0xFF833AB4),
                  Color(0xFFFD1D1D),
                  Color(0xFFFCB045),
                ],
                icon: Icons.auto_stories,
                onGalleryTap: () => Get.toNamed(AppRoutes.createStory),
                onCameraTap: () => Get.toNamed(AppRoutes.createStory),
              ),

              // ── Blog ───────────────────────────────────────────────
              _ContentTypeCard(
                type: 'Blog',
                icon: Icons.article_outlined,
                subtitle: 'Uzun icerik yaz ve paylas',
                onTap: () => Get.toNamed(AppRoutes.blogEditor),
              ),

              // ── Video ─────────────────────────────────────────────
              _GradientActionCard(
                label: 'Video Paylaş',
                gradientColors: AppColors.purpleGradient,
                icon: Icons.videocam_outlined,
                comingSoon: true,
                onGalleryTap: null,
                onCameraTap: null,
              ),
            ],
          ),
        ),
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

// ── Nallagram-style gradient action card ─────────────────────────────────────
class _GradientActionCard extends StatelessWidget {
  final String label;
  final List<Color> gradientColors;
  final IconData icon;
  final VoidCallback? onGalleryTap;
  final VoidCallback? onCameraTap;
  final bool comingSoon;

  const _GradientActionCard({
    required this.label,
    required this.gradientColors,
    required this.icon,
    required this.onGalleryTap,
    required this.onCameraTap,
    this.comingSoon = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          // Gallery button
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: comingSoon
                    ? LinearGradient(
                        colors: gradientColors
                            .map((c) => c.withValues(alpha: 0.35))
                            .toList(),
                        begin: Alignment.bottomRight,
                        end: Alignment.topLeft,
                      )
                    : LinearGradient(
                        colors: gradientColors,
                        begin: Alignment.bottomRight,
                        end: Alignment.topLeft,
                      ),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: TextButton.icon(
                onPressed: comingSoon ? null : onGalleryTap,
                icon: Icon(icon, color: AppColors.white, size: 18),
                label: Text(
                  comingSoon ? '$label (Yakında)' : label,
                  style: AppTextStyles.buttonLabel.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          if (!comingSoon) ...[
            const SizedBox(width: 8),
            // Camera button
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: gradientColors,
                  begin: Alignment.bottomRight,
                  end: Alignment.topLeft,
                ),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: IconButton(
                onPressed: onCameraTap,
                icon: const Icon(Icons.camera_alt,
                    color: AppColors.white, size: 20),
                tooltip: 'Kamera',
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Standard content type card ────────────────────────────────────────────────
class _ContentTypeCard extends StatelessWidget {
  final String type;
  final IconData icon;
  final String subtitle;
  final VoidCallback? onTap;

  const _ContentTypeCard({
    required this.type,
    required this.icon,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = onTap != null;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border.all(
            color: isActive ? AppColors.universityBlueBg : AppColors.cardBorder),
        borderRadius: BorderRadius.circular(AppRadius.md),
        color: isActive ? AppColors.universityBlueBg.withValues(alpha: 0.4) : AppColors.white,
      ),
      child: ListTile(
        leading:
            Icon(icon, color: isActive ? AppColors.followBlue : AppColors.hintText),
        title: Text(type,
            style: AppTextStyles.h5.copyWith(
                fontSize: 15,
                color: isActive ? AppColors.darkText : AppColors.hintText)),
        subtitle: Text(subtitle,
            style: AppTextStyles.caption.copyWith(
                color: isActive
                    ? AppColors.iconDefault
                    : AppColors.hintText)),
        trailing: Icon(Icons.arrow_forward_ios,
            size: 14,
            color: isActive ? AppColors.followBlue.withValues(alpha: 0.5) : AppColors.iconLight),
        onTap: onTap,
      ),
    );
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
        Get.snackbar(
          'Paylaşıldı!',
          'Fotoğrafın yayınlandı',
          backgroundColor: AppColors.success.withValues(alpha: 0.2),
          colorText: AppColors.verified,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Hata',
        'Gönderi yayınlanamadı: $e',
        backgroundColor: AppColors.errorLight,
        colorText: AppColors.error,
        snackPosition: SnackPosition.BOTTOM,
      );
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
          'Yeni Fotoğraf',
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
                      'Paylaş',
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
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Image preview (200x200)
              GestureDetector(
                onTap: () => _fileCtrl.pickImage(widget.source),
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    color: AppColors.avatarFallbackBg,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  child: image != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.xl),
                          child: Image.file(
                            File(image.path),
                            width: 200,
                            height: 200,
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
                  hintText: 'Bir başlık yaz...',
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
                      items: const [
                        DropdownMenuItem(
                            value: 'in_university',
                            child: Text('Üniversitemde',
                                style: TextStyle(
                                    fontFamily: 'Metropolis', fontSize: 13))),
                        DropdownMenuItem(
                            value: 'between',
                            child: Text('Herkese',
                                style: TextStyle(
                                    fontFamily: 'Metropolis', fontSize: 13))),
                      ],
                      onChanged: (v) => setState(() => _scope = v!),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

// ── Tweet Composer (unchanged from before) ────────────────────────────────────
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
    final postService = Get.find<PostService>();
    final post = await postService.createPost(
      content: content,
      type: 'tweet',
      scope: _scope,
      latitude: _selectedLocation?.latitude,
      longitude: _selectedLocation?.longitude,
      locationName: _selectedLocation?.displayName,
    );
    setState(() => _isPosting = false);
    if (post != null) {
      if (Get.isRegistered<FeedController>()) {
        Get.find<FeedController>().addPost(post);
      }
      // XP hook: refresh points after tweet creation (+10 XP)
      if (Get.isRegistered<GamificationController>()) {
        Get.find<GamificationController>().refreshPoints().ignore();
      }
      Get.back();
      Get.snackbar('Paylaşıldı!', 'Gönderin yayınlandı',
          backgroundColor: AppColors.success.withValues(alpha: 0.2),
          colorText: AppColors.verified,
          snackPosition: SnackPosition.BOTTOM);
    } else {
      Get.snackbar('Hata', 'Gönderi yayınlanamadı',
          backgroundColor: AppColors.errorLight,
          colorText: AppColors.error,
          snackPosition: SnackPosition.BOTTOM);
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
                Text('Yeni Gönderi',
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
                      : const Text('Paylaş',
                          style: TextStyle(fontFamily: 'Metropolis')),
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
                            decoration: const InputDecoration(
                              hintText: 'Ne dusunuyorsun?',
                              hintStyle: TextStyle(fontFamily: 'Metropolis'),
                              border: InputBorder.none,
                              counterText: '',
                            ),
                            style: const TextStyle(
                                fontFamily: 'Metropolis', fontSize: 16, height: 1.4),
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
            decoration: BoxDecoration(
              border:
                  const Border(top: BorderSide(color: AppColors.divider)),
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
                  items: const [
                    DropdownMenuItem(
                        value: 'in_university',
                        child: Text('Universitemde',
                            style: TextStyle(
                                fontFamily: 'Metropolis', fontSize: 13))),
                    DropdownMenuItem(
                        value: 'between',
                        child: Text('Herkese',
                            style: TextStyle(
                                fontFamily: 'Metropolis', fontSize: 13))),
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
