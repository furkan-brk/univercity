import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/features/feed/widgets/post_card.dart';
import 'package:unipp/features/profile/controllers/profile_controller.dart';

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
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('@$_username'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Obx(() {
        if (controller.viewedUserLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final user = controller.viewedUser.value;
        if (user == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.person_off,
                    size: 48, color: Colors.grey.shade300),
                const SizedBox(height: 12),
                Text('Kullanıcı bulunamadı',
                    style: TextStyle(color: Colors.grey.shade500)),
              ],
            ),
          );
        }
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.grey.shade200,
                      backgroundImage: user.avatarUrl != null
                          ? NetworkImage(user.avatarUrl!)
                          : null,
                      child: user.avatarUrl == null
                          ? Text(
                              user.displayName.isNotEmpty
                                  ? user.displayName[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w700),
                            )
                          : null,
                    ),
                    const SizedBox(height: 10),
                    Text(user.displayName,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700)),
                    Text('@${user.username}',
                        style: TextStyle(
                            fontSize: 14, color: Colors.grey.shade500)),
                    if (user.bio != null && user.bio!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(user.bio!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade700)),
                    ],
                    if (user.universityName != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.school,
                              size: 14, color: Colors.blue.shade400),
                          const SizedBox(width: 4),
                          Text(user.universityName!,
                              style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.blue.shade600)),
                        ],
                      ),
                    ],
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _Stat(
                            label: 'Takipçi',
                            value: '${user.followers}'),
                        _Stat(
                            label: 'Takip',
                            value: '${user.following}'),
                        _Stat(
                            label: 'Post',
                            value:
                                '${controller.viewedUserPosts.length}'),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Obx(() => SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () =>
                                controller.toggleFollow(user.id),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: controller.isFollowing.value
                                  ? Colors.grey.shade100
                                  : Colors.blue,
                              foregroundColor: controller.isFollowing.value
                                  ? Colors.black
                                  : Colors.white,
                              side: BorderSide(
                                  color: controller.isFollowing.value
                                      ? Colors.grey.shade300
                                      : Colors.blue),
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(8)),
                            ),
                            child: Text(controller.isFollowing.value
                                ? 'Takip Ediliyor'
                                : 'Takip Et'),
                          ),
                        )),
                    const SizedBox(height: 16),
                    const Divider(height: 1),
                  ],
                ),
              ),
            ),
            // Posts
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => PostCard(
                    post: controller.viewedUserPosts[index]),
                childCount: controller.viewedUserPosts.length,
              ),
            ),
          ],
        );
      }),
    );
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
          style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
    ]);
  }
}
