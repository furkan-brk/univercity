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
                onGalleryTap: () => _openPhotoComposer(context),
                onCameraTap: () => _openPhotoComposerCamera(context),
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

  Future<void> _openPhotoComposer(BuildContext context) async {
    final fileCtrl = Get.find<FileController>();
    fileCtrl.clearImages();
    await fileCtrl.pickMultipleImages();
    if (fileCtrl.pickedImages.isNotEmpty) {
      await Get.to(() => const _PhotoComposer());
    }
  }

  Future<void> _openPhotoComposerCamera(BuildContext context) async {
    final fileCtrl = Get.find<FileController>();
    fileCtrl.clearImages();
    await fileCtrl.pickImageFromCamera();
    if (fileCtrl.pickedImages.isNotEmpty) {
      await Get.to(() => const _PhotoComposer());
    }
  }
}

// ── Photo Composer (multi-image support) ──────────────────────────────────────
class _PhotoComposer extends StatefulWidget {
  const _PhotoComposer();

  @override
  State<_PhotoComposer> createState() => _PhotoComposerState();
}

class _PhotoComposerState extends State<_PhotoComposer> {
  final _fileCtrl = Get.find<FileController>();
  final _captionCtrl = TextEditingController();
  String _scope = 'in_university';
  bool _isPosting = false;
  SelectedLocation? _selectedLocation;

  // Per-file upload progress: index -> progress (0.0 - 1.0)
  final Map<int, double> _uploadProgress = {};
  int _currentUploadIndex = -1;
  bool _isCancelled = false;

  @override
  void dispose() {
    _captionCtrl.dispose();
    _isCancelled = true;
    super.dispose();
  }

  Future<void> _pickLocation() async {
    final result = await Get.toNamed(AppRoutes.locationPicker);
    if (result is SelectedLocation) {
      setState(() => _selectedLocation = result);
    }
  }

  Future<void> _addMorePhotos() async {
    await _fileCtrl.pickMultipleImages();
    if (mounted) setState(() {});
  }

  Future<void> _addFromCamera() async {
    await _fileCtrl.pickImageFromCamera();
    if (mounted) setState(() {});
  }

