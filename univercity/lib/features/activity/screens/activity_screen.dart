import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_gradients.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/activity/controllers/activity_controller.dart';
import 'package:unipp/features/activity/models/notification_model.dart';
import 'package:unipp/features/gamification/controllers/gamification_controller.dart';
import 'package:unipp/routes/app_routes.dart';
import 'package:unipp/shared/widgets/app_avatar.dart';
import 'package:unipp/shared/widgets/app_chip.dart';
import 'package:unipp/shared/widgets/app_empty_state.dart';

/// Nallagram-inspired Activity / Notifications screen.
/// -- Gradient stat cards (New Followers pink, Unfollowed purple)
/// -- Gamification row (Streak + Badges)
/// -- Suggestion list with follow button
/// -- Tab-filtered notification feed
class Activity extends StatelessWidget {
  const Activity({super.key});

  @override
  Widget build(BuildContext context) {
    // Lazy-init the controller if it exists; gracefully fall back if not bound yet
    final ctrl = Get.isRegistered<ActivityController>()
        ? Get.find<ActivityController>()
        : null;

    // Set Turkish locale for timeago
    timeago.setLocaleMessages('tr', timeago.TrMessages());

    return Scaffold(
      backgroundColor: AppColors.cardBg,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => ctrl?.refreshData(),
          child: ListView(
            children: [
              // -- Header -------------------------------------------------------
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Text(
                  'Aktivite',
                  style: AppTextStyles.screenTitle,
                ),
              ),

              // -- Stat Cards -- 2x2 grid (Nallagram elevation:30 gradient) -----
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  children: [
                    // Row 1: Follower stats
                    Row(
                      children: [
                        Expanded(
                          child: ctrl != null
                              ? Obx(() => _StatCard(
                                    title: 'Yeni Takipci',
                                    subtitle: 'Son 7 gun',
                                    value: ctrl.newFollowers.toString(),
                                    gradient: AppGradients.instagram,
                                    shadowColor: AppColors.primary,
                                  ))
                              : const _StatCard(
                                  title: 'Yeni Takipci',
                                  subtitle: 'Son 7 gun',
                                  value: '--',
                                  gradient: AppGradients.instagram,
                                  shadowColor: AppColors.primary,
                                ),
                        ),
                        Expanded(
                          child: ctrl != null
                              ? Obx(() => _StatCard(
                                    title: 'Takip Birakti',
                                    subtitle: 'Son 7 gun',
                                    value: ctrl.unfollowed.toString(),
                                    gradient: AppGradients.purpleDark,
                                    shadowColor: AppColors.followBlue,
                                  ))
                              : const _StatCard(
                                  title: 'Takip Birakti',
                                  subtitle: 'Son 7 gun',
                                  value: '--',
                                  gradient: AppGradients.purpleDark,
                                  shadowColor: AppColors.followBlue,
                                ),
                        ),
                      ],
                    ),
                    // Row 2: Gamification cards
                    const _GamificationStatRow(),
                  ],
                ),
              ),

              // -- Suggestions section title ------------------------------------
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Text(
                  'Taniyor Olabilecegin Kisiler',
                  style: AppTextStyles.sectionHeader,
                ),
              ),

              // -- Suggestions ---------------------------------------------------
              if (ctrl != null)
                Obx(() => Column(
                      children: ctrl.suggestions
                          .map((u) => _SuggestionTile(
                                username: u.username,
                                displayName: u.displayName,
                                universityName: u.universityName,
                                avatarUrl: u.avatarUrl,
                              ))
                          .toList(),
                    ))
              else
                ..._mockSuggestions,

              const SizedBox(height: 16),

