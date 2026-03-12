import 'package:flutter/material.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/shared/widgets/app_avatar.dart';

/// Unified conversation list tile for chat screens.
///
/// Displays avatar (with optional online indicator), participant name,
/// last message preview, timestamp, and unread badge.
///
/// ```dart
/// AppConversationTile(
///   participantName: 'Ahmet Yılmaz',
///   participantAvatar: 'https://...',
///   lastMessage: 'Merhaba!',
///   lastMessageTime: DateTime.now(),
///   unreadCount: 3,
///   isOnline: true,
///   onTap: () => openChat(),
/// )
/// ```
class AppConversationTile extends StatelessWidget {
  /// Display name of the conversation participant.
  final String participantName;

  /// Optional avatar URL.
  final String? participantAvatar;

  /// Last message preview text.
  final String? lastMessage;

  /// Timestamp of the last message.
  final DateTime? lastMessageTime;

  /// Number of unread messages. 0 means no badge shown.
  final int unreadCount;

  /// Whether the participant is currently online.
  final bool isOnline;

  /// Called when the tile is tapped.
  final VoidCallback? onTap;

  /// Avatar radius. Defaults to 26.
  final double avatarRadius;

  const AppConversationTile({
    super.key,
    required this.participantName,
    this.participantAvatar,
    this.lastMessage,
    this.lastMessageTime,
    this.unreadCount = 0,
    this.isOnline = false,
    this.onTap,
    this.avatarRadius = 26,
  });

  @override
  Widget build(BuildContext context) {
    final hasUnread = unreadCount > 0;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            // ── Avatar with online indicator ──
            Stack(
              children: [
                AppAvatar(
                  url: participantAvatar,
                  displayName: participantName,
                  radius: avatarRadius,
                ),
                if (isOnline)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: AppColors.online,
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: AppColors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: AppSpacing.md),

            // ── Name + last message ──
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    participantName,
                    style: AppTextStyles.h6.copyWith(
                      fontSize: 15,
                      fontWeight:
                          hasUnread ? FontWeight.w700 : FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    lastMessage ?? 'Henuz mesaj yok',
                    style: AppTextStyles.bodySm.copyWith(
                      color: hasUnread
                          ? AppColors.bodyText
                          : AppColors.textSecondary,
                      fontWeight:
                          hasUnread ? FontWeight.w500 : FontWeight.w400,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // ── Time + unread badge ──
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatTime(lastMessageTime),
                  style: AppTextStyles.timestamp.copyWith(
                    color: hasUnread
                        ? AppColors.primary
                        : AppColors.textTertiary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                if (hasUnread)
                  Container(
                    constraints: const BoxConstraints(minWidth: 20),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$unreadCount',
                      style: AppTextStyles.smallLabel.copyWith(
                        color: AppColors.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime? time) {
    if (time == null) return '';
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inMinutes < 1) return 'Simdi';
    if (diff.inMinutes < 60) return '${diff.inMinutes}dk';
    if (diff.inHours < 24) return '${diff.inHours}sa';
    if (diff.inDays < 7) return '${diff.inDays}g';
    return '${time.day}.${time.month}';
  }
}
