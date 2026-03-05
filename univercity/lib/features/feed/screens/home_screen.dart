import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/features/feed/controllers/feed_controller.dart';
import 'package:unipp/features/feed/widgets/post_card.dart';
import 'package:unipp/features/feed/widgets/story_widget.dart';
import 'package:unipp/features/story/controllers/story_controller.dart';
import 'package:unipp/shared/widgets/hamburger_menu.dart';

class Home extends StatelessWidget {
  final FeedSection section;
  const Home({super.key, required this.section});

  @override
  Widget build(BuildContext context) {
    return section == FeedSection.inUniversity
        ? const _InUniversityFeed()
        : const _BetweenFeed();
  }
}

// ---------------------------------------------------------------------------
// IN UNIVERSITY
// ---------------------------------------------------------------------------
class _InUniversityFeed extends StatelessWidget {
  const _InUniversityFeed();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FeedController>();
    return Obx(() {
      if (controller.inUniLoading.value && controller.inUniFeed.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.inUniFeed.isEmpty) {
        return _EmptyFeed(onRefresh: () => controller.loadInUniFeed(refresh: true));
      }
      return RefreshIndicator(
        onRefresh: () => controller.loadInUniFeed(refresh: true),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _StoriesRow()),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (index >= controller.inUniFeed.length) {
                    // Load more trigger
                    controller.loadInUniFeed();
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  final post = controller.inUniFeed[index];
                  return PostCard(
                    post: post,
                    onLike: () => controller.toggleLike(post),
                  );
                },
                childCount: controller.inUniFeed.length +
                    (controller.inUniHasMore.value ? 1 : 0),
              ),
            ),
          ],
        ),
      );
    });
  }
}

// ---------------------------------------------------------------------------
// BETWEEN UNIVERSITY
// ---------------------------------------------------------------------------
class _BetweenFeed extends StatelessWidget {
  const _BetweenFeed();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FeedController>();

    // Load between feed if not loaded yet
    if (controller.betweenFeed.isEmpty && !controller.betweenLoading.value) {
      controller.loadBetweenFeed(refresh: true);
    }

    return Obx(() {
      if (controller.betweenLoading.value && controller.betweenFeed.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.betweenFeed.isEmpty) {
        return _EmptyFeed(onRefresh: () => controller.loadBetweenFeed(refresh: true));
      }
      return RefreshIndicator(
        onRefresh: () => controller.loadBetweenFeed(refresh: true),
        child: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(child: _FeaturedBanner()),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(
                  'GÜNDEM',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (index >= controller.betweenFeed.length) {
                    controller.loadBetweenFeed();
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  final post = controller.betweenFeed[index];
                  return PostCard(
                    post: post,
                    showUniversity: true,
                    onLike: () => controller.toggleLike(post),
                  );
                },
                childCount: controller.betweenFeed.length +
                    (controller.betweenHasMore.value ? 1 : 0),
              ),
            ),
          ],
        ),
      );
    });
  }
}

// ---------------------------------------------------------------------------
// Shared widgets
// ---------------------------------------------------------------------------

class _EmptyFeed extends StatelessWidget {
  final VoidCallback onRefresh;
  const _EmptyFeed({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.article_outlined, size: 48, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text('Henüz gönderi yok',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 15)),
          const SizedBox(height: 12),
          TextButton(onPressed: onRefresh, child: const Text('Yenile')),
        ],
      ),
    );
  }
}

class _StoriesRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final storyController = Get.find<StoryController>();
    return Obx(() {
      final authorEntries = storyController.storiesByAuthor.entries.toList();
      if (authorEntries.isEmpty) {
        return SizedBox(
          height: 90,
          child: Center(
            child: Text('Henuz hikaye yok',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade400)),
          ),
        );
      }
      return SizedBox(
        height: 100,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          itemCount: authorEntries.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, i) {
            final entry = authorEntries[i];
            final firstStory = entry.value.first;
            final allViewed = entry.value.every((s) => s.isViewed);
            return StoryWid(
              authorId: entry.key,
              username: firstStory.authorUsername,
              avatarUrl: firstStory.authorAvatarUrl,
              isViewed: allViewed,
              authorIndex: i,
            );
          },
        ),
      );
    });
  }
}

class _FeaturedBanner extends StatelessWidget {
  const _FeaturedBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      height: 140,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [Colors.blue.shade700, Colors.blue.shade400],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(Icons.star, color: Colors.amber, size: 16),
                SizedBox(width: 4),
                Text('ÖNE ÇIKAN',
                    style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1)),
              ],
            ),
            SizedBox(height: 8),
            Text(
              'Üniversiteler arası etkinlikler',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 4),
            Text('Tüm üniversitelerden gündem',
                style: TextStyle(color: Colors.white70, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