              // -- Notification section divider ----------------------------------
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const Text(
                      'Bildirimler',
                      style: AppTextStyles.sectionHeader,
                    ),
                    const Spacer(),
                    if (ctrl != null)
                      Obx(() {
                        final count = ctrl.unreadCount;
                        if (count == 0) return const SizedBox.shrink();
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.followBlue,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$count yeni',
                            style: AppTextStyles.badge.copyWith(
                              fontSize: 11,
                              letterSpacing: 0,
                            ),
                          ),
                        );
                      }),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // -- Tab chips (filter) --------------------------------------------
              if (ctrl != null)
                Obx(() => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            AppChip(
                              label: 'Tumu',
                              isSelected: ctrl.activeTab.value == 'all',
                              onTap: () => ctrl.switchTab('all'),
                            ),
                            const SizedBox(width: 8),
                            AppChip(
                              label: 'Begeniler',
                              isSelected: ctrl.activeTab.value == 'like',
                              onTap: () => ctrl.switchTab('like'),
                            ),
                            const SizedBox(width: 8),
                            AppChip(
                              label: 'Yorumlar',
                              isSelected: ctrl.activeTab.value == 'comment',
                              onTap: () => ctrl.switchTab('comment'),
                            ),
                            const SizedBox(width: 8),
                            AppChip(
                              label: 'Takipler',
                              isSelected: ctrl.activeTab.value == 'follow',
                              onTap: () => ctrl.switchTab('follow'),
                            ),
                          ],
                        ),
                      ),
                    )),

              const SizedBox(height: 8),

              // -- Notification feed ---------------------------------------------
              if (ctrl != null)
                Obx(() {
                  if (ctrl.notificationsLoading.value &&
                      ctrl.notifications.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (ctrl.notificationsError.value != null &&
                      ctrl.notifications.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: AppEmptyState(
                        icon: Icons.error_outline,
                        title: 'Bildirimler yuklenemedi',
                        onRefresh: () => ctrl.refreshData(),
                        refreshLabel: 'Tekrar Dene',
                      ),
                    );
                  }
                  if (ctrl.filteredNotifications.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: AppEmptyState(
                        icon: Icons.notifications_none_rounded,
                        title: _emptyMessage(ctrl.activeTab.value),
                      ),
                    );
                  }
                  return Column(
                    children: ctrl.filteredNotifications
                        .map((n) => _NotificationTile(
                              notification: n,
                              onTap: () => _onNotificationTap(ctrl, n),
                            ))
                        .toList(),
                  );
                }),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  static String _emptyMessage(String tab) {
    switch (tab) {
      case 'like':
        return 'Henuz begeni bildirimi yok';
      case 'comment':
        return 'Henuz yorum bildirimi yok';
      case 'follow':
        return 'Henuz takip bildirimi yok';
      default:
        return 'Henuz bildirim yok';
    }
  }

  static void _onNotificationTap(
      ActivityController ctrl, AppNotification n) {
    // Mark as read
    if (!n.isRead) {
      ctrl.markAsRead(n.id);
    }
    // Navigate to relevant screen
    switch (n.type) {
      case NotificationType.like:
      case NotificationType.comment:
      case NotificationType.mention:
        if (n.targetId != null) {
          Get.toNamed(AppRoutes.postDetail, arguments: n.targetId);
        }
        break;
      case NotificationType.follow:
        Get.toNamed(AppRoutes.userProfile, arguments: n.actorId);
        break;
      case NotificationType.eventInvite:
        if (n.targetId != null) {
          Get.toNamed(AppRoutes.eventDetail, arguments: n.targetId);
        }
        break;
    }
  }

  // Placeholder suggestions until real data loads
  static final List<Widget> _mockSuggestions = [
    ('Ahmet Yilmaz', 'Istanbul Universitesi'),
    ('Ayse Kaya', 'ODTU'),
    ('Mehmet Demir', 'Bogazici'),
    ('Zeynep Celik', 'Hacettepe'),
    ('Emre Sahin', 'Ankara Universitesi'),
    ('Fatma Arslan', 'ITU'),
  ]
      .map((e) => _SuggestionTile(
            username: e.$1.toLowerCase().replaceAll(' ', '_'),
            displayName: e.$1,
            universityName: e.$2,
            avatarUrl: null,
          ))
      .toList();
}

// -- Notification tile ----------------------------------------------------------
class _NotificationTile extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onTap;

  const _NotificationTile({
    required this.notification,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: notification.isRead ? AppColors.cardBg : AppColors.universityBlueBg,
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
                    timeago.format(notification.createdAt, locale: 'tr'),
                    style: AppTextStyles.timestamp.copyWith(
                      color: AppColors.hintText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Right side: unread dot or follow-back button or thumbnail
            _buildTrailing(),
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

  Widget _buildTrailing() {
    // Follow-back button for follow notifications
    if (notification.type == NotificationType.follow) {
      return _FollowBackButton(actorId: notification.actorId);
    }

    // Unread dot for unread notifications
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

// -- Follow-back button (local state toggle) ------------------------------------
class _FollowBackButton extends StatefulWidget {
  final String actorId;

  const _FollowBackButton({required this.actorId});

  @override
  State<_FollowBackButton> createState() => _FollowBackButtonState();
}

class _FollowBackButtonState extends State<_FollowBackButton> {
  bool _following = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _following = !_following),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: _following ? AppColors.inputFill : AppColors.followBlue,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          _following ? 'Takip Ediliyor' : 'Takip Et',
          style: AppTextStyles.followButton.copyWith(
            color: _following ? AppColors.black : AppColors.white,
          ),
        ),
      ),
    );
  }
}

