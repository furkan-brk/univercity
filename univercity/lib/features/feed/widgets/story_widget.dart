import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_shadows.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/story/screens/story_screen.dart';

/// Nallagram-inspired story ring widget.
/// – 64x64 rounded-square ring with gradient border
/// – Unviewed: vibrant pink→orange gradient with glow shadow
/// – Viewed: neutral grey gradient, no shadow
/// – Fallback avatar with initial letter
class StoryWid extends StatelessWidget {
  final String authorId;
  final String username;
  final String? avatarUrl;
  final bool isViewed;
  final int authorIndex;

  const StoryWid({
    super.key,
    required this.authorId,
    required this.username,
    this.avatarUrl,
    this.isViewed = false,
    this.authorIndex = 0,
  });

  List<Color> get _ringGradient =>
      isViewed ? AppColors.storyViewed : AppColors.storyUnviewed;

  List<BoxShadow> get _shadow => isViewed
      ? AppShadows.none
      : AppShadows.storyGlow(AppColors.storyUnviewed[0]);

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    final ringSize = r.scale(64);
    return GestureDetector(
      onTap: () => Get.to(() => const StoryPageView(), arguments: authorIndex),
      child: SizedBox(
        width: r.scale(68),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Ring container ────────────────────────────────────────────
            Container(
              width: ringSize,
              height: ringSize,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.avatar),
                boxShadow: _shadow,
                gradient: LinearGradient(
                  colors: _ringGradient,
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(2.5),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(AppRadius.avatar),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(1.5),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.avatar),
                      child: _isValidHttpUrl(avatarUrl)
                          ? Image.network(
                              avatarUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  _AvatarFallback(name: username),
                            )
                          : _AvatarFallback(name: username),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            // ── Username label ───────────────────────────────────────────
            Text(
              username,
              style: AppTextStyles.storyLabel,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  bool _isValidHttpUrl(String? value) {
    if (value == null || value.trim().isEmpty) return false;
    final uri = Uri.tryParse(value.trim());
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }
}

class _AvatarFallback extends StatelessWidget {
  final String name;
  const _AvatarFallback({required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.shimmerBase,
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : '?',
          style: AppTextStyles.countBold.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
