import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/features/auth/controllers/auth_controller.dart';
import 'package:unipp/features/feed/widgets/post_card.dart';
import 'package:unipp/features/gamification/controllers/gamification_controller.dart';
import 'package:unipp/features/gamification/widgets/level_badge_widget.dart';
import 'package:unipp/features/gamification/widgets/points_card_widget.dart';
import 'package:unipp/features/profile/controllers/profile_controller.dart';
import 'package:unipp/routes/app_routes.dart';

class Profile extends StatelessWidget {
  const Profile({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final profileController = Get.find<ProfileController>();
    final gamificationController = Get.find<GamificationController>();

    return Obx(() {
      final user = authController.user.value;
      return Scaffold(
        backgroundColor: Colors.white,
        body: RefreshIndicator(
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
                    const SizedBox(height: 24),
                    // Avatar
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 44,
                          backgroundColor: Colors.grey.shade200,
                          backgroundImage: user?.avatarUrl != null
                              ? NetworkImage(user!.avatarUrl!)
                              : null,
                          child: user?.avatarUrl == null
                              ? Text(
                                  user?.displayName.isNotEmpty == true
                                      ? user!.displayName[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                      fontSize: 36,
                                      fontWeight: FontWeight.w700),
                                )
                              : null,
                        ),
                        GestureDetector(
                          onTap: () => Get.toNamed(AppRoutes.editProfile),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: Colors.white, width: 2),
                            ),
                            child: const Icon(Icons.edit,
                                size: 14, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      user?.displayName ?? 'Kullanıcı',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Obx(() {
                      final pts = gamificationController.points.value;
                      if (pts == null) return const SizedBox.shrink();
                      return LevelBadgeWidget(
                          userPoints: pts, compact: true);
                    }),
                    const SizedBox(height: 4),
                    Text(
                      '@${user?.username ?? ''}',
                      style: TextStyle(
                          fontSize: 14, color: Colors.grey.shade500),
                    ),
                    if (user?.bio != null && user!.bio!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          user.bio!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 13, color: Colors.grey.shade700),
                        ),
                      ),
                    ],
                    if (user?.universityName != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.school,
                              size: 14, color: Colors.blue.shade400),
                          const SizedBox(width: 4),
                          Text(
                            user!.universityName!,
                            style: TextStyle(
                                fontSize: 13,
                                color: Colors.blue.shade600),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 20),
                    // Stats
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _Stat(
                            label: 'Takipçi',
                            value: '${user?.followers ?? 0}'),
                        _Stat(
                            label: 'Takip',
                            value: '${user?.following ?? 0}'),
                        _Stat(
                            label: 'Post',
                            value:
                                '${profileController.myPosts.length}'),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Edit profile button
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 24),
                      child: OutlinedButton(
                        onPressed: () =>
                            Get.toNamed(AppRoutes.editProfile),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(38),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Profili Düzenle'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Gamification points card
                    Obx(() {
                      final pts = gamificationController.points.value;
                      if (pts == null) return const SizedBox.shrink();
                      return PointsCardWidget(userPoints: pts);
                    }),
                    const SizedBox(height: 16),
                    const Divider(height: 1),
                  ],
                ),
              ),
              // Posts
              Obx(() {
                if (profileController.myPostsLoading.value) {
                  return const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  );
                }
                if (profileController.myPosts.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(Icons.article_outlined,
                                size: 40,
                                color: Colors.grey.shade300),
                            const SizedBox(height: 8),
                            Text('Henüz gönderi yok',
                                style: TextStyle(
                                    color: Colors.grey.shade400)),
                          ],
                        ),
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
    return Column(children: [
      Text(value,
          style:
              const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      Text(label,
          style:
              TextStyle(fontSize: 12, color: Colors.grey.shade500)),
    ]);
  }
}
