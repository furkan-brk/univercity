import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart' hide Badge;
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/auth/controllers/auth_controller.dart';
import 'package:unipp/features/blog/models/blog.dart';
import 'package:unipp/features/gamification/controllers/gamification_controller.dart';
import 'package:unipp/features/gamification/models/gamification_model.dart';
import 'package:unipp/features/profile/controllers/profile_controller.dart';
import 'package:unipp/routes/app_routes.dart';
import 'package:unipp/shared/widgets/app_avatar.dart';
import 'package:unipp/shared/widgets/app_empty_state.dart';
import 'package:unipp/shared/widgets/app_error_widget.dart';
import 'package:unipp/shared/widgets/app_loading_indicator.dart';

class Profile extends StatelessWidget {
  const Profile({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: _ProfileContent(),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final profileController = Get.find<ProfileController>();
    final r = AppResponsive.of(context);

    return Obx(() {
      final user = authController.user.value;
      return Scaffold(
        backgroundColor: AppColors.surfaceElevated,
        body: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            await profileController.refreshMyProfile();
            await Future.wait([
              profileController.loadMyPosts(refresh: true),
              profileController.loadMyBlogs(refresh: true),
            ]);
            if (Get.isRegistered<GamificationController>()) {
              await Get.find<GamificationController>().fetchBadges();
            }
          },
          child: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    const SizedBox(height: AppSpacing.xxl),

                    // ── Avatar ───────────────────────────────────────
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        AppAvatar(
                          url: user?.avatarUrl,
                          displayName: user?.displayName ?? '?',
                          radius: r.profileAvatarRadius,
                        ),
                        Semantics(
                          label: 'Profili duzenle',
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
                                  semanticLabel: 'Profili duzenle'),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // ── Display name ────────────────────────────────────
                    Text(
                      user?.displayName ?? 'Kullanici',
                      style: AppTextStyles.h4,
                    ),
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
                        padding: EdgeInsets.symmetric(horizontal: r.wp(8)),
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
                                label: 'Takipci',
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

                    // ── Badges row ────────────────────────────────────
                    const _BadgesRow(),
                    const SizedBox(height: AppSpacing.sm),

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
                          'Profili Duzenle',
                          style: AppTextStyles.buttonLabel.copyWith(
                            color: AppColors.darkText,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ),
              ),

              // ── Tab bar (Gonderiler / Bloglar) ─────────────────────
              SliverPersistentHeader(
                pinned: true,
                delegate: _TabBarDelegate(
                  TabBar(
                    labelColor: AppColors.primary,
                    unselectedLabelColor: AppColors.subtitleText,
                    labelStyle: AppTextStyles.h6,
                    unselectedLabelStyle: AppTextStyles.bodySm,
                    indicatorColor: AppColors.primary,
                    indicatorWeight: 2.5,
                    tabs: const [
                      Tab(text: 'Gonderiler'),
                      Tab(text: 'Bloglar'),
                    ],
                  ),
                ),
              ),
            ],
            body: TabBarView(
              children: [
                // ── Posts tab ──────────────────────────────────────────
                _PostsTab(controller: profileController),
                // ── Blogs tab ─────────────────────────────────────────
                _BlogsTab(controller: profileController),
              ],
            ),
          ),
        ),
      );
    });
  }
}

// ── Tab bar persistent header delegate ────────────────────────────────────────
class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  const _TabBarDelegate(this.tabBar);

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppColors.surfaceElevated,
      child: tabBar,
    );
  }

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  bool shouldRebuild(covariant _TabBarDelegate oldDelegate) => false;
}