  Future<void> _post() async {
    if (_fileCtrl.pickedImages.isEmpty) {
      AppSnackbar.warning('Uyari', message: 'En az bir fotograf sec');
      return;
    }

    setState(() {
      _isPosting = true;
      _uploadProgress.clear();
      _currentUploadIndex = 0;
      _isCancelled = false;
    });

    try {
      // Upload all images
      final uploadService = Get.find<UploadService>();
      final mediaUrls = <String>[];

      for (int i = 0; i < _fileCtrl.pickedImages.length; i++) {
        if (_isCancelled) return;

        setState(() => _currentUploadIndex = i);

        final file = _fileCtrl.pickedImages[i];
        final url = await uploadService.uploadPostImage(
          file.path,
          onProgress: (progress) {
            if (mounted && !_isCancelled) {
              setState(() => _uploadProgress[i] = progress);
            }
          },
        );

        if (url != null) {
          mediaUrls.add(url);
        }
      }

      if (_isCancelled) return;

      // Create post with uploaded media
      final postService = Get.find<PostService>();
      final post = await postService.createPost(
        content: _captionCtrl.text.trim(),
        type: 'photo',
        scope: _scope,
        latitude: _selectedLocation?.latitude,
        longitude: _selectedLocation?.longitude,
        locationName: _selectedLocation?.displayName,
        imageUrl: mediaUrls.isNotEmpty ? mediaUrls.first : null,
        mediaUrls: mediaUrls.length > 1 ? mediaUrls : null,
      );

      if (post != null) {
        if (Get.isRegistered<FeedController>()) {
          Get.find<FeedController>().addPost(post);
        }
        if (Get.isRegistered<GamificationController>()) {
          Get.find<GamificationController>().refreshPoints().ignore();
        }
        _fileCtrl.clearImages();
        Get.back();
        AppSnackbar.success('Paylasildi!', message: 'Fotografin yayinlandi');
      }
    } catch (e) {
      if (!_isCancelled) {
        AppSnackbar.error('Hata', message: 'Gonderi yayinlanamadi: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPosting = false;
          _currentUploadIndex = -1;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isPosting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _isPosting) {
          _showCancelDialog();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.white,
        appBar: AppBar(
          backgroundColor: AppColors.white,
          elevation: 0,
          foregroundColor: AppColors.darkText,
          title: Text(
            'Yeni Fotograf',
            style: AppTextStyles.h4.copyWith(fontSize: 18),
          ),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              if (_isPosting) {
                _showCancelDialog();
              } else {
                _fileCtrl.clearImages();
                Get.back();
              }
            },
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: _isPosting
                  ? Padding(
                      padding: const EdgeInsets.all(12),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          value: _totalProgress,
                        ),
                      ),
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
          final images = _fileCtrl.pickedImages;
          return Builder(builder: (context) {
            final r = AppResponsive.of(context);
            return SingleChildScrollView(
            padding: EdgeInsets.all(r.screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Image thumbnails grid ──────────────────────
                _ImageGrid(
                  images: images,
                  uploadProgress: _uploadProgress,
                  currentUploadIndex: _currentUploadIndex,
                  isPosting: _isPosting,
                  onRemove: (index) {
                    _fileCtrl.removeImage(index);
                    setState(() {});
                  },
                  onAddGallery: images.length < kMaxPostImages
                      ? _addMorePhotos
                      : null,
                  onAddCamera: images.length < kMaxPostImages
                      ? _addFromCamera
                      : null,
                ),
                const SizedBox(height: 6),
                Text(
                  '${images.length}/$kMaxPostImages fotograf',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.subtitleText,
                  ),
                ),
                const SizedBox(height: 16),

                // ── Upload progress bar ───────────────────────
                if (_isPosting) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                    child: LinearProgressIndicator(
                      value: _totalProgress,
                      backgroundColor: AppColors.inputFill,
                      color: AppColors.primary,
                      minHeight: 4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _currentUploadIndex >= 0
                        ? 'Yukleniyor ${_currentUploadIndex + 1}/${images.length}...'
                        : 'Hazirlaniyor...',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.subtitleText,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // ── Caption ───────────────────────────────────
                TextField(
                  controller: _captionCtrl,
                  maxLines: 3,
                  enabled: !_isPosting,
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

                // ── Location picker ───────────────────────────
                GestureDetector(
                  onTap: _isPosting ? null : _pickLocation,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 14),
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
                            _selectedLocation?.displayName ??
                                'Konum ekle (istege bagli)',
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
                            onTap: () =>
                                setState(() => _selectedLocation = null),
                            child: const Icon(Icons.close,
                                size: 18, color: AppColors.subtitleText),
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

                // ── Scope selector ────────────────────────────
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
                        onChanged: _isPosting
                            ? null
                            : (v) => setState(() => _scope = v!),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
          });
        }),
      ),
    );
  }

  double? get _totalProgress {
    final total = _fileCtrl.pickedImages.length;
    if (total == 0) return null;
    double sum = 0;
    for (int i = 0; i < total; i++) {
      sum += _uploadProgress[i] ?? 0;
    }
    return sum / total;
  }

  void _showCancelDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Yuklemeyi iptal et?', style: AppTextStyles.cardTitle),
        content: Text(
          'Devam eden yukleme iptal edilecek.',
          style: AppTextStyles.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Devam et',
                style: AppTextStyles.bodySm
                    .copyWith(color: AppColors.subtitleText)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() => _isCancelled = true);
              _fileCtrl.clearImages();
              Get.back();
            },
            child: Text('Iptal et',
                style:
                    AppTextStyles.bodySm.copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

// ── Image grid with thumbnails, remove buttons, and add buttons ───────────────
class _ImageGrid extends StatelessWidget {
  final List<XFile> images;
  final Map<int, double> uploadProgress;
  final int currentUploadIndex;
  final bool isPosting;
  final void Function(int index) onRemove;
  final VoidCallback? onAddGallery;
  final VoidCallback? onAddCamera;

  const _ImageGrid({
    required this.images,
    required this.uploadProgress,
    required this.currentUploadIndex,
    required this.isPosting,
    required this.onRemove,
    this.onAddGallery,
    this.onAddCamera,
  });

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    final thumbSize = r.scale(90).clamp(72.0, 110.0);

    return SizedBox(
      height: thumbSize + 8,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: images.length + (onAddGallery != null ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, index) {
          if (index == images.length) {
            // Add button
            return _AddImageButton(
              size: thumbSize,
              onGalleryTap: onAddGallery,
              onCameraTap: onAddCamera,
            );
          }
          return _ImageThumbnail(
            file: images[index],
            size: thumbSize,
            progress: uploadProgress[index],
            isUploading: isPosting && index == currentUploadIndex,
            isUploaded: isPosting && index < currentUploadIndex,
            onRemove: isPosting ? null : () => onRemove(index),
          );
        },
      ),
    );
  }
}

