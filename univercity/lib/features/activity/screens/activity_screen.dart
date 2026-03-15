import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_gradients.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/activity/controllers/activity_controller.dart';
import 'package:unipp/features/activity/models/notification_model.dart';
import 'package:unipp/routes/app_routes.dart';
import 'package:unipp/shared/widgets/app_chip.dart';
import 'package:unipp/shared/widgets/app_empty_state.dart';
import 'package:unipp/shared/widgets/app_follow_button.dart';
import 'package:unipp/shared/widgets/app_loading_indicator.dart';
import 'package:unipp/shared/widgets/app_notification_tile.dart';
import 'package:unipp/shared/widgets/app_section_header.dart';
import 'package:unipp/shared/widgets/app_stat_card.dart';
import 'package:unipp/shared/widgets/app_user_tile.dart';

/// Nallagram-inspired Activity / Notifications screen.
/// -- Gradient stat cards (New Followers pink, Unfollowed purple)
/// -- Suggestion list with follow button
/// -- Tab-filtered notification feed
class Activity extends StatelessWidget {
  const Activity({super.key});

  static bool _timeagoInitialized = false;

  @override
  Widget build(BuildContext context) {
    // Lazy-init the controller if it exists; gracefully fall back if not bound yet
    final ctrl = Get.isRegistered<ActivityController>()
        ? Get.find<ActivityController>()
        : null;

    // Set Turkish locale for timeago (once)
    if (!_timeagoInitialized) {
      timeago.setLocaleMessages('tr', timeago.TrMessages());
      _timeagoInitialized = true;
    }

    return Scaffold(
      backgroundColor: AppColors.cardBg,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => ctrl?.refreshData(),
          child: ListView(
            children: [
              // -- Header -------------------------------------------------------
              Builder(builder: (context) {
                final r = AppResponsive.of(context);
                return Padding(
                  padding: EdgeInsets.fromLTRB(r.screenPadding, r.screenPadding, r.screenPadding, 0),
                  child: Text(
                    'Aktivite',
                    style: AppTextStyles.screenTitle,
                  ),
                );
              }),

              // -- Stat Cards -- 2x2 grid (AppStatCard shared widget) -----------
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  children: [
                    // Row 1: Follower stats
                    Row(
                      children: [
                        Expanded(
                          child: ctrl != null
                              ? Obx(() => AppStatCard(
                                    title: 'Yeni Takipçi',
                                    subtitle: 'Son 7 gün',
                                    value: ctrl.newFollowers.toString(),
                                    gradient: AppGradients.instagram,
                                    shadowColor: AppColors.primary,
                                  ))
                              : const AppStatCard(
                                  title: 'Yeni Takipçi',
                                  subtitle: 'Son 7 gün',
                                  value: '--',
                                  gradient: AppGradients.instagram,
                                  shadowColor: AppColors.primary,
                                ),
                        ),
                        Expanded(
                          child: ctrl != null
                              ? Obx(() => AppStatCard(
                                    title: 'Takip Bıraktı',
                                    subtitle: 'Son 7 gün',
                                    value: ctrl.unfollowed.toString(),
                                    gradient: AppGradients.purpleDark,
                                    shadowColor: AppColors.followBlue,
                                  ))
                              : const AppStatCard(
                                  title: 'Takip Bıraktı',
                                  subtitle: 'Son 7 gün',
                                  value: '--',
                                  gradient: AppGradients.purpleDark,
                                  shadowColor: AppColors.followBlue,
                                ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // -- Suggestions section title ------------------------------------
              const AppSectionHeader(title: 'Tanıyor Olabileceğin Kişiler'),

              // -- Suggestions (AppUserTile shared widget) ----------------------
              if (ctrl != null)
                Obx(() => Column(
                      children: ctrl.suggestions
                          .map((u) => _buildSuggestionTile(u))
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
                              label: 'Tümü',
                              isSelected: ctrl.activeTab.value == 'all',
                              onTap: () => ctrl.switchTab('all'),
                            ),
                            const SizedBox(width: 8),
                            AppChip(
                              label: 'Beğeniler',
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

              // -- Notification feed (AppNotificationTile shared widget) ---------
              if (ctrl != null)
                Obx(() {
                  if (ctrl.notificationsLoading.value &&
                      ctrl.notifications.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: AppLoadingIndicator(),
                    );
                  }
                  if (ctrl.notificationsError.value != null &&
                      ctrl.notifications.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: AppEmptyState(
                        icon: Icons.error_outline,
                        title: 'Bildirimler yüklenemedi',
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
                        .map((n) => AppNotificationTile(
                              notification: n,
                              onTap: () => _onNotificationTap(ctrl, n),
                              trailing: n.type == NotificationType.follow
                                  ? _FollowBackButtonWrapper(
                                      actorId: n.actorId)
                                  : null,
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

  /// Build a suggestion tile using the shared AppUserTile widget.
  static Widget _buildSuggestionTile(dynamic u) {
    return _SuggestionTileWrapper(
      username: u.username,
      displayName: u.displayName,
      universityName: u.universityName,
      avatarUrl: u.avatarUrl,
    );
  }

  static String _emptyMessage(String tab) {
    switch (tab) {
      case 'like':
        return 'Henüz beğeni bildirimi yok';
      case 'comment':
        return 'Henüz yorum bildirimi yok';
      case 'follow':
        return 'Henüz takip bildirimi yok';
      default:
        return 'Henüz bildirim yok';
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
    ('Ahmet Yılmaz', 'İstanbul Üniversitesi'),
    ('Ayşe Kaya', 'ODTÜ'),
    ('Mehmet Demir', 'Boğaziçi'),
    ('Zeynep Çelik', 'Hacettepe'),
    ('Emre Şahin', 'Ankara Üniversitesi'),
    ('Fatma Arslan', 'İTÜ'),
  ]
      .map((e) => _SuggestionTileWrapper(
            username: e.$1.toLowerCase().replaceAll(' ', '_'),
            displayName: e.$1,
            universityName: e.$2,
            avatarUrl: null,
          ))
      .toList();
}

// -- Follow-back button wrapper (manages local follow state) -------------------
class _FollowBackButtonWrapper extends StatefulWidget {
  final String actorId;
  const _FollowBackButtonWrapper({required this.actorId});

  @override
  State<_FollowBackButtonWrapper> createState() =>
      _FollowBackButtonWrapperState();
}

class _FollowBackButtonWrapperState extends State<_FollowBackButtonWrapper> {
  bool _following = false;

  @override
  Widget build(BuildContext context) {
    return AppFollowButton(
      isFollowing: _following,
      onTap: () => setState(() => _following = !_following),
      compact: true,
    );
  }
}

// -- Suggestion tile wrapper (manages local follow state) ----------------------
class _SuggestionTileWrapper extends StatefulWidget {
  final String username;
  final String displayName;
  final String? universityName;
  final String? avatarUrl;

  const _SuggestionTileWrapper({
    required this.username,
    required this.displayName,
    this.universityName,
    this.avatarUrl,
  });

  @override
  State<_SuggestionTileWrapper> createState() =>
      _SuggestionTileWrapperState();
}

class _SuggestionTileWrapperState extends State<_SuggestionTileWrapper> {
  bool _following = false;

  @override
  Widget build(BuildContext context) {
    return AppUserTile(
      displayName: widget.displayName,
      username: widget.username,
      universityName: widget.universityName,
      avatarUrl: widget.avatarUrl,
      trailing: AppFollowButton(
        isFollowing: _following,
        onTap: () => setState(() => _following = !_following),
      ),
    );
  }
}

