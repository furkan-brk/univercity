import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/clubs/controllers/club_controller.dart';
import 'package:unipp/features/clubs/models/club_model.dart';
import 'package:unipp/routes/app_routes.dart';
import 'package:unipp/shared/widgets/app_empty_state.dart';
import 'package:unipp/shared/widgets/skeleton_loader.dart';

class ClubsScreen extends StatelessWidget {
  const ClubsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ClubController>();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.darkText,
        elevation: 0,
        title: Text('Kulüpler', style: AppTextStyles.screenTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Get.toNamed(Routes.createClub),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.clubs.isEmpty) {
          return ListView.builder(
            itemCount: 4,
            itemBuilder: (_, __) => const ListTileSkeleton(),
          );
        }
        if (controller.errorMessage.value != null &&
            controller.clubs.isEmpty) {
          return AppEmptyState(
            icon: Icons.error_outline,
            title: controller.errorMessage.value!,
            onRefresh: () => controller.fetchClubs(),
            refreshLabel: 'Tekrar Dene',
          );
        }
        if (controller.clubs.isEmpty) {
          return AppEmptyState(
            icon: Icons.groups_outlined,
            title: 'Henüz kulüp yok',
            onRefresh: () => controller.fetchClubs(),
          );
        }
        return RefreshIndicator(
          onRefresh: () => controller.fetchClubs(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: controller.clubs.length,
            itemBuilder: (context, index) {
              return _ClubCard(club: controller.clubs[index]);
            },
          ),
        );
      }),
    );
  }
}

/// Graduated colour based on member count (az=gri, çok=mavi).
Color _memberCountColor(int count) {
  if (count >= 50) return AppColors.universityBlue;
  if (count >= 20) return AppColors.universityAccent;
  if (count >= 10) return AppColors.universityBlueBg;
  return AppColors.hintText;
}

class _ClubCard extends StatelessWidget {
  final Club club;
  const _ClubCard({required this.club});

  @override
  Widget build(BuildContext context) {
    final avatarRingColor = _memberCountColor(club.memberCount);
    final r = AppResponsive.of(context);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        side: const BorderSide(color: AppColors.cardBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        onTap: () => Get.toNamed(Routes.clubDetail, arguments: club.id),
        child: Padding(
          padding: EdgeInsets.all(r.cardPadding),
          child: Row(
            children: [
              // Avatar with border ring + shadow (story_widget pattern)
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.cardBg, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: avatarRingColor.withValues(alpha: 0.28),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: r.scale(28),
                  backgroundColor:
                      avatarRingColor.withValues(alpha: 0.15),
                  backgroundImage: club.logoUrl != null
                      ? NetworkImage(club.logoUrl!)
                      : null,
                  child: club.logoUrl == null
                      ? Text(
                          club.name.isNotEmpty
                              ? club.name[0].toUpperCase()
                              : '?',
                          style: AppTextStyles.h3.copyWith(
                            color: avatarRingColor,
                          ),
                        )
                      : null,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      club.name,
                      style: AppTextStyles.cardTitle.copyWith(fontSize: 15),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      club.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.cardSubtitle,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.people,
                            size: 14, color: AppColors.hintText),
                        AppSpacing.hXs,
                        Text(
                          '${club.memberCount} üye',
                          style: AppTextStyles.meta,
                        ),
                        if (club.isMember) ...[
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.success
                                  .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Üye',
                              style: AppTextStyles.smallLabel.copyWith(
                                color: AppColors.verified,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.hintText),
            ],
          ),
        ),
      ),
    );
  }
}
