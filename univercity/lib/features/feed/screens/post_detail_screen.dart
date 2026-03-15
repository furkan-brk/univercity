import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_exception.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/comments/controllers/comment_controller.dart';
import 'package:unipp/features/comments/models/comment_model.dart';
import 'package:unipp/features/comments/services/comment_service.dart';
import 'package:unipp/features/feed/controllers/feed_controller.dart';
import 'package:unipp/features/feed/models/post_model.dart';
import 'package:unipp/features/feed/services/post_service.dart';
import 'package:unipp/routes/app_routes.dart';
import 'package:unipp/shared/widgets/app_avatar.dart';
import 'package:unipp/shared/widgets/app_empty_state.dart';
import 'package:unipp/shared/widgets/app_loading_indicator.dart';
import 'package:unipp/shared/widgets/skeleton_loader.dart';

class PostDetailScreen extends StatefulWidget {
  const PostDetailScreen({super.key});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final _post = Rxn<Post>();
  final _isLoading = true.obs;
  final _error = RxnString();
  late final CommentController _commentCtrl;
  final _textController = TextEditingController();

  String get _postId => Get.arguments is String ? Get.arguments as String : '';

  @override
  void initState() {
    super.initState();
    // Ensure comment dependencies are registered
    if (!Get.isRegistered<CommentService>()) {
      Get.lazyPut<CommentService>(() => CommentService(), fenix: true);
    }
    if (!Get.isRegistered<CommentController>()) {
      Get.lazyPut<CommentController>(() => CommentController(), fenix: true);
    }
    _commentCtrl = Get.find<CommentController>();
    _loadPost();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _loadPost() async {
    if (_postId.isEmpty) {
      _error.value = 'Gonderi bulunamadi';
      _isLoading.value = false;
      return;
    }

    _isLoading.value = true;
    _error.value = null;

    try {
      // First check if the post exists in the feed controller cache
      if (Get.isRegistered<FeedController>()) {
        final ctrl = Get.find<FeedController>();
        final cached = ctrl.posts.firstWhereOrNull((p) => p.id == _postId);
        if (cached != null) {
          _post.value = cached;
          _isLoading.value = false;
          _commentCtrl.init(_postId);
          return;
        }
      }
      // Fetch from API
      final postService = Get.find<PostService>();
      final fetched = await postService.getPost(_postId);
      _post.value = fetched;
      _commentCtrl.init(_postId);
    } on ApiException catch (e) {
      _error.value = e.message;
    } catch (_) {
      _error.value = 'Gonderi yuklenemedi';
    } finally {
      _isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cardBg,
      appBar: AppBar(
        title: Text('Gonderi', style: AppTextStyles.screenTitle),
        backgroundColor: AppColors.cardBg,
        foregroundColor: AppColors.darkText,
        elevation: 0,
      ),
      body: Obx(() {
        if (_isLoading.value) {
          return const Center(child: AppLoadingIndicator());
        }
        if (_error.value != null) {
          return AppEmptyState(
            icon: Icons.error_outline,
            title: _error.value!,
            onRefresh: _loadPost,
            refreshLabel: 'Tekrar Dene',
          );
        }
        final post = _post.value;
        if (post == null) {
          return const AppEmptyState(
            icon: Icons.article_outlined,
            title: 'Gonderi bulunamadi',
          );
        }
        return Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadPost,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Author header
                      _AuthorSection(post: post),

                      // Media
                      if (post.mediaUrls.isNotEmpty)
                        _MediaSection(mediaUrls: post.mediaUrls),

                      // Content text
                      if (post.content != null && post.content!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.md,
                          ),
                          child: Text(
                            post.content!,
                            style: AppTextStyles.bodyLg,
                          ),
                        ),

                      // Tags
                      if (post.tags.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: post.tags.map((tag) => Chip(
                              label: Text('#$tag', style: AppTextStyles.caption),
                              backgroundColor: AppColors.inputFill,
                              side: BorderSide.none,
                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              visualDensity: VisualDensity.compact,
                            )).toList(),
                          ),
                        ),

                      // Action buttons
                      _ActionRow(post: post),

                      // Location
                      if (post.hasLocation && post.locationName != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.location_on,
                                  size: 14, color: AppColors.textSecondary),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  post.locationName!,
                                  style: AppTextStyles.meta,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),

                      const Divider(height: 24, color: AppColors.borderLight),

                      // Comments header
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                        child: Text(
                          'Yorumlar',
                          style: AppTextStyles.h5,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      // Inline comment list
                      _InlineComments(ctrl: _commentCtrl),
                    ],
                  ),
                ),
              ),
            ),

            // Comment input
            _CommentInputBar(
              ctrl: _commentCtrl,
              textController: _textController,
            ),
          ],
        );
      }),
    );
  }
}

