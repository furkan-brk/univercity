import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_gradients.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/comments/controllers/comment_controller.dart';
import 'package:unipp/features/comments/models/comment_model.dart';
import 'package:unipp/features/comments/services/comment_service.dart';
import 'package:unipp/shared/widgets/app_avatar.dart';
import 'package:unipp/shared/widgets/app_bottom_sheet.dart';
import 'package:unipp/shared/widgets/app_empty_state.dart';
import 'package:unipp/shared/widgets/skeleton_loader.dart';

class CommentsPage extends StatefulWidget {
  static const String id = 'comments';
  final String postId;

  const CommentsPage({super.key, required this.postId});

  @override
  State<CommentsPage> createState() => _CommentsPageState();
}

class _CommentsPageState extends State<CommentsPage> {
  final _textController = TextEditingController();
  late final CommentController _ctrl;

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<CommentService>()) {
      Get.lazyPut<CommentService>(() => CommentService(), fenix: true);
    }
    if (!Get.isRegistered<CommentController>()) {
      Get.lazyPut<CommentController>(() => CommentController(), fenix: true);
    }
    _ctrl = Get.find<CommentController>();
    _ctrl.init(widget.postId);
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cardBg,
      appBar: AppBar(
        backgroundColor: AppColors.cardBg,
        foregroundColor: AppColors.darkText,
        elevation: 0,
        title: Text(
          'Yorumlar',
          style: AppTextStyles.screenTitle,
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              if (_ctrl.isLoading.value && _ctrl.comments.isEmpty) {
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: 6,
                  itemBuilder: (_, __) => const ListTileSkeleton(),
                );
              }
              if (_ctrl.errorMessage.value != null &&
                  _ctrl.comments.isEmpty) {
                return AppEmptyState(
                  icon: Icons.error_outline,
                  title: _ctrl.errorMessage.value!,
                  onRefresh: () => _ctrl.loadComments(refresh: true),
                  refreshLabel: 'Tekrar Dene',
                );
              }
              if (_ctrl.comments.isEmpty) {
                return const AppEmptyState(
                  icon: Icons.chat_bubble_outline,
                  title: 'Henüz yorum yok',
                  subtitle: 'İlk yorumu sen yap!',
                );
              }
              return RefreshIndicator(
                onRefresh: () => _ctrl.loadComments(refresh: true),
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount:
                      _ctrl.comments.length + (_ctrl.hasMore.value ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == _ctrl.comments.length) {
                      _ctrl.loadComments();
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: ListTileSkeleton(),
                      );
                    }
                    return _CommentTile(
                      comment: _ctrl.comments[index],
                      ctrl: _ctrl,
                    );
                  },
                ),
              );
            }),
          ),
          _CommentInput(ctrl: _ctrl, textEditingController: _textController),
        ],
      ),
    );
  }
}

// ── Comment Tile ─────────────────────────────────────────────────────────────
class _CommentTile extends StatelessWidget {
  final Comment comment;
  final CommentController ctrl;

  const _CommentTile({required this.comment, required this.ctrl});

  String _relativeTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Az once';
    if (diff.inMinutes < 60) return '${diff.inMinutes} dakika once';
    if (diff.inHours < 24) return '${diff.inHours} saat once';
    if (diff.inDays < 7) return '${diff.inDays} gun once';
    return '${dt.day}.${dt.month}.${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    return GestureDetector(
      onLongPress: () => _showDeleteDialog(context),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: r.screenPadding, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppAvatar(
              url: comment.authorAvatarUrl,
              displayName: comment.authorUsername,
              radius: r.scale(18),
              bgColor: AppColors.universityBlueBg,
            ),
            AppSpacing.hMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          comment.authorUsername,
                          style: AppTextStyles.username,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      AppSpacing.hSm,
                      Text(
                        _relativeTime(comment.createdAt),
                        style: AppTextStyles.timestamp,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    comment.content,
                    style: AppTextStyles.bodySm,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => ctrl.toggleLike(comment),
              child: Column(
                children: [
                  Icon(
                    comment.isLiked ? Icons.favorite : Icons.favorite_border,
                    size: 18,
                    color:
                        comment.isLiked ? AppColors.primary : AppColors.hintText,
                  ),
                  if (comment.likeCount > 0) ...[
                    const SizedBox(height: 2),
                    Text(
                      '${comment.likeCount}',
                      style: AppTextStyles.smallLabel.copyWith(
                        color: AppColors.subtitleText,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    AppBottomSheet.show(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.delete_outline, color: AppColors.error),
            title: Text(
              'Yorumu Sil',
              style: AppTextStyles.h6.copyWith(
                color: AppColors.error,
              ),
            ),
            onTap: () {
              Get.back();
              ctrl.deleteComment(comment);
            },
          ),
          ListTile(
            leading: const Icon(Icons.close, color: AppColors.iconDefault),
            title: Text(
              'Vazgec',
              style: AppTextStyles.bodyMd.copyWith(
                color: AppColors.iconDefault,
              ),
            ),
            onTap: Get.back,
          ),
        ],
      ),
    );
  }
}

// ── Comment Input Bar ────────────────────────────────────────────────────────
class _CommentInput extends StatelessWidget {
  final CommentController ctrl;
  final TextEditingController textEditingController;

  const _CommentInput({
    required this.ctrl,
    required this.textEditingController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.cardBg,
        border: Border(top: BorderSide(color: AppColors.cardBorder)),
      ),
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.sm,
        top: AppSpacing.sm,
        bottom: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: textEditingController,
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
          // Nallagram-style gradient circle send button
          Obx(() => ctrl.isSending.value
              ? const Padding(
                  padding: EdgeInsets.all(10),
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : GestureDetector(
                  onTap: () {
                    final text = textEditingController.text;
                    if (text.trim().isNotEmpty) {
                      HapticFeedback.lightImpact();
                      ctrl.sendComment(text);
                      textEditingController.clear();
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppGradients.instagram,
                    ),
                    child: const Icon(Icons.send, color: AppColors.white, size: 18),
                  ),
                )),
        ],
      ),
    );
  }
}