// -- Gradient stat card ---------------------------------------------------------
class _StatCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String value;
  final Gradient gradient;
  final Color shadowColor;

  const _StatCard({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.gradient,
    required this.shadowColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.fromLTRB(10, 20, 8, 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 30,
      shadowColor: shadowColor,
      child: Container(
        height: 101,
        padding: const EdgeInsets.fromLTRB(15, 20, 30, 15),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppTextStyles.statCardTitle,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: AppTextStyles.statCardSubtitle,
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: AppTextStyles.statCardValue,
            ),
          ],
        ),
      ),
    );
  }
}

// -- Gamification stat row (Streak + Badges) ------------------------------------
class _GamificationStatRow extends StatelessWidget {
  const _GamificationStatRow();

  @override
  Widget build(BuildContext context) {
    GamificationController? gCtrl;
    try {
      gCtrl = Get.find<GamificationController>();
    } catch (_) {
      gCtrl = null;
    }

    if (gCtrl == null) {
      return Row(
        children: [
          Expanded(child: _buildStreakCard('--', '--')),
          Expanded(child: _buildBadgesCard('--')),
        ],
      );
    }

    return Obx(() {
      final pts = gCtrl!.points.value;
      final earnedCount = gCtrl.badges.where((b) => b.isEarned).length;

      // Streak: TODO -- backend'den gelecek; simdilik totalPoints'ten mock hesap
      final streakDays =
          pts != null ? ((pts.totalPoints ~/ 50).clamp(0, 30)) : 0;
      final streakLabel = streakDays > 0 ? '$streakDays gun' : '--';

      return Row(
        children: [
          Expanded(child: _buildStreakCard(streakLabel, 'Aktif seri')),
          Expanded(
            child: GestureDetector(
              onTap: () => Get.toNamed(AppRoutes.badges),
              child: _buildBadgesCard(
                gCtrl.badgesLoading.value ? '...' : '$earnedCount rozet',
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildStreakCard(String value, String subtitle) {
    return Card(
      margin: const EdgeInsets.fromLTRB(10, 0, 8, 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 30,
      shadowColor: Colors.teal,
      child: Container(
        height: 90,
        padding: const EdgeInsets.fromLTRB(15, 16, 12, 14),
        decoration: BoxDecoration(
          gradient: AppGradients.streak,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.local_fire_department,
                    color: AppColors.textOnPrimary, size: 14),
                const SizedBox(width: 4),
                Text(
                  'Haftalik Seri',
                  style: AppTextStyles.statCardTitle.copyWith(fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: AppTextStyles.statCardSubtitle,
            ),
            const Spacer(),
            Text(
              value,
              style: AppTextStyles.statCardValueSm,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadgesCard(String value) {
    return Card(
      margin: const EdgeInsets.fromLTRB(8, 0, 10, 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 30,
      shadowColor: Colors.amber,
      child: Container(
        height: 90,
        padding: const EdgeInsets.fromLTRB(15, 16, 12, 14),
        decoration: BoxDecoration(
          gradient: AppGradients.badges,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.military_tech_rounded,
                    color: AppColors.textOnPrimary, size: 14),
                const SizedBox(width: 4),
                Text(
                  'Kazanilan',
                  style: AppTextStyles.statCardTitle.copyWith(fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 3),
            const Text(
              'Toplam rozet',
              style: AppTextStyles.statCardSubtitle,
            ),
            const Spacer(),
            Text(
              value,
              style: AppTextStyles.statCardValueSm,
            ),
          ],
        ),
      ),
    );
  }
}

// -- Suggestion tile ------------------------------------------------------------
class _SuggestionTile extends StatefulWidget {
  final String username;
  final String displayName;
  final String? universityName;
  final String? avatarUrl;

  const _SuggestionTile({
    required this.username,
    required this.displayName,
    this.universityName,
    this.avatarUrl,
  });

  @override
  State<_SuggestionTile> createState() => _SuggestionTileState();
}

class _SuggestionTileState extends State<_SuggestionTile> {
  bool _following = false;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () =>
          Get.toNamed(AppRoutes.userProfile, arguments: widget.username),
      leading: AppAvatar(
        url: widget.avatarUrl,
        displayName: widget.displayName,
        radius: 24,
      ),
      title: Text(
        widget.displayName,
        style: AppTextStyles.username,
      ),
      subtitle: widget.universityName != null
          ? Row(
              children: [
                const Icon(Icons.school, size: 12, color: AppColors.universityBlue),
                const SizedBox(width: 4),
                Text(
                  widget.universityName!,
                  style: AppTextStyles.universityLabel,
                ),
              ],
            )
          : null,
      trailing: GestureDetector(
        onTap: () => setState(() => _following = !_following),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: _following ? AppColors.inputFill : AppColors.followBlue,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            _following ? 'Takip Ediliyor' : 'Takip Et',
            style: AppTextStyles.followButton.copyWith(
              color: _following ? AppColors.black : AppColors.white,
            ),
          ),
        ),
      ),
    );
  }
}