// ── Author Section ────────────────────────────────────────────────────────────
class _AuthorSection extends StatelessWidget {
  final Post post;
  const _AuthorSection({required this.post});

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: r.screenPadding,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.toNamed(
              AppRoutes.userProfile,
              arguments: post.authorUsername,
            ),
            child: AppAvatar(
              url: post.authorAvatarUrl,
              displayName: post.authorDisplayName ?? post.authorUsername,
              radius: r.scale(22),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: GestureDetector(
              onTap: () => Get.toNamed(
                AppRoutes.userProfile,
                arguments: post.authorUsername,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.authorDisplayName ?? '@${post.authorUsername}',
                    style: AppTextStyles.username,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Row(
                    children: [
                      Text(
                        '@${post.authorUsername}',
                        style: AppTextStyles.meta,
                      ),
                      if (post.universityName != null) ...[
                        const SizedBox(width: 6),
                        const Icon(Icons.school,
                            size: 12, color: AppColors.accent),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            post.universityName!,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.accent,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          Text(
            _formatTime(post.createdAt),
            style: AppTextStyles.timestamp,
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Az once';
    if (diff.inMinutes < 60) return '${diff.inMinutes}dk once';
    if (diff.inHours < 24) return '${diff.inHours}s once';
    if (diff.inDays < 7) return '${diff.inDays}g once';
    return '${dt.day}.${dt.month}.${dt.year}';
  }
}

// ── Media Section ─────────────────────────────────────────────────────────────
class _MediaSection extends StatelessWidget {
  final List<String> mediaUrls;
  const _MediaSection({required this.mediaUrls});

  @override
  Widget build(BuildContext context) {
    if (mediaUrls.length == 1) {
      return _SingleImage(url: mediaUrls.first);
    }
    // Multiple images: horizontal PageView carousel
    return SizedBox(
      height: 300,
      child: PageView.builder(
        itemCount: mediaUrls.length,
        itemBuilder: (context, i) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: CachedNetworkImage(
                imageUrl: mediaUrls[i],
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
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SingleImage extends StatelessWidget {
  final String url;
  const _SingleImage({required this.url});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 400),
      child: CachedNetworkImage(
        imageUrl: url,
        width: double.infinity,
        fit: BoxFit.cover,
        placeholder: (_, __) => Container(
          height: 200,
          color: AppColors.inputFill,
          child: const Center(
            child: CircularProgressIndicator(
              color: AppColors.primaryLight,
              strokeWidth: 2,
            ),
          ),
        ),
        errorWidget: (_, __, ___) => Container(
          height: 200,
          color: AppColors.inputFill,
          child: const Icon(Icons.broken_image,
              color: AppColors.textTertiary, size: 40),
        ),
      ),
    );
  }
}

// ── Action Row ────────────────────────────────────────────────────────────────
class _ActionRow extends StatelessWidget {
  final Post post;
  const _ActionRow({required this.post});

  @override
  Widget build(BuildContext context) {
    Widget content;
    try {
      final ctrl = Get.find<FeedController>();
      content = Obx(() {
        final current =
            ctrl.posts.firstWhereOrNull((p) => p.id == post.id) ?? post;
        return _ActionRowContent(
          post: current,
          onLike: () => ctrl.toggleLike(current),
          onSave: () => ctrl.toggleSave(current),
        );
      });
    } catch (_) {
      content = _ActionRowContent(post: post);
    }
    return content;
  }
}

class _ActionRowContent extends StatelessWidget {
  final Post post;
  final VoidCallback? onLike;
  final VoidCallback? onSave;

  const _ActionRowContent({
    required this.post,
    this.onLike,
    this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          // Like
          _ActionButton(
            icon: post.isLiked
                ? FontAwesomeIcons.solidHeart
                : FontAwesomeIcons.heart,
            label: post.likeCount > 0 ? '${post.likeCount}' : 'Begen',
            isActive: post.isLiked,
            activeColor: AppColors.primary,
            onTap: onLike,
          ),
          const SizedBox(width: AppSpacing.xl),
          // Comment
          _ActionButton(
            icon: FontAwesomeIcons.comment,
            label: post.commentCount > 0
                ? '${post.commentCount}'
                : 'Yorum',
            onTap: () =>
                Get.toNamed(AppRoutes.comments, arguments: post.id),
          ),
          const SizedBox(width: AppSpacing.xl),
          // Save
          _ActionButton(
            icon: post.isSaved
                ? FontAwesomeIcons.solidBookmark
                : FontAwesomeIcons.bookmark,
            label: post.isSaved ? 'Kaydedildi' : 'Kaydet',
            isActive: post.isSaved,
            activeColor: AppColors.accent,
            onTap: onSave,
          ),
          const Spacer(),
          // Share
          _ActionButton(
            icon: FontAwesomeIcons.shareNodes,
            label: 'Paylas',
            onTap: () {
              // Share placeholder
            },
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final Color? activeColor;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    this.isActive = false,
    this.activeColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive
        ? (activeColor ?? AppColors.primary)
        : AppColors.iconDefault;
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FaIcon(icon, size: 18, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: color,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Inline Comments ───────────────────────────────────────────────────────────
class _InlineComments extends StatelessWidget {
  final CommentController ctrl;
  const _InlineComments({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (ctrl.isLoading.value && ctrl.comments.isEmpty) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Column(
            children: List.generate(3, (_) => const ListTileSkeleton()),
          ),
        );
      }
      if (ctrl.comments.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(AppSpacing.xxl),
          child: AppEmptyState(
            icon: Icons.chat_bubble_outline,
            title: 'Henuz yorum yok',
            subtitle: 'Ilk yorumu sen yap!',
          ),
        );
      }
      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: ctrl.comments.length,
        itemBuilder: (context, i) {
          final comment = ctrl.comments[i];
          return _CommentItem(comment: comment, ctrl: ctrl);
        },
      );
    });
  }
}

class _CommentItem extends StatelessWidget {
  final Comment comment;
  final CommentController ctrl;
  const _CommentItem({required this.comment, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: r.screenPadding,
        vertical: 6,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppAvatar(
            url: comment.authorAvatarUrl,
            displayName: comment.authorUsername,
            radius: r.scale(16),
            bgColor: AppColors.universityBlueBg,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        comment.authorUsername,
                        style: AppTextStyles.username.copyWith(fontSize: 13),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _relativeTime(comment.createdAt),
                      style: AppTextStyles.timestamp,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(comment.content, style: AppTextStyles.bodySm),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => ctrl.toggleLike(comment),
            child: Icon(
              comment.isLiked ? Icons.favorite : Icons.favorite_border,
              size: 16,
              color: comment.isLiked ? AppColors.primary : AppColors.hintText,
            ),
          ),
        ],
      ),
    );
  }

  String _relativeTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Az once';
    if (diff.inMinutes < 60) return '${diff.inMinutes}dk';
    if (diff.inHours < 24) return '${diff.inHours}s';
    return '${diff.inDays}g';
  }
}

// ── Comment Input Bar ─────────────────────────────────────────────────────────
class _CommentInputBar extends StatelessWidget {
  final CommentController ctrl;
  final TextEditingController textController;
  const _CommentInputBar({required this.ctrl, required this.textController});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.cardBg,
        border: Border(top: BorderSide(color: AppColors.cardBorder)),
      ),
      padding: const EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.sm,
        top: AppSpacing.sm,
        bottom: AppSpacing.sm,
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: textController,
                decoration: InputDecoration(
                  hintText: 'Yorumunuzu yazin...',
                  hintStyle: AppTextStyles.searchHint,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                ),
                style: AppTextStyles.body,
                maxLines: null,
                textInputAction: TextInputAction.newline,
              ),
            ),
            Obx(() => ctrl.isSending.value
                ? const Padding(
                    padding: EdgeInsets.all(10),
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : IconButton(
                    icon: const Icon(Icons.send, color: AppColors.primary),
                    onPressed: () {
                      final text = textController.text;
                      if (text.trim().isNotEmpty) {
                        ctrl.sendComment(text);
                        textController.clear();
                      }
                    },
                  )),
          ],
        ),
      ),
    );
  }
}
