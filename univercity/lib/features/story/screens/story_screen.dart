import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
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
        backgroundColor: Colors.black,
        body: Center(
          child: Text('Hikaye yok', style: TextStyle(color: Colors.white)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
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
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                  errorWidget: (_, __, ___) => Container(
                    color: Colors.grey.shade900,
                    child: const Icon(Icons.broken_image,
                        color: Colors.white54, size: 48),
                  ),
                ),

                // Gradient overlay top
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 160,
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.black54, Colors.transparent],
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
                                ? Colors.white
                                : Colors.white38,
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
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: Colors.grey.shade700,
                        backgroundImage: story.authorAvatarUrl != null
                            ? NetworkImage(story.authorAvatarUrl!)
                            : null,
                        child: story.authorAvatarUrl == null
                            ? Text(
                                story.authorUsername.isNotEmpty
                                    ? story.authorUsername[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 14),
                              )
                            : null,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              story.authorUsername,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              timeago.format(story.createdAt, locale: 'tr'),
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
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
                          color: Colors.white70, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '${story.viewCount}',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13),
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
