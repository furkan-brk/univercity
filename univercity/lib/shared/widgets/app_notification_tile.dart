import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/activity/models/notification_model.dart';
import 'package:unipp/shared/widgets/app_avatar.dart';

/// Unified notification tile for the activity screen.
///
/// Responsive — avatar radius, padding, icon sizes, and spacing scale
/// via [AppResponsive]. Works harmoniously with [AppAvatar] and [AppFollowButton].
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
    final r = AppResponsive.of(context);

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: r.screenPadding,
          vertical: r.scale(AppSpacing.md),
        ),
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
            // Avatar — radius scales with screen
            AppAvatar(
              url: notification.actorAvatar,
              displayName: notification.actorName,
              radius: r.scale(24),
              bgColor: _avatarColor(notification.type),
            ),
            SizedBox(width: r.scale(AppSpacing.md)),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildMessage(context, r),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    timeago.format(notification.createdAt, locale: locale),
                    style: AppTextStyles.timestamp.copyWith(
                      color: AppColors.hintText,
                      fontSize: r.sp(AppTextStyles.timestamp.fontSize ?? 11),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: r.scale(AppSpacing.sm)),
            // Trailing
            trailing ?? _buildDefaultTrailing(r),
          ],
        ),
      ),
    );
  }

  Widget _buildMessage(BuildContext context, AppResponsive r) {
    final actorStyle = AppTextStyles.notifActor.copyWith(
      fontSize: r.sp(AppTextStyles.notifActor.fontSize ?? 13),
    );
    final bodyStyle = AppTextStyles.notifBody.copyWith(
      fontSize: r.sp(AppTextStyles.notifBody.fontSize ?? 13),
    );

    String icon;
    String message;

    switch (notification.type) {
      case NotificationType.like:
        icon = '\u{1F44D}';
        message = ' gönderini beğendi';
        break;
      case NotificationType.comment:
        icon = '\u{1F4AC}';
        message = notification.targetPreview != null
            ? ' gönderine yorum yaptı: ${notification.targetPreview}'
            : ' gönderine yorum yaptı';
        break;
      case NotificationType.follow:
        icon = '\u{1F464}';
        message = ' seni takip etmeye başladı';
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
            ? ' seni etkinliğe davet etti: ${notification.targetPreview}'
            : ' seni etkinliğe davet etti';
        break;
    }

    return RichText(
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textScaler: MediaQuery.textScalerOf(context),
      text: TextSpan(
        children: [
          TextSpan(text: '$icon ', style: TextStyle(fontSize: r.sp(14))),
          TextSpan(text: notification.actorName, style: actorStyle),
          TextSpan(text: message, style: bodyStyle),
        ],
      ),
    );
  }

  Widget _buildDefaultTrailing(AppResponsive r) {
    if (!notification.isRead) {
      return Container(
        width: r.scale(8),
        height: r.scale(8),
        margin: EdgeInsets.only(top: r.scale(6)),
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
