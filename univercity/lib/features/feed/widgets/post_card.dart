import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_animations.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_gradients.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_shadows.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/auth/controllers/auth_controller.dart';
import 'package:unipp/features/feed/controllers/feed_controller.dart';
import 'package:unipp/features/feed/models/post_model.dart';
import 'package:unipp/routes/app_routes.dart';
import 'package:unipp/shared/widgets/app_avatar.dart';
import 'package:unipp/shared/widgets/app_bottom_sheet.dart';

/// Nallagram-inspired full-bleed post card.
/// – 450px tall rounded card with CachedNetworkImage
/// – Top gradient overlay for author info
/// – Bottom frosted-glass action buttons (like / comment / bookmark)
/// – Text-only posts use inputFill background with centered content
/// – Double-tap to like with heart animation
/// – [showUniversity]: inter-university mode badge
class PostCard extends StatelessWidget {
  final Post post;
  final VoidCallback? onLike;
  final bool showUniversity;

  const PostCard({
    super.key,
    required this.post,
    this.onLike,
    this.showUniversity = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = post.mediaUrls.isNotEmpty;

    final hasCaption = hasImage &&
        post.content != null &&
        post.content!.trim().isNotEmpty;

    final card = Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: AppShadows.lg,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          child: SizedBox(
            height: 450,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // ── Base image / text background ────────────────────────
                hasImage
                    ? CachedNetworkImage(
                        imageUrl: post.mediaUrls.first,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(
                          color: AppColors.inputFill,
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primaryLight,
                              strokeWidth: 2,
                            ),
                          ),
                        ),
                        errorWidget: (_, __, ___) => Container(
                          color: AppColors.inputFill,
                          child: const Icon(Icons.broken_image,
                              color: AppColors.textTertiary, size: 40),
                        ),
                      )
                    : _TextPostBackground(post: post),

                // ── Gradient overlay (double-tap to like) ───────────────
                GestureDetector(
                  onDoubleTap: onLike,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: AppGradients.postOverlay,
                    ),
                  ),
                ),

                // ── Author info (top) ───────────────────────────────────
                Positioned(
                  top: AppSpacing.md,
                  left: AppSpacing.md,
                  right: AppSpacing.md,
                  child: _AuthorHeader(
                    post: post,
                    showUniversity: showUniversity,
                  ),
                ),

                // ── Action buttons (bottom) ─────────────────────────────
                Positioned(
                  bottom: AppSpacing.lg,
                  left: AppSpacing.xl,
                  right: AppSpacing.xl,
                  child: _ActionBar(post: post, onLike: onLike),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        card,
        if (hasCaption) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${post.authorUsername} ',
                    style: AppTextStyles.username.copyWith(fontSize: 13),
                  ),
                  TextSpan(
                    text: post.content!.trim(),
                    style: AppTextStyles.bodyMd.copyWith(
                      fontSize: 13,
                      color: AppColors.bodyText,
                    ),
                  ),
                ],
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}

// ── Text post background ─────────────────────────────────────────────────────
class _TextPostBackground extends StatelessWidget {
  final Post post;
  const _TextPostBackground({required this.post});

  static const _gradients = [
    [Color(0xFF1A1A2E), Color(0xFF16213E)],
    [Color(0xFF2D1B69), Color(0xFF11998E)],
    [Color(0xFF0F2027), Color(0xFF203A43)],
    [Color(0xFF151515), Color(0xFF4A0E0E)],
    [Color(0xFF1A2980), Color(0xFF26D0CE)],
    [Color(0xFF141E30), Color(0xFF243B55)],
  ];

  @override
  Widget build(BuildContext context) {
    final idx =
        post.id.isEmpty ? 0 : post.id.codeUnitAt(0) % _gradients.length;
    final colors = _gradients[idx];
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Text(
            post.content ?? '',
            style: AppTextStyles.bodyLg.copyWith(
              fontSize: 19,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              height: 1.5,
              letterSpacing: 0.2,
            ),
            textAlign: TextAlign.center,
            maxLines: 8,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}

// ── Author header ────────────────────────────────────────────────────────────
class _AuthorHeader extends StatelessWidget {
  final Post post;
  final bool showUniversity;
  const _AuthorHeader({required this.post, required this.showUniversity});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () =>
              Get.toNamed(AppRoutes.userProfile, arguments: post.authorUsername),
          child: AppAvatar(
            url: post.authorAvatarUrl,
            displayName: post.authorUsername,
            radius: 20,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      '@${post.authorUsername}',
                      style: AppTextStyles.username
                          .copyWith(color: AppColors.textOnDark),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (showUniversity && post.universityName != null) ...[
                    const SizedBox(width: 6),
                    _UniBadge(name: post.universityName!),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Text(
                    _formatTime(post.createdAt),
                    style: AppTextStyles.timestamp
                        .copyWith(color: AppColors.textOnDarkMuted),
                  ),
                  if (post.hasLocation && post.locationName != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    const Icon(Icons.location_on,
                        size: 12, color: AppColors.textOnDarkMuted),
                    const SizedBox(width: 2),
                    Flexible(
                      child: Text(
                        post.locationName!,
                        style: AppTextStyles.bubbleTime
                            .copyWith(color: AppColors.textOnDarkMuted),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        _MoreButton(post: post),
      ],
    );
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Az önce';
    if (diff.inMinutes < 60) return '${diff.inMinutes}dk önce';
    if (diff.inHours < 24) return '${diff.inHours}s önce';
    return '${diff.inDays}g önce';
  }
}

class _UniBadge extends StatelessWidget {
  final String name;
  const _UniBadge({required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.school, color: AppColors.textOnPrimary, size: 10),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              name,
              style: AppTextStyles.badge,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Action bar (frosted glass) ───────────────────────────────────────────────
class _ActionBar extends StatelessWidget {
  final Post post;
  final VoidCallback? onLike;
  const _ActionBar({required this.post, this.onLike});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            // Like button (frosted glass pill)
            _FrostedLikeButton(post: post, onLike: onLike),
            const SizedBox(width: AppSpacing.md),
            // Comment button — toast is triggered by comment submission, not tap
            _GlassIconButton(
              icon: FontAwesomeIcons.solidCommentDots,
              onTap: () => Get.toNamed(AppRoutes.comments, arguments: post.id),
            ),
          ],
        ),
        // Bookmark / Save
        _FrostedSaveButton(post: post),
      ],
    );
  }
}

class _FrostedLikeButton extends StatelessWidget {
  final Post post;
  final VoidCallback? onLike;
  const _FrostedLikeButton({required this.post, this.onLike});

