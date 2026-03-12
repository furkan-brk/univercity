import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/gamification/widgets/level_ring_avatar.dart';
import 'package:unipp/features/story/controllers/story_controller.dart';
import 'package:unipp/features/story/models/story_model.dart';
import 'package:timeago/timeago.dart' as timeago;

class StoryPageView extends StatefulWidget {
  const StoryPageView({super.key});

  @override
  State<StoryPageView> createState() => _StoryPageViewState();
}

class _StoryPageViewState extends State<StoryPageView> {
  late final PageController _pageController;
  late final StoryController _storyController;
  late final List<MapEntry<String, List<Story>>> _authorStories;
  int _currentAuthorIndex = 0;
  int _currentStoryIndex = 0;

  @override
  void initState() {
    super.initState();
    _storyController = Get.find<StoryController>();
    _authorStories = _storyController.storiesByAuthor.entries.toList();

    final args = Get.arguments;
    if (args is int && args < _authorStories.length) {
      _currentAuthorIndex = args;
    }

    _pageController = PageController(initialPage: _currentAuthorIndex);
    _markViewed();
  }

  void _markViewed() {
    if (_authorStories.isEmpty) return;
    final stories = _authorStories[_currentAuthorIndex].value;
    if (_currentStoryIndex < stories.length) {
      _storyController.viewStory(stories[_currentStoryIndex].id);
    }
  }

  void _onTapLeft() {
    if (_currentStoryIndex > 0) {
      setState(() => _currentStoryIndex--);
      _markViewed();
    } else if (_currentAuthorIndex > 0) {
      _currentStoryIndex = 0;
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _onTapRight() {
    final stories = _authorStories[_currentAuthorIndex].value;
    if (_currentStoryIndex < stories.length - 1) {
      setState(() => _currentStoryIndex++);
      _markViewed();
    } else if (_currentAuthorIndex < _authorStories.length - 1) {
      _currentStoryIndex = 0;
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Get.back();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_authorStories.isEmpty) {
      return const Scaffold(
        backgroundColor: AppColors.black,
        body: Center(
          child: Text('Hikaye yok', style: TextStyle(color: AppColors.white)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.black,
      body: PageView.builder(
        controller: _pageController,
        itemCount: _authorStories.length,
        onPageChanged: (index) {
          setState(() {
            _currentAuthorIndex = index;
            _currentStoryIndex = 0;
          });
          _markViewed();
        },
        itemBuilder: (context, authorIndex) {
          final entry = _authorStories[authorIndex];
          final stories = entry.value;
          final story = stories[_currentStoryIndex.clamp(0, stories.length - 1)];

          return GestureDetector(
            onTapUp: (details) {
              final screenWidth = MediaQuery.of(context).size.width;
              if (details.globalPosition.dx < screenWidth / 3) {
                _onTapLeft();
              } else {
                _onTapRight();
              }
            },
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Story image
                CachedNetworkImage(
                  imageUrl: story.mediaUrl,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => const Center(
                    child: CircularProgressIndicator(color: AppColors.white),
                  ),
                  errorWidget: (_, __, ___) => Container(
                    color: AppColors.secondaryLight,
                    child: Icon(Icons.broken_image,
                        color: AppColors.white.withValues(alpha: 0.54), size: 48),
                  ),
                ),

                // Gradient overlay top
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 160,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [AppColors.black.withValues(alpha: 0.54), Colors.transparent],
                      ),
                    ),
                  ),
                ),

                // Progress bars
                Positioned(
                  top: MediaQuery.of(context).padding.top + 8,
                  left: 12,
                  right: 12,
                  child: Row(
                    children: List.generate(stories.length, (i) {
                      return Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          height: 2.5,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            color: i <= _currentStoryIndex
                                ? AppColors.white
                                : AppColors.white.withValues(alpha: 0.38),
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                // Author info + close
                Positioned(
                  top: MediaQuery.of(context).padding.top + 20,
                  left: 12,
                  right: 12,
                  child: Row(
                    children: [
                      LevelRingAvatar(
                        radius: 16,
                        level: story.authorLevel,
                        displayName: story.authorUsername,
                        imageUrl: story.authorAvatarUrl,
                        glowEnabled: true,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              story.authorUsername,
                              style: AppTextStyles.h6.copyWith(
                                color: AppColors.textOnDark,
                              ),
                            ),
                            Text(
                              timeago.format(story.createdAt, locale: 'tr'),
                              style: AppTextStyles.timestamp.copyWith(
                                  color: AppColors.textOnDarkMuted),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: AppColors.textOnDark),
                        onPressed: () => Get.back(),
                      ),
                    ],
                  ),
                ),

                // View count at bottom
                Positioned(
                  bottom: MediaQuery.of(context).padding.bottom + 16,
                  left: 16,
                  child: Row(
                    children: [
                      const Icon(Icons.visibility,
                          color: AppColors.textOnDarkMuted, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '${story.viewCount}',
                        style: AppTextStyles.bodySm.copyWith(
                            color: AppColors.textOnDarkMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
