import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:unipp/core/api/upload_service.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/blog/controllers/blog_controller.dart';
import 'package:unipp/features/blog/models/blog_model.dart';
import 'package:unipp/shared/widgets/app_snackbar.dart';

/// Blog editor screen with cover image, title, category, tags, and rich body text.
/// Connected to [BlogController] for real API submission.
class BlogEditorScreen extends StatefulWidget {
  const BlogEditorScreen({super.key});

  @override
  State<BlogEditorScreen> createState() => _BlogEditorScreenState();
}

class _BlogEditorScreenState extends State<BlogEditorScreen> {
  final _titleCtrl = TextEditingController();
  final _subtitleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  final _tagsCtrl = TextEditingController();
  final _titleFocus = FocusNode();
  final _bodyFocus = FocusNode();

  File? _coverImage;
  String _selectedCategory = blogCategories[1].name; // Default: Yazilim
  bool _isPublishing = false;
  String _scope = 'in_university';

  @override
  void dispose() {
    _titleCtrl.dispose();
    _subtitleCtrl.dispose();
    _bodyCtrl.dispose();
    _tagsCtrl.dispose();
    _titleFocus.dispose();
    _bodyFocus.dispose();
    super.dispose();
  }

  Future<void> _pickCoverImage() async {
    final picker = ImagePicker();
    final xFile =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (xFile != null) {
      setState(() => _coverImage = File(xFile.path));
    }
  }

  BlogCategory get _currentCategory {
    return blogCategories.firstWhere(
      (c) => c.name == _selectedCategory,
      orElse: () => blogCategories[1],
    );
  }

  List<String> _parseTags() {
    final raw = _tagsCtrl.text.trim();
    if (raw.isEmpty) return [];
    return raw
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();
  }