// ── Single image thumbnail with progress overlay ──────────────────────────────
class _ImageThumbnail extends StatelessWidget {
  final XFile file;
  final double size;
  final double? progress;
  final bool isUploading;
  final bool isUploaded;
  final VoidCallback? onRemove;

  const _ImageThumbnail({
    required this.file,
    required this.size,
    this.progress,
    this.isUploading = false,
    this.isUploaded = false,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Image.file(
            File(file.path),
            width: size,
            height: size,
            fit: BoxFit.cover,
          ),
        ),
        // Upload progress overlay
        if (isUploading)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.black.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Center(
                child: SizedBox(
                  width: size * 0.4,
                  height: size * 0.4,
                  child: CircularProgressIndicator(
                    value: progress != null && progress! > 0 ? progress : null,
                    strokeWidth: 3,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
          ),
        // Uploaded check mark
        if (isUploaded)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.black.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: const Center(
                child: Icon(Icons.check_circle,
                    color: AppColors.success, size: 28),
              ),
            ),
          ),
        // Remove button
        if (onRemove != null)
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: AppColors.error,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close,
                    size: 14, color: AppColors.white),
              ),
            ),
          ),
      ],
    );
  }
}

// ── Add image button ──────────────────────────────────────────────────────────
class _AddImageButton extends StatelessWidget {
  final double size;
  final VoidCallback? onGalleryTap;
  final VoidCallback? onCameraTap;

  const _AddImageButton({
    required this.size,
    this.onGalleryTap,
    this.onCameraTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showSourceOptions(context),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.inputFill,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: AppColors.borderLight,
            width: 1.5,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add_photo_alternate_outlined,
                color: AppColors.subtitleText, size: 28),
            const SizedBox(height: 4),
            Text(
              'Ekle',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.subtitleText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSourceOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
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
            Text('Fotograf Ekle', style: AppTextStyles.cardTitle),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined,
                  color: AppColors.primary),
              title: Text('Galeriden Sec', style: AppTextStyles.body),
              onTap: () {
                Navigator.pop(context);
                onGalleryTap?.call();
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined,
                  color: AppColors.primary),
              title: Text('Kamera', style: AppTextStyles.body),
              onTap: () {
                Navigator.pop(context);
                onCameraTap?.call();
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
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
        AppSnackbar.success('Paylasildi!', message: 'Gonderin yayinlandi');
      } else {
        AppSnackbar.error('Hata', message: 'Gonderi yayinlanamadi');
      }
    } catch (e) {
      AppSnackbar.error('Hata', message: 'Gonderi yayinlanamadi: $e');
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
