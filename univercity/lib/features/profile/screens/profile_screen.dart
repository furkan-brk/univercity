import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/auth/controllers/auth_controller.dart';
import 'package:unipp/features/feed/widgets/post_card.dart';
import 'package:unipp/features/gamification/controllers/gamification_controller.dart';
import 'package:unipp/features/gamification/widgets/badge_showcase_widget.dart';
import 'package:unipp/features/gamification/widgets/level_badge_widget.dart';
import 'package:unipp/features/gamification/widgets/level_ring_avatar.dart';
import 'package:unipp/features/gamification/widgets/points_card_widget.dart';
import 'package:unipp/features/profile/controllers/profile_controller.dart';
import 'package:unipp/routes/app_routes.dart';
import 'package:unipp/shared/widgets/app_empty_state.dart';

class Profile extends StatelessWidget {
  const Profile({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final profileController = Get.find<ProfileController>();
    final gamificationController = Get.find<GamificationController>();

    final r = AppResponsive.of(context);
    return Obx(() {
      final user = authController.user.value;
      return Scaffold(
        backgroundColor: AppColors.surfaceElevated,
        body: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            await profileController.refreshMyProfile();
            await profileController.loadMyPosts(refresh: true);
            await gamificationController.fetchPoints();
          },
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    const SizedBox(height: AppSpacing.xxl),

                    // ── Avatar with level ring ──────────────────────────
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Obx(() {
                          final pts = gamificationController.points.value;
                          return LevelRingAvatar(
                            imageUrl: user?.avatarUrl,
                            displayName: user?.displayName ?? '?',
                            level: pts?.level ?? 'newcomer',
                            radius: r.profileAvatarRadius,
                            glowEnabled: true,
                          );
                        }),
                        Semantics(
                          label: 'Profili düzenle',
                          button: true,
                          child: GestureDetector(
                            onTap: () => Get.toNamed(AppRoutes.editProfile),
                            child: Container(
                              width: r.scale(28),
                              height: r.scale(28),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: AppColors.surfaceElevated, width: 2),
                              ),
                              child: const Icon(Icons.edit,
                                  size: 12, color: AppColors.textOnPrimary,
                                  semanticLabel: 'Profili düzenle'),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // ── Display name ────────────────────────────────────
                    Text(
                      user?.displayName ?? 'Kullanıcı',
                      style: AppTextStyles.h4,
                    ),
                    const SizedBox(height: AppSpacing.xs),

                    // ── Level badge ─────────────────────────────────────
                    Obx(() {
                      final pts = gamificationController.points.value;
                      if (pts == null) return const SizedBox.shrink();
                      return LevelBadgeWidget(userPoints: pts, compact: true);
                    }),
                    const SizedBox(height: AppSpacing.xs),

                    // ── Username ────────────────────────────────────────
                    Text(
                      '@${user?.username ?? ''}',
                      style: AppTextStyles.meta,
                    ),

                    // ── Bio ─────────────────────────────────────────────
                    if ((user?.bio ?? '').isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: r.wp(8)),
                        child: Text(
                          user?.bio ?? '',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodySm.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],

                    // ── University ──────────────────────────────────────
                    if ((user?.universityName ?? '').isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.school,
                              size: 14, color: AppColors.accent),
                          const SizedBox(width: AppSpacing.xs),
                          Flexible(
                            child: Text(
                              user?.universityName ?? '',
                              style: AppTextStyles.bodySm
                                  .copyWith(color: AppColors.accent),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xl),

                    // ── Stats row with dividers ─────────────────────────
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xxl),
                      child: IntrinsicHeight(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _Stat(
                                label: 'Takipçi',
                                value: '${user?.followers ?? 0}'),
                            Container(
                              width: 1,
                              height: 28,
                              color: AppColors.borderLight,
                            ),
                            _Stat(
                                label: 'Takip',
                                value: '${user?.following ?? 0}'),
                            Container(
                              width: 1,
                              height: 28,
                              color: AppColors.borderLight,
                            ),
                            _Stat(
                                label: 'Post',
                                value:
                                    '${profileController.myPosts.length}'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // ── Points card ─────────────────────────────────────
                    Obx(() {
                      final pts = gamificationController.points.value;
                      if (pts == null) return const SizedBox.shrink();
                      return PointsCardWidget(userPoints: pts);
                    }),
                    const SizedBox(height: AppSpacing.lg),

                    // ── Badge showcase ──────────────────────────────────
                    const BadgeShowcaseWidget(),
                    const SizedBox(height: AppSpacing.lg),

                    // ── Edit profile button ─────────────────────────────
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xxl),
                      child: OutlinedButton(
                        onPressed: () => Get.toNamed(AppRoutes.editProfile),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(40),
                          side: const BorderSide(color: AppColors.borderLight),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppRadius.button),
                          ),
                        ),
                        child: Text(
                          'Profili Düzenle',
                          style: AppTextStyles.buttonLabel.copyWith(
                            color: AppColors.darkText,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const Divider(height: 1, color: AppColors.borderLight),
                  ],
                ),
              ),

              // ── Posts ─────────────────────────────────────────────────
              Obx(() {
                if (profileController.myPostsLoading.value) {
                  return const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.xxxl),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  );
                }
                if (profileController.myPosts.isEmpty) {
                  return const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.xxxl),
                      child: AppEmptyState(
                        icon: Icons.article_outlined,
                        title: 'Henüz gönderi yok',
                      ),
                    ),
                  );
                }
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) =>
                        PostCard(post: profileController.myPosts[index]),
                    childCount: profileController.myPosts.length,
                  ),
                );
              }),
            ],
          ),
        ),
      );
    });
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: AppTextStyles.countBold),
        const SizedBox(height: 2),
        Text(label, style: AppTextStyles.countLabel),
      ],
    );
  }
}