// ── Badges Row ────────────────────────────────────────────────────────────────
class _BadgesRow extends StatelessWidget {
  const _BadgesRow();

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<GamificationController>()) {
      return const SizedBox.shrink();
    }
    final gamCtrl = Get.find<GamificationController>();

    // Load badges if not yet loaded
    if (gamCtrl.badges.isEmpty && !gamCtrl.badgesLoading.value) {
      gamCtrl.fetchBadges();
    }

    return Obx(() {
      final earned = gamCtrl.badges.where((b) => b.isEarned).toList();
      if (earned.isEmpty) return const SizedBox.shrink();

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Rozetler', style: AppTextStyles.h6),
                GestureDetector(
                  onTap: () => Get.toNamed(AppRoutes.badges),
                  child: Text(
                    'Tumu',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 56,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: earned.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, i) {
                  return _BadgeChip(badge: earned[i]);
                },
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _BadgeChip extends StatelessWidget {
  final Badge badge;
  const _BadgeChip({required this.badge});

  @override
  Widget build(BuildContext context) {
    final canLoadNetworkIcon = _isValidHttpUrl(badge.iconUrl);

    return Tooltip(
      message: badge.name,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.accentLight,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(
            color: AppColors.accent.withValues(alpha: 0.3),
          ),
        ),
        child: canLoadNetworkIcon
            ? ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.sm - 1),
                child: CachedNetworkImage(
                  imageUrl: badge.iconUrl,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) =>
                      Icon(badge.displayIcon, color: AppColors.accent, size: 22),
                ),
              )
            : Icon(badge.displayIcon, color: AppColors.accent, size: 22),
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

// ── Posts Tab ──────────────────────────────────────────────────────────────────
class _PostsTab extends StatelessWidget {
  final ProfileController controller;
  const _PostsTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.myPostsLoading.value && controller.myPosts.isEmpty) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.xxxl),
            child: AppLoadingIndicator(),
          ),
        );
      }
      if (controller.errorMessage.value != null &&
          controller.myPosts.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xxxl),
            child: AppErrorWidget(
              message: controller.errorMessage.value!,
              onRetry: () => controller.loadMyPosts(refresh: true),
            ),
          ),
        );
      }
      if (controller.myPosts.isEmpty) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.xxxl),
            child: AppEmptyState(
              icon: Icons.article_outlined,
              title: 'Henuz gonderi yok',
            ),
          ),
        );
      }
      return GridView.builder(
        padding: EdgeInsets.zero,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 1.5,
          mainAxisSpacing: 1.5,
        ),
        itemCount: controller.myPosts.length,
        itemBuilder: (context, index) {
          final post = controller.myPosts[index];
          return GestureDetector(
            onTap: () =>
                Get.toNamed(AppRoutes.postDetail, arguments: post.id),
            child: post.mediaUrls.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: post.mediaUrls.first,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) =>
                        _GridTextPost(content: post.content),
                  )
                : _GridTextPost(content: post.content),
          );
        },
      );
    });
  }
}

// ── Blogs Tab ─────────────────────────────────────────────────────────────────
class _BlogsTab extends StatelessWidget {
  final ProfileController controller;
  const _BlogsTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.myBlogsLoading.value && controller.myBlogs.isEmpty) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.xxxl),
            child: AppLoadingIndicator(),
          ),
        );
      }
      if (controller.myBlogs.isEmpty) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.xxxl),
            child: AppEmptyState(
              icon: Icons.menu_book_outlined,
              title: 'Henuz blog yazisi yok',
              subtitle: 'Ilk blog yazini paylasarak basla!',
            ),
          ),
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        itemCount: controller.myBlogs.length,
        itemBuilder: (context, index) {
          final blog = controller.myBlogs[index];
          return _BlogListTile(blog: blog);
        },
      );
    });
  }
}

class _BlogListTile extends StatelessWidget {
  final Blog blog;
  const _BlogListTile({required this.blog});

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.blogView, arguments: blog.id),
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: r.screenPadding,
          vertical: 6,
        ),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Row(
          children: [
            // Cover image
            if (blog.coverImageUrl != null && blog.coverImageUrl!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.xs),
                child: CachedNetworkImage(
                  imageUrl: blog.coverImageUrl!,
                  width: 64,
                  height: 64,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(
                    width: 64,
                    height: 64,
                    color: AppColors.inputFill,
                    child: const Icon(Icons.article,
                        color: AppColors.iconLight),
                  ),
                ),
              )
            else
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.accentLight,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
                child: const Icon(Icons.menu_book,
                    color: AppColors.accent, size: 28),
              ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    blog.title,
                    style: AppTextStyles.h6,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.access_time,
                          size: 12, color: AppColors.textSecondary),
                      const SizedBox(width: 3),
                      Text(
                        '${blog.readTimeMinutes} dk okuma',
                        style: AppTextStyles.meta,
                      ),
                      const SizedBox(width: 12),
                      Icon(Icons.favorite,
                          size: 12, color: AppColors.textSecondary),
                      const SizedBox(width: 3),
                      Text('${blog.likeCount}', style: AppTextStyles.meta),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.hintText),
          ],
        ),
      ),
    );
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

class _GridTextPost extends StatelessWidget {
  final String? content;
  const _GridTextPost({this.content});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.inputFill,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Text(
            content ?? '',
            style: AppTextStyles.caption.copyWith(fontSize: 9),
            overflow: TextOverflow.ellipsis,
            maxLines: 4,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