  Future<void> _publish() async {
    final title = _titleCtrl.text.trim();
    final body = _bodyCtrl.text.trim();

    if (title.isEmpty) {
      AppSnackbar.warning('Uyari', message: 'Baslik girmelisiniz');
      _titleFocus.requestFocus();
      return;
    }
    if (body.isEmpty || body.length < 50) {
      AppSnackbar.warning('Uyari',
          message: 'Icerik en az 50 karakter olmalidir');
      _bodyFocus.requestFocus();
      return;
    }

    setState(() => _isPublishing = true);

    try {
      // Upload cover image if selected
      String? coverUrl;
      if (_coverImage != null) {
        final uploadService = Get.find<UploadService>();
        coverUrl = await uploadService.uploadBlogCover(_coverImage!.path);
      }

      // Submit via BlogController
      final blogController = Get.find<BlogController>();
      final blog = await blogController.createBlog(
        title: title,
        content: body,
        summary: _subtitleCtrl.text.trim().isNotEmpty
            ? _subtitleCtrl.text.trim()
            : null,
        category: _selectedCategory,
        tags: _parseTags(),
        coverImageUrl: coverUrl,
      );

      if (blog != null) {
        Get.back();
        AppSnackbar.success('Yayinlandi!',
            message: 'Blog yaziniz basariyla yayinlandi');
      } else {
        // Controller already set errorMessage
        AppSnackbar.error('Hata',
            message: blogController.errorMessage.value ?? 'Blog yayinlanamadi');
      }
    } catch (e) {
      AppSnackbar.error('Hata', message: 'Blog yayinlanamadi: $e');
    } finally {
      if (mounted) setState(() => _isPublishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: AppColors.cardBg,
      appBar: AppBar(
        backgroundColor: AppColors.cardBg,
        elevation: 0,
        foregroundColor: AppColors.darkText,
        title: Text(
          'Blog Yaz',
          style: AppTextStyles.h4,
        ),
        actions: [
          // Preview word count
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                '${_bodyCtrl.text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length} kelime',
                style: AppTextStyles.meta.copyWith(
                  color: AppColors.subtitleText,
                ),
              ),
            ),
          ),
          // Publish button
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: _isPublishing
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : TextButton(
                    onPressed: _publish,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: _currentCategory.color,
                        borderRadius: BorderRadius.circular(AppRadius.chip),
                      ),
                      child: Text(
                        'Yayinla',
                        style: AppTextStyles.chipLabel.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: bottomInset + 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // -- Cover image --
            GestureDetector(
              onTap: _pickCoverImage,
              child: Builder(builder: (context) {
                final r = AppResponsive.of(context);
                return _coverImage != null
                    ? Stack(
                        children: [
                          Image.file(
                            _coverImage!,
                            width: double.infinity,
                            height: r.scale(200),
                            fit: BoxFit.cover,
                          ),
                          // Overlay gradient
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    AppColors.black.withValues(alpha: 0.3),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          // Change image button
                          Positioned(
                            bottom: 12,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color:
                                    AppColors.black.withValues(alpha: 0.54),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.chip),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.edit,
                                      color: AppColors.white, size: 14),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Degistir',
                                    style: AppTextStyles.meta.copyWith(
                                      color: AppColors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      )
                    : Container(
                        width: double.infinity,
                        height: r.scale(160),
                        color: AppColors.inputFill,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.add_photo_alternate_outlined,
                                size: 40, color: AppColors.hintText),
                            const SizedBox(height: 8),
                            Text(
                              'Kapak gorseli ekle',
                              style: AppTextStyles.bodyMd.copyWith(
                                color: AppColors.subtitleText,
                              ),
                            ),
                          ],
                        ),
                      );
              }),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // -- Category selector --
                  SizedBox(
                    height: 36,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: blogCategories.length - 1, // Skip 'Tumu'
                      itemBuilder: (_, i) {
                        final cat =
                            blogCategories[i + 1]; // Skip first (Tumu)
                        final isSelected = cat.name == _selectedCategory;
                        return GestureDetector(
                          onTap: () =>
                              setState(() => _selectedCategory = cat.name),
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? cat.color
                                  : AppColors.inputFill,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.chip),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  cat.icon,
                                  size: 14,
                                  color: isSelected
                                      ? AppColors.white
                                      : AppColors.iconDefault,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  cat.name,
                                  style: AppTextStyles.meta.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: isSelected
                                        ? AppColors.white
                                        : AppColors.iconDefault,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  // -- Title --
                  TextField(
                    controller: _titleCtrl,
                    focusNode: _titleFocus,
                    maxLines: 2,
                    maxLength: 100,
                    textCapitalization: TextCapitalization.sentences,
                    style: AppTextStyles.h2.copyWith(
                      height: 1.3,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Baslik...',
                      hintStyle: AppTextStyles.h2.copyWith(
                        color: AppColors.iconLight,
                        height: 1.3,
                      ),
                      border: InputBorder.none,
                      counterText: '',
                    ),
                  ),

                  // -- Subtitle --
                  TextField(
                    controller: _subtitleCtrl,
                    maxLines: 1,
                    maxLength: 150,
                    style: AppTextStyles.bodyLg.copyWith(
                      color: AppColors.iconDefault,
                      height: 1.4,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Alt baslik (istege bagli)...',
                      hintStyle: AppTextStyles.bodyLg.copyWith(
                        color: AppColors.iconLight,
                      ),
                      border: InputBorder.none,
                      counterText: '',
                    ),
                  ),

                  const Divider(color: AppColors.cardBorder),

                  // -- Tags input --
                  TextField(
                    controller: _tagsCtrl,
                    maxLines: 1,
                    style: AppTextStyles.bodySm.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Etiketler (virgul ile ayirin: flutter, dart, ui)',
                      hintStyle: AppTextStyles.bodySm.copyWith(
                        color: AppColors.iconLight,
                      ),
                      border: InputBorder.none,
                      prefixIcon: const Icon(
                        Icons.tag,
                        size: 18,
                        color: AppColors.subtitleText,
                      ),
                      prefixIconConstraints:
                          const BoxConstraints(minWidth: 32, minHeight: 0),
                    ),
                  ),

                  const Divider(color: AppColors.cardBorder),
                  const SizedBox(height: 8),

                  // -- Scope selector --
                  Row(
                    children: [
                      const Icon(Icons.public,
                          size: 16, color: AppColors.subtitleText),
                      const SizedBox(width: 8),
                      DropdownButton<String>(
                        value: _scope,
                        underline: const SizedBox.shrink(),
                        style: AppTextStyles.bodySm.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'in_university',
                            child: Text('Universitemde'),
                          ),
                          DropdownMenuItem(
                            value: 'between',
                            child: Text('Herkese'),
                          ),
                        ],
                        onChanged: (v) => setState(() => _scope = v!),
                      ),
                      const Spacer(),
                      // Estimated read time
                      Text(
                        '~${_estimateReadTime()} dk okuma',
                        style: AppTextStyles.meta.copyWith(
                          color: AppColors.hintText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // -- Body text --
                  TextField(
                    controller: _bodyCtrl,
                    focusNode: _bodyFocus,
                    maxLines: null,
                    minLines: 15,
                    textCapitalization: TextCapitalization.sentences,
                    onChanged: (_) => setState(() {}),
                    style: AppTextStyles.bodyLg.copyWith(
                      height: 1.7,
                    ),
                    decoration: InputDecoration(
                      hintText:
                          'Hikayeni anlat...\n\nIpucu: Bos satirlar paragraf ayirici olarak kullanilir.',
                      hintStyle: AppTextStyles.bodyLg.copyWith(
                        color: AppColors.iconLight,
                        height: 1.7,
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      // -- Bottom toolbar --
      bottomNavigationBar: Container(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 8,
          bottom: MediaQuery.of(context).padding.bottom + 8,
        ),
        decoration: const BoxDecoration(
          color: AppColors.cardBg,
          border: Border(top: BorderSide(color: AppColors.cardBorder)),
        ),
        child: Row(
          children: [
            // Add image inline (future feature)
            _ToolbarButton(
              icon: Icons.image_outlined,
              onTap: _pickCoverImage,
              tooltip: 'Gorsel ekle',
            ),
            const SizedBox(width: 12),
            _ToolbarButton(
              icon: Icons.format_bold,
              onTap: () => _insertFormatting('**', '**'),
              tooltip: 'Kalin',
            ),
            const SizedBox(width: 12),
            _ToolbarButton(
              icon: Icons.format_italic,
              onTap: () => _insertFormatting('_', '_'),
              tooltip: 'Italik',
            ),
            const SizedBox(width: 12),
            _ToolbarButton(
              icon: Icons.format_list_bulleted,
              onTap: () => _insertAtLineStart('- '),
              tooltip: 'Liste',
            ),
            const SizedBox(width: 12),
            _ToolbarButton(
              icon: Icons.title,
              onTap: () => _insertAtLineStart('## '),
              tooltip: 'Baslik',
            ),
            const Spacer(),
            // Character count
            Text(
              '${_bodyCtrl.text.length}',
              style: AppTextStyles.meta.copyWith(
                color: AppColors.hintText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _estimateReadTime() {
    final words = _bodyCtrl.text
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;
    return (words / 200).ceil().clamp(1, 60);
  }

  void _insertFormatting(String prefix, String suffix) {
    final text = _bodyCtrl.text;
    final selection = _bodyCtrl.selection;
    if (!selection.isValid) return;

    final selectedText = text.substring(selection.start, selection.end);
    final newText = '$prefix$selectedText$suffix';
    _bodyCtrl.text =
        text.replaceRange(selection.start, selection.end, newText);
    _bodyCtrl.selection = TextSelection.collapsed(
      offset: selection.start + prefix.length + selectedText.length,
    );
  }

  void _insertAtLineStart(String prefix) {
    final text = _bodyCtrl.text;
    final cursorPos = _bodyCtrl.selection.baseOffset;
    if (cursorPos < 0) return;

    // Find start of current line
    int lineStart = cursorPos;
    while (lineStart > 0 && text[lineStart - 1] != '\n') {
      lineStart--;
    }

    _bodyCtrl.text =
        text.substring(0, lineStart) + prefix + text.substring(lineStart);
    _bodyCtrl.selection = TextSelection.collapsed(
      offset: cursorPos + prefix.length,
    );
  }
}

// -- Toolbar icon button --
class _ToolbarButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  const _ToolbarButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Builder(builder: (context) {
          final r = AppResponsive.of(context);
          return Container(
            width: r.scale(36),
            height: r.scale(36),
            decoration: BoxDecoration(
              color: AppColors.inputFill,
              borderRadius: BorderRadius.circular(AppRadius.xs),
            ),
            child:
                Icon(icon, size: r.scale(18), color: AppColors.iconDefault),
          );
        }),
      ),
    );
  }
}
