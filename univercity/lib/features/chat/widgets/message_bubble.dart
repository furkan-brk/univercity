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
/// – Asymmetric border radius with sharp tail corner
/// – Read receipt icons (sent/delivered/read) for sender
/// – Optional reply quote block
/// – Constrained max width (75% of screen)
/// – Design system tokens throughout
class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final ChatMessage? replyTo;

  const MessageBubble({
    super.key,
    required this.message,
    this.replyTo,
  });

  @override
  Widget build(BuildContext context) {
    final isMe = message.isMe;
    final screenWidth = MediaQuery.of(context).size.width;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: screenWidth * 0.75),
        child: Container(
          margin: EdgeInsets.only(
            top: AppSpacing.xxs,
            bottom: AppSpacing.xxs,
            left: isMe ? 64 : 0,
            right: isMe ? 0 : 64,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: isMe ? AppColors.secondary : AppColors.surfaceElevated,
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
              // ── Reply quote ───────────────────────────────────────────
              if (replyTo != null) _ReplyQuote(replyTo: replyTo!, isMe: isMe),

              // ── Message text ──────────────────────────────────────────
              Text(
                message.text,
                style: AppTextStyles.bubbleText.copyWith(
                  color: isMe ? AppColors.textOnDark : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),

              // ── Time + read receipts ──────────────────────────────────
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
                    Icon(
                      _statusIcon(message.status),
                      size: 14,
                      color: message.status == MessageStatus.read
                          ? AppColors.accent
                          : AppColors.textOnDarkMuted,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  IconData _statusIcon(MessageStatus status) {
    switch (status) {
      case MessageStatus.sent:
        return Icons.check;
      case MessageStatus.delivered:
        return Icons.done_all;
      case MessageStatus.read:
        return Icons.done_all;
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
            replyTo.senderName ?? 'Kullanıcı',
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            replyTo.text,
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
