import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/activity/models/notification_model.dart';
import 'package:unipp/shared/widgets/app_avatar.dart';

/// Unified notification tile for the activity screen.
///
/// Displays notification actor, message, timestamp, and trailing widget
/// (follow-back button, unread dot, or thumbnail).
///
/// ```dart
/// AppNotificationTile(
///   notification: notification,
///   onTap: () => _handleTap(notification),
///   trailing: AppFollowButton(isFollowing: false, onTap: () {}),
/// )
/// ```
class AppNotificationTile extends StatelessWidget {
  /// The notification data to display.
  final AppNotification notification;

  /// Called when the tile is tapped.
  final VoidCallback onTap;

  /// Custom trailing widget. If null, shows an unread dot for unread notifications.
  final Widget? trailing;

  /// Locale for timeago formatting. Defaults to 'tr'.
  final String locale;

  const AppNotificationTile({
    super.key,
    required this.notification,
    required this.onTap,
    this.trailing,
    this.locale = 'tr',
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: notification.isRead
              ? AppColors.cardBg
              : AppColors.universityBlueBg,
          border: const Border(
            bottom: BorderSide(color: AppColors.inputFill, width: 0.5),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar
            AppAvatar(
              url: notification.actorAvatar,
              displayName: notification.actorName,
              radius: 24,
              bgColor: _avatarColor(notification.type),
            ),
            const SizedBox(width: 12),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildMessage(),
                  const SizedBox(height: 4),
                  Text(
                    timeago.format(notification.createdAt, locale: locale),
                    style: AppTextStyles.timestamp.copyWith(
                      color: AppColors.hintText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Trailing
            trailing ?? _buildDefaultTrailing(),
          ],
        ),
      ),
    );
  }

  Widget _buildMessage() {
    const actorStyle = AppTextStyles.notifActor;
    final bodyStyle = AppTextStyles.notifBody;

    String icon;
    String message;

    switch (notification.type) {
      case NotificationType.like:
        icon = '\u{1F44D}';
        message = ' gonderini begendi';
        break;
      case NotificationType.comment:
        icon = '\u{1F4AC}';
        message = notification.targetPreview != null
            ? ' gonderine yorum yapti: ${notification.targetPreview}'
            : ' gonderine yorum yapti';
        break;
      case NotificationType.follow:
        icon = '\u{1F464}';
        message = ' seni takip etmeye basladi';
        break;
      case NotificationType.mention:
        icon = '\u{1F4CC}';
        message = notification.targetPreview != null
            ? ' senden bahsetti: ${notification.targetPreview}'
            : ' senden bahsetti';
        break;
      case NotificationType.eventInvite:
        icon = '\u{1F4C5}';
        message = notification.targetPreview != null
            ? ' seni etkinlige davet etti: ${notification.targetPreview}'
            : ' seni etkinlige davet etti';
        break;
    }

    return RichText(
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        children: [
          TextSpan(text: '$icon ', style: const TextStyle(fontSize: 14)),
          TextSpan(text: notification.actorName, style: actorStyle),
          TextSpan(text: message, style: bodyStyle),
        ],
      ),
    );
  }

  Widget _buildDefaultTrailing() {
    if (!notification.isRead) {
      return Container(
        width: 8,
        height: 8,
        margin: const EdgeInsets.only(top: 6),
        decoration: const BoxDecoration(
          color: AppColors.followBlue,
          shape: BoxShape.circle,
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Color _avatarColor(NotificationType type) {
    switch (type) {
      case NotificationType.like:
        return AppColors.notifLike;
      case NotificationType.comment:
        return AppColors.notifComment;
      case NotificationType.follow:
        return AppColors.notifFollow;
      case NotificationType.mention:
        return AppColors.notifMention;
      case NotificationType.eventInvite:
        return AppColors.notifEvent;
    }
  }
}
