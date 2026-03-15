import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_gradients.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/feed/widgets/post_card.dart';
import 'package:unipp/features/profile/controllers/profile_controller.dart';
import 'package:unipp/shared/widgets/app_avatar.dart';
import 'package:unipp/shared/widgets/app_empty_state.dart';
import 'package:unipp/shared/widgets/app_loading_indicator.dart';
import 'package:unipp/shared/widgets/app_university_badge.dart';

/// Nallagram-inspired cinematic user profile.
/// – expandedHeight: 200 SliverAppBar with dark gradient overlay
/// – Avatar with pink→orange gradient ring (story_widget.dart pattern)
/// – Follow button: pink→redAccent→orange gradient pill
/// – Stats in subtle card containers
/// – University badge with AppColors.universityAccent
/// – HapticFeedback.lightImpact() on follow toggle
class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  late final String _username;

  @override
  void initState() {
    super.initState();
    _username = Get.arguments as String? ?? '';
    Get.find<ProfileController>().loadUserProfile(_username);
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProfileController>();

    return Scaffold(
      backgroundColor: AppColors.cardBg,
      body: Obx(() {
        if (controller.viewedUserLoading.value) {
          return const AppLoadingIndicator();
        }
        final user = controller.viewedUser.value;
        if (user == null) {
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                backgroundColor: AppColors.cardBg,
                foregroundColor: AppColors.darkText,
                title: Text('@$_username'),
                elevation: 0,
              ),
              const SliverFillRemaining(
                child: AppEmptyState(
                  icon: Icons.person_off,
                  title: 'Kullanıcı bulunamadı',
                ),
              ),
            ],
          );
        }

        return CustomScrollView(
          slivers: [
            // ── Cinematic SliverAppBar ───────────────────────────────
            SliverAppBar(
              expandedHeight: AppResponsive.of(context).scale(200),
              pinned: true,
              backgroundColor: AppColors.secondary,
              foregroundColor: AppColors.textOnDark,
              title: Text(
                '@$_username',
                style: AppTextStyles.h5.copyWith(color: AppColors.textOnDark),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Dark gradient background
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.secondary,
                            AppColors.secondaryLight,
                            AppColors.accent,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                    // Top dark overlay
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.black.withValues(alpha: 0.55),
                            AppColors.black.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                    // Centred avatar with gradient ring
                    Center(
                      child: _GradientRingAvatar(
                        radius: AppResponsive.of(context).profileAvatarRadius,
                        avatarUrl: user.avatarUrl,
                        displayName: user.displayName,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Profile info ─────────────────────────────────────────
            SliverToBoxAdapter(
              child: Container(
                color: AppColors.cardBg,
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, 0),
                child: Column(
                  children: [
                    Text(
                      user.displayName,
                      style: AppTextStyles.h3.copyWith(
                          fontWeight: FontWeight.w800),
                    ),
                    AppSpacing.vXxs,
                    Text(
                      '@${user.username}',
                      style: AppTextStyles.bodySm.copyWith(
                          color: AppColors.subtitleText),
                    ),
                    if (user.bio != null && user.bio!.isNotEmpty) ...[
                      AppSpacing.vSm,
                      Text(
                        user.bio!,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodySm.copyWith(
                          color: AppColors.iconDefault,
                        ),
                      ),
                    ],
                    if (user.universityName != null) ...[
                      AppSpacing.vMd,
                      AppUniversityBadge(
                        name: user.universityName!,
                        size: AppUniversityBadgeSize.large,
                      ),
                    ],
                    AppSpacing.vXl,
                    // Stats row — subtle card containers
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _StatCard(
                            label: 'Takipçi',
                            value: '${user.followers}'),
                        _StatCard(
                            label: 'Takip',
                            value: '${user.following}'),
                        _StatCard(
                            label: 'Post',
                            value:
                                '${controller.viewedUserPosts.length}'),
                      ],
                    ),
                    AppSpacing.vLg,
                    // Follow button — gradient pill
                    Obx(() => SizedBox(
                          width: double.infinity,
                          height: AppResponsive.of(context).scale(48),
                          child: GestureDetector(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              controller.toggleFollow(user.id);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              decoration: BoxDecoration(
                                gradient: controller.isFollowing.value
                                    ? LinearGradient(
                                        colors: [
                                          AppColors.disabledBg,
                                          AppColors.iconLight,
                                        ],
                                      )
                                    : const LinearGradient(
                                        colors:
                                            AppColors.instagramGradient,
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                      ),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.lg),
                                boxShadow: controller.isFollowing.value
                                    ? []
                                    : [
                                        BoxShadow(
                                          color: AppColors.primary
                                              .withValues(alpha: 0.35),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                              ),
                              child: Center(
                                child: Text(
                                  controller.isFollowing.value
                                      ? 'Takip Ediliyor'
                                      : 'Takip Et',
                                  style: AppTextStyles.buttonLabel
                                      .copyWith(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                    color: controller.isFollowing.value
                                        ? AppColors.bodyText
                                        : AppColors.textOnPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        )),
                    AppSpacing.vLg,
                    const Divider(height: 1),
                  ],
                ),
              ),
            ),

            // ── Posts ────────────────────────────────────────────────
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) =>
                    PostCard(post: controller.viewedUserPosts[index]),
                childCount: controller.viewedUserPosts.length,
              ),
            ),
          ],
        );
      }),
    );
  }
}

// ── Gradient ring avatar (story_widget.dart pattern) ─────────────────────────
class _GradientRingAvatar extends StatelessWidget {
  final double radius;
  final String? avatarUrl;
  final String displayName;

  const _GradientRingAvatar({
    required this.radius,
    this.avatarUrl,
    required this.displayName,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: radius * 2 + 8,
      height: radius * 2 + 8,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius + 5),
        gradient: AppGradients.storyUnviewed,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            spreadRadius: 2,
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      padding: const EdgeInsets.all(3),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(radius + 2),
        ),
        padding: const EdgeInsets.all(2),
        child: AppAvatar(
          radius: radius,
          url: avatarUrl,
          displayName: displayName,
        ),
      ),
    );
  }
}

// ── Stat card ─────────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: r.scale(18), vertical: r.scale(10)),
      decoration: BoxDecoration(
        color: AppColors.sectionBg,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          Text(value, style: AppTextStyles.countBold),
          AppSpacing.vXxs,
          Text(label, style: AppTextStyles.countLabel),
        ],
      ),
    );
  }
}
