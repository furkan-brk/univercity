import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:unipp/core/api/upload_service.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/gamification/widgets/point_toast_widget.dart';
import 'package:unipp/shared/widgets/app_snackbar.dart';
import 'package:unipp/features/story/controllers/story_controller.dart';
import 'package:unipp/routes/app_routes.dart';

/// Full-screen story creation with camera/gallery picker, text overlay,
/// and color/font controls inspired by Nallagram story composer.
class CreateStoryScreen extends StatefulWidget {
  const CreateStoryScreen({super.key});

  @override
  State<CreateStoryScreen> createState() => _CreateStoryScreenState();
}

class _CreateStoryScreenState extends State<CreateStoryScreen> {
  File? _imageFile;
  final _textCtrl = TextEditingController();
  bool _showTextInput = false;
  bool _isUploading = false;
  double _uploadProgress = 0;
  Color _textColor = AppColors.white;
  double _textFontSize = 24;
  Offset _textOffset = const Offset(0.5, 0.5); // Normalized position
  int _selectedColorIndex = 0;
  int _selectedBgIndex = 0;

  static const _textColors = [
    AppColors.white,
    AppColors.black,
    Color(0xFFF44336), // red
    Color(0xFFFFEB3B), // yellow
    Color(0xFF4CAF50), // green
    Color(0xFF2196F3), // blue
    Color(0xFF9C27B0), // purple
    Color(0xFFE91E63), // pink
    Color(0xFFFF9800), // orange
    Color(0xFF00BCD4), // cyan
  ];

