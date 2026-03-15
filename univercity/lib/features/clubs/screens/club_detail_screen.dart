import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_animations.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_gradients.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_shadows.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/clubs/controllers/club_controller.dart';
import 'package:unipp/features/clubs/models/club_model.dart';
import 'package:unipp/shared/widgets/app_avatar.dart';
import 'package:unipp/shared/widgets/app_empty_state.dart';
import 'package:unipp/shared/widgets/app_loading_indicator.dart';

/// Nallagram-inspired Club Detail.
/// – Join/Leave button: pink→redAccent→orange gradient pill (create_screen pattern)
/// – Member tile: gradient ring avatar + role badge colours
///   admin/leader = AppColors.warning (amber), others = AppColors.universityAccent (blue)
/// – HapticFeedback.mediumImpact() on join/leave
class ClubDetailScreen extends StatefulWidget {
  const ClubDetailScreen({super.key});

  @override
  State<ClubDetailScreen> createState() => _ClubDetailScreenState();
}

class _ClubDetailScreenState extends State<ClubDetailScreen> {
  final _controller = Get.find<ClubController>();

  @override
  void initState() {
    super.initState();
    final clubId = Get.arguments as String?;
    if (clubId != null) {
      _controller.fetchClub(clubId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cardBg,
      appBar: AppBar(
        backgroundColor: AppColors.cardBg,
        elevation: 0,
        title: Obx(() => Text(
              _controller.selectedClub.value?.name ?? 'Kulüp Detay',
              style: AppTextStyles.h4,
            )),
        iconTheme: const IconThemeData(color: AppColors.darkText),
      ),
      body: Obx(() {
        final club = _controller.selectedClub.value;
        if (_controller.isLoading.value && club == null) {
          return const AppLoadingIndicator();
        }
        if (club == null) {
          return const AppEmptyState(
            icon: Icons.groups_outlined,
            title: 'Kulüp bulunamadı',
          );
        }
        return SingleChildScrollView(
          padding: AppSpacing.screenAll,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(club),
              AppSpacing.vXxl,
              Text(
                'Hakkında',
                style: AppTextStyles.h5,
              ),
              AppSpacing.vSm,
              Text(
                club.description,
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
              AppSpacing.vXxl,
              _buildMembersSection(),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildHeader(Club club) {
    final r = AppResponsive.of(context);
    return Center(
      child: Column(
        children: [
          // Avatar with gradient ring
          Container(
            width: r.scale(104),
            height: r.scale(104),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.full),
              gradient: AppGradients.storyUnviewed,
              boxShadow: AppShadows.colored(AppColors.primary),
            ),
            padding: const EdgeInsets.all(3),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              padding: const EdgeInsets.all(2),
              child: AppAvatar(
                radius: r.scale(46),
                url: club.logoUrl,
                displayName: club.name,
                bgColor: AppColors.universityBlueBg,
              ),
            ),
          ),
          AppSpacing.vMd,
          Text(
            club.name,
            style: AppTextStyles.h2,
          ),
          AppSpacing.vSm,
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.people, size: 16, color: AppColors.subtitleText),
              AppSpacing.hXs,
              Text(
                '${club.memberCount} üye',
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.iconDefault,
                ),
              ),
            ],
          ),
          AppSpacing.vLg,
          // Join/Leave gradient pill button
          SizedBox(
            width: r.scale(200),
            height: r.scale(48),
            child: GestureDetector(
              onTap: () {
                HapticFeedback.mediumImpact();
                if (club.isMember) {
                  _controller.leaveClub(club.id);
                } else {
                  _controller.joinClub(club.id);
                }
              },
              child: AnimatedContainer(
                duration: AppAnimations.normal,
                decoration: BoxDecoration(
                  gradient: club.isMember
                      ? LinearGradient(
                          colors: [
                            AppColors.cardBorder,
                            AppColors.disabledBg,
                          ],
                        )
                      : AppGradients.instagram,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  boxShadow: club.isMember
                      ? AppShadows.none
                      : AppShadows.colored(AppColors.primary),
                ),
                child: Center(
                  child: Text(
                    club.isMember ? 'Ayrıl' : 'Katıl',
                    style: AppTextStyles.buttonLabel.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: club.isMember
                          ? AppColors.error
                          : AppColors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMembersSection() {
    return Obx(() {
      final members = _controller.members;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Üyeler',
                style: AppTextStyles.h5,
              ),
              Text(
                '${members.length}',
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.subtitleText,
                ),
              ),
            ],
          ),
          AppSpacing.vMd,
          ...members.map((m) => _MemberTile(member: m)),
        ],
      );
    });
  }
}

// ── Role colour helpers ───────────────────────────────────────────────────────
Color _roleFgColor(String role) {
  switch (role.toLowerCase()) {
    case 'admin':
    case 'leader':
      return AppColors.warning;
    default:
      return AppColors.universityAccent;
  }
}

Color _roleBgColor(String role) =>
    _roleFgColor(role).withValues(alpha: 0.14);

// ── Member tile — gradient ring + role badge ──────────────────────────────────
class _MemberTile extends StatelessWidget {
  final ClubMember member;
  const _MemberTile({required this.member});

  @override
  Widget build(BuildContext context) {
    final ringColor = _roleFgColor(member.role);
    final r = AppResponsive.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          // Gradient ring avatar
          Container(
            width: r.scale(44),
            height: r.scale(44),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [ringColor, ringColor.withValues(alpha: 0.5)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              boxShadow: [
                BoxShadow(
                  color: ringColor.withValues(alpha: 0.2),
                  blurRadius: 6,
                  spreadRadius: 1,
                ),
              ],
            ),
            padding: const EdgeInsets.all(2),
            child: Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.cardBg,
              ),
              padding: const EdgeInsets.all(1.5),
              child: AppAvatar(
                url: member.avatarUrl,
                displayName: member.username,
                bgColor: AppColors.cardBorder,
              ),
            ),
          ),
          AppSpacing.hMd,
          Expanded(
            child: Text(
              member.username,
              style: AppTextStyles.h6,
            ),
          ),
          // Role badge — amber for admin/leader, blue for others
          if (member.role != 'member')
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _roleBgColor(member.role),
                borderRadius: BorderRadius.circular(AppRadius.xs),
              ),
              child: Text(
                member.role,
                style: AppTextStyles.smallLabel.copyWith(
                  color: _roleFgColor(member.role),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
