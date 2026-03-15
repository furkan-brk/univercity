import 'package:flutter/material.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_shadows.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/chat/models/chat_model.dart';

/// Unified chat message bubble — sender (right, dark navy) & receiver (left, white).
///
/// Features:
/// - Asymmetric border radius with sharp tail corner
/// - Read receipt icons (sending/sent/delivered/read) for sender
/// - Failed state with retry button for sender
/// - Optional reply quote block
/// - Constrained max width (75% of screen)
/// - Design system tokens throughout
class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final ChatMessage? replyTo;
  final VoidCallback? onRetry;

  const MessageBubble({
    super.key,
    required this.message,
    this.replyTo,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final isMe = message.isMe;
    final isFailed = message.status == MessageStatus.failed;
    final screenWidth = MediaQuery.of(context).size.width;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: screenWidth * 0.75),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            // ── Bubble ───────────────────────────────────────────────
            Opacity(
              opacity: isFailed ? 0.7 : 1.0,
              child: Container(
                margin: EdgeInsets.only(
                  top: AppSpacing.xxs,
                  bottom: isFailed ? 0 : AppSpacing.xxs,
                  left: isMe ? 64 : 0,
                  right: isMe ? 0 : 64,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color:
                      isMe ? AppColors.secondary : AppColors.surfaceElevated,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(AppRadius.bubble),
                    topRight: const Radius.circular(AppRadius.bubble),
                    bottomLeft: Radius.circular(
                        isMe ? AppRadius.bubble : AppRadius.bubbleTail),
                    bottomRight: Radius.circular(
                        isMe ? AppRadius.bubbleTail : AppRadius.bubble),
                  ),
                  border: isMe
                      ? null
                      : Border.all(color: AppColors.borderLight, width: 1),
                  boxShadow: AppShadows.sm,
                ),
                child: Column(
                  crossAxisAlignment:
                      isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    // ── Reply quote ──────────────────────────────────
                    if (replyTo != null)
                      _ReplyQuote(replyTo: replyTo!, isMe: isMe),

                    // ── Message text ─────────────────────────────────
                    Text(
                      message.content,
                      style: AppTextStyles.bubbleText.copyWith(
                        color:
                            isMe ? AppColors.textOnDark : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),

                    // ── Time + read receipts ─────────────────────────
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _formatTime(message.createdAt),
                          style: AppTextStyles.bubbleTime.copyWith(
                            color: isMe
                                ? AppColors.textOnDarkMuted
                                : AppColors.textTertiary,
                          ),
                        ),
                        if (isMe) ...[
                          const SizedBox(width: AppSpacing.xs),
                          _StatusIndicator(
                            status: message.status,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ── Failed state: retry row ─────────────────────────────
            if (isFailed && isMe)
              Padding(
                padding: const EdgeInsets.only(
                  right: 0,
                  bottom: AppSpacing.xxs,
                ),
                child: GestureDetector(
                  onTap: onRetry,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xxs,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 14,
                          color: AppColors.error,
                        ),
                        const SizedBox(width: AppSpacing.xxs),
                        Text(
                          'Gönderilemedi',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.error,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          'Tekrar Dene',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}

/// Message status indicator for outgoing messages.
///
/// - sending: spinning indicator
/// - failed: red error icon
/// - sent: single check
/// - delivered: double check (muted)
/// - read: double check (accent/blue)
class _StatusIndicator extends StatelessWidget {
  final MessageStatus status;
  const _StatusIndicator({required this.status});

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case MessageStatus.sending:
        return const SizedBox(
          width: 14,
          height: 14,
          child: CircularProgressIndicator(
            strokeWidth: 1.5,
            color: AppColors.textOnDarkMuted,
          ),
        );
      case MessageStatus.failed:
        return const Icon(
          Icons.error_outline,
          size: 14,
          color: AppColors.error,
        );
      case MessageStatus.sent:
        return const Icon(
          Icons.check,
          size: 14,
          color: AppColors.textOnDarkMuted,
        );
      case MessageStatus.delivered:
        return const Icon(
          Icons.done_all,
          size: 14,
          color: AppColors.textOnDarkMuted,
        );
      case MessageStatus.read:
        return const Icon(
          Icons.done_all,
          size: 14,
          color: AppColors.accent,
        );
    }
  }
}

/// Reply quote block shown above the message text when replying.
class _ReplyQuote extends StatelessWidget {
  final ChatMessage replyTo;
  final bool isMe;
  const _ReplyQuote({required this.replyTo, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isMe ? AppColors.glassWhiteLight : AppColors.inputFill,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: const Border(
          left: BorderSide(color: AppColors.primary, width: 3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            replyTo.senderUsername ?? 'Kullanıcı',
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            replyTo.content,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(
              color: isMe ? AppColors.textOnDarkMuted : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