  static const _bgGradients = <List<Color>>[
    [Color(0xFF833AB4), Color(0xFFFD1D1D), Color(0xFFFCB045)], // Instagram
    [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)], // Dark blue
    [Color(0xFFee9ca7), Color(0xFFffdde1)], // Pink pastel
    [Color(0xFF2193b0), Color(0xFF6dd5ed)], // Teal
    [Color(0xFF11998e), Color(0xFF38ef7d)], // Green
    [Color(0xFFfc5c7d), Color(0xFF6a82fb)], // Purple pink
    [Color(0xFF000000), Color(0xFF434343)], // Dark
  ];

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final xFile = await picker.pickImage(source: source, imageQuality: 85);
    if (xFile != null) {
      setState(() => _imageFile = File(xFile.path));
    }
  }

  Future<void> _publish() async {
    if (_imageFile == null && _textCtrl.text.trim().isEmpty) {
      AppSnackbar.warning('Uyari', message: 'Bir gorsel sec veya metin yaz');
      return;
    }

    setState(() {
      _isUploading = true;
      _uploadProgress = 0;
    });

    try {
      String? mediaUrl;

      if (_imageFile != null) {
        final uploadService = Get.find<UploadService>();
        mediaUrl = await uploadService.uploadStoryMedia(
          _imageFile!.path,
          onProgress: (progress) {
            if (mounted) {
              setState(() => _uploadProgress = progress);
            }
          },
        );
      } else {
        // Text-only story: store encoded text directly in media_url.
        // Story viewer decodes this payload and renders it on gradient background.
        final textPayload = _textCtrl.text.trim();
        final safeText =
            textPayload.isEmpty ? 'Metin hikayesi' : textPayload;
        mediaUrl = Uri.encodeComponent(safeText);
      }

      if (mediaUrl != null) {
        final storyCtrl = Get.find<StoryController>();
        await storyCtrl.createStory(
          mediaUrl: mediaUrl,
          type: _imageFile != null ? 'image' : 'text',
        );
        await storyCtrl.fetchStories();
        // Gamification: hikaye paylasimi puan odulu
        if (mounted) {
          PointToastWidget.show(
            context,
            label: '+8 puan',
            icon: Icons.auto_stories_rounded,
            color: const Color(0xFFA78BFA), // mor -- story temasi
          );
        }
        await Future.delayed(const Duration(milliseconds: 450));
        if (Get.currentRoute != Routes.nav) {
          await Get.offAllNamed(Routes.nav);
        }
      } else {
        AppSnackbar.error('Hata', message: 'Dosya yuklenemedi');
      }
    } catch (e) {
      AppSnackbar.error('Hata', message: 'Hikaye paylasilamadi: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
          _uploadProgress = 0;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── Background ──────────────────────────────────────────────
          if (_imageFile != null)
            Image.file(_imageFile!, fit: BoxFit.cover)
          else
            _TextStoryBackground(
              gradientColors: _bgGradients[_selectedBgIndex],
            ),

          // ── Text overlay (draggable) ────────────────────────────────
          if (_textCtrl.text.isNotEmpty && !_showTextInput)
            Positioned(
              left: _textOffset.dx *
                  (MediaQuery.of(context).size.width - 200),
              top: _textOffset.dy *
                  (MediaQuery.of(context).size.height - 100),
              child: GestureDetector(
                onPanUpdate: (details) {
                  setState(() {
                    final screenW = MediaQuery.of(context).size.width - 200;
                    final screenH = MediaQuery.of(context).size.height - 100;
                    _textOffset = Offset(
                      (_textOffset.dx + details.delta.dx / screenW)
                          .clamp(0.0, 1.0),
                      (_textOffset.dy + details.delta.dy / screenH)
                          .clamp(0.0, 1.0),
                    );
                  });
                },
                onTap: () => setState(() => _showTextInput = true),
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.8,
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.black.withValues(alpha: 0.26),
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                  ),
                  child: Text(
                    _textCtrl.text,
                    style: TextStyle(
                      color: _textColor,
                      fontSize: _textFontSize,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Metropolis',
                      shadows: [
                        Shadow(
                          offset: const Offset(1, 1),
                          blurRadius: 4,
                          color: AppColors.black.withValues(alpha: 0.54),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),

          // ── Text input overlay ──────────────────────────────────────
          if (_showTextInput)
            Container(
              color: AppColors.black.withValues(alpha: 0.54),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: _textCtrl,
                        autofocus: true,
                        textAlign: TextAlign.center,
                        maxLines: 5,
                        minLines: 1,
                        maxLength: 200,
                        style: TextStyle(
                          color: _textColor,
                          fontSize: _textFontSize,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Metropolis',
                        ),
                        decoration: InputDecoration(
                          hintText: 'Metin yaz...',
                          hintStyle: TextStyle(
                            color: _textColor.withValues(alpha: 0.5),
                            fontSize: _textFontSize,
                          ),
                          border: InputBorder.none,
                          counterStyle:
                              TextStyle(color: AppColors.white.withValues(alpha: 0.54)),
                        ),
                        onSubmitted: (_) =>
                            setState(() => _showTextInput = false),
                      ),
                      const SizedBox(height: 16),
                      // Color picker strip
                      SizedBox(
                        height: 32,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _textColors.length,
                          itemBuilder: (_, i) {
                            final isSelected = i == _selectedColorIndex;
                            return GestureDetector(
                              onTap: () => setState(() {
                                _selectedColorIndex = i;
                                _textColor = _textColors[i];
                              }),
                              child: Container(
                                width: 28,
                                height: 28,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                decoration: BoxDecoration(
                                  color: _textColors[i],
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.white
                                        : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Font size slider
                      Row(
                        children: [
                          Icon(Icons.text_fields,
                              color: AppColors.white.withValues(alpha: 0.54), size: 18),
                          Expanded(
                            child: Slider(
                              value: _textFontSize,
                              min: 14,
                              max: 48,
                              activeColor: AppColors.white,
                              inactiveColor: AppColors.white.withValues(alpha: 0.24),
                              onChanged: (v) =>
                                  setState(() => _textFontSize = v),
                            ),
                          ),
                          const Icon(Icons.text_fields,
                              color: AppColors.white, size: 28),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () =>
                            setState(() => _showTextInput = false),
                        child: Text(
                          'Tamam',
                          style: AppTextStyles.h5.copyWith(
                            color: AppColors.textOnDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // ── Top bar ─────────────────────────────────────────────────
          if (!_showTextInput && !_isUploading)
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              left: 8,
              right: 8,
              child: Row(
                children: [
                  // Close
                  _CircleButton(
                    icon: Icons.close,
                    onTap: () => Get.back(),
                  ),
                  const Spacer(),
                  // Text toggle
                  _CircleButton(
                    icon: Icons.text_fields,
                    onTap: () => setState(() => _showTextInput = true),
                  ),
                ],
              ),
            ),

          // ── Bottom controls ─────────────────────────────────────────
          if (!_showTextInput && !_isUploading)
            Positioned(
              bottom: MediaQuery.of(context).padding.bottom + 12,
              left: 12,
              right: 12,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Background gradient selector (only when no image)
                  if (_imageFile == null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      height: 40,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _bgGradients.length,
                        itemBuilder: (_, i) {
                          final isSelected = i == _selectedBgIndex;
                          return GestureDetector(
                            onTap: () =>
                                setState(() => _selectedBgIndex = i),
                            child: Container(
                              width: 36,
                              height: 36,
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 4),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: _bgGradients[i],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.white
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                  // Action row
                  Row(
                    children: [
                      // Gallery
                      _ActionChip(
                        icon: Icons.photo_library_outlined,
                        label: 'Galeri',
                        onTap: () => _pickImage(ImageSource.gallery),
                      ),
                      const SizedBox(width: 8),
                      // Camera
                      _ActionChip(
                        icon: Icons.camera_alt_outlined,
                        label: 'Kamera',
                        onTap: () => _pickImage(ImageSource.camera),
                      ),
                      const Spacer(),
                      // Publish button
                      GestureDetector(
                        onTap: _publish,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 12),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF833AB4),
                                Color(0xFFFD1D1D),
                                Color(0xFFFCB045),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.send,
                                  color: AppColors.textOnDark, size: 18),
                              const SizedBox(width: 6),
                              Text(
                                'Paylas',
                                style: AppTextStyles.buttonLabel.copyWith(
                                  color: AppColors.textOnDark,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          // ── Full-screen upload progress overlay ──────────────────────
          if (_isUploading)
            Positioned.fill(
              child: Container(
                color: AppColors.black.withValues(alpha: 0.7),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 80,
                        height: 80,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 80,
                              height: 80,
                              child: CircularProgressIndicator(
                                value: _uploadProgress > 0
                                    ? _uploadProgress
                                    : null,
                                strokeWidth: 4,
                                color: AppColors.white,
                                backgroundColor:
                                    AppColors.white.withValues(alpha: 0.2),
                              ),
                            ),
                            Text(
                              _uploadProgress > 0
                                  ? '${(_uploadProgress * 100).toInt()}%'
                                  : '',
                              style: AppTextStyles.h5.copyWith(
                                color: AppColors.textOnDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Hikaye yukleniyor...',
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.textOnDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Lutfen bekleyin',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textOnDarkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Gradient background for text-only stories ─────────────────────────────────
class _TextStoryBackground extends StatelessWidget {
  final List<Color> gradientColors;
  const _TextStoryBackground({required this.gradientColors});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
  }
}

// ── Small circular icon button ────────────────────────────────────────────────
class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: r.scale(40),
        height: r.scale(40),
        decoration: BoxDecoration(
          color: AppColors.black.withValues(alpha: 0.38),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.textOnDark, size: 22),
      ),
    );
  }
}

// ── Action chip (gallery/camera) ──────────────────────────────────────────────
class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.black.withValues(alpha: 0.38),
          borderRadius: BorderRadius.circular(AppRadius.chip),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.textOnDark, size: 18),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTextStyles.chipLabel.copyWith(
                color: AppColors.textOnDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