  @override
  Widget build(BuildContext context) {
    Widget child;
    try {
      final ctrl = Get.find<FeedController>();
      // BUG #2 FIX: Use Builder to get fresh context inside Obx
      child = Obx(() {
        final current =
            ctrl.posts.firstWhereOrNull((p) => p.id == post.id) ?? post;
        return Builder(
          builder: (innerContext) => _LikePill(
            post: current,
            onTap: () {
              ctrl.toggleLike(current);
            },
          ),
        );
      });
    } catch (_) {
      child = _LikePill(post: post, onTap: onLike);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: child,
      ),
    );
  }
}

class _LikePill extends StatelessWidget {
  final Post post;
  final VoidCallback? onTap;
  const _LikePill({required this.post, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: post.isLiked ? 'Beğenildi' : 'Beğen',
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppAnimations.normal,
          curve: AppAnimations.curve,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: post.isLiked
                ? AppColors.primary
                : AppColors.glassWhite,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const FaIcon(
                FontAwesomeIcons.solidHeart,
                color: AppColors.textOnPrimary,
                size: 18,
              ),
              if (post.likeCount > 0) ...[
                const SizedBox(width: 6),
                Text(
                  '${post.likeCount}',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textOnPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _GlassIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Semantics(
          label: 'Yorum yap',
          button: true,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.glassWhite,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: FaIcon(icon, color: AppColors.textOnPrimary, size: 18),
            ),
          ),
        ),
      ),
    );
  }
}

// ── More button (3-dot menu) ──────────────────────────────────────────────────
class _MoreButton extends StatelessWidget {
  final Post post;
  const _MoreButton({required this.post});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showPostOptions(),
      child: const Icon(Icons.more_vert, color: AppColors.textOnDarkMuted,
          semanticLabel: 'Daha fazla secenek'),
    );
  }

  void _showPostOptions() {
    final isOwner = _isPostOwner();
    AppBottomSheet.show(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isOwner)
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppColors.error),
              title: Text(
                'Gonderiyi Sil',
                style: AppTextStyles.h6.copyWith(color: AppColors.error),
              ),
              onTap: () {
                Get.back();
                if (Get.isRegistered<FeedController>()) {
                  Get.find<FeedController>().deletePost(post.id);
                }
              },
            ),
          ListTile(
            leading: const Icon(Icons.share_outlined, color: AppColors.iconDefault),
            title: Text('Paylas', style: AppTextStyles.bodyMd),
            onTap: () {
              Get.back();
              // Share functionality placeholder
            },
          ),
          ListTile(
            leading: const Icon(Icons.flag_outlined, color: AppColors.iconDefault),
            title: Text('Bildir', style: AppTextStyles.bodyMd),
            onTap: () {
              Get.back();
              // Report functionality placeholder
            },
          ),
          ListTile(
            leading: const Icon(Icons.close, color: AppColors.iconDefault),
            title: Text('Vazgec', style: AppTextStyles.bodyMd),
            onTap: Get.back,
          ),
        ],
      ),
    );
  }

  bool _isPostOwner() {
    try {
      final auth = Get.find<AuthController>();
      return auth.user.value?.id == post.authorId;
    } catch (_) {
      return false;
    }
  }
}

// ── Frosted save/bookmark button ──────────────────────────────────────────────
class _FrostedSaveButton extends StatelessWidget {
  final Post post;
  const _FrostedSaveButton({required this.post});

  @override
  Widget build(BuildContext context) {
    Widget child;
    try {
      final ctrl = Get.find<FeedController>();
      child = Obx(() {
        final current =
            ctrl.posts.firstWhereOrNull((p) => p.id == post.id) ?? post;
        return Semantics(
          label: current.isSaved ? 'Kaydedildi' : 'Kaydet',
          button: true,
          child: GestureDetector(
            onTap: () => ctrl.toggleSave(current),
            child: FaIcon(
              current.isSaved
                  ? FontAwesomeIcons.solidBookmark
                  : FontAwesomeIcons.bookmark,
              color: AppColors.textOnPrimary,
              size: 20,
            ),
          ),
        );
      });
    } catch (_) {
      child = Semantics(
        label: 'Kaydet',
        button: true,
        child: FaIcon(
          post.isSaved
              ? FontAwesomeIcons.solidBookmark
              : FontAwesomeIcons.bookmark,
          color: AppColors.textOnPrimary,
          size: 20,
        ),
      );
    }
    return child;
  }
}
