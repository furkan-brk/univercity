import 'package:flutter/material.dart' hide Badge;
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/gamification/controllers/gamification_controller.dart';
import 'package:unipp/features/gamification/models/gamification_model.dart';
import 'package:unipp/shared/widgets/app_back_button.dart';
import 'package:unipp/shared/widgets/app_empty_state.dart';

class BadgesScreen extends StatefulWidget {
  const BadgesScreen({super.key});

  @override
  State<BadgesScreen> createState() => _BadgesScreenState();
}

class _BadgesScreenState extends State<BadgesScreen> {
  final _controller = Get.find<GamificationController>();

  @override
  void initState() {
    super.initState();
    _controller.fetchBadges();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.darkText,
        elevation: 0,
        leading: const AppBackButton(),
        title: Text('Rozetler', style: AppTextStyles.screenTitle),
        centerTitle: true,
      ),
      body: Obx(() {
        // ── Error state ──────────────────────────────────────────────
        if (_controller.badgesError.value != null) {
          return _buildError(
            _controller.badgesError.value!,
            onRetry: _controller.fetchBadges,
          );
        }

        if (_controller.badgesLoading.value) {
          return _buildShimmer();
        }

        if (_controller.badges.isEmpty) {
          return _buildEmpty();
        }

        return RefreshIndicator(
          onRefresh: _controller.fetchBadges,
          child: LayoutBuilder(builder: (context, _) {
            final r = AppResponsive.of(context);
            return GridView.builder(
            padding: EdgeInsets.all(r.screenPadding),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: r.gridColumns(minExtent: 110),
              childAspectRatio: 0.8,
              crossAxisSpacing: r.scale(12),
              mainAxisSpacing: r.scale(12),
            ),
            itemCount: _controller.badges.length,
            itemBuilder: (context, index) {
              final badge = _controller.badges[index];
              return _BadgeCard(
                badge: badge,
                onTap: () => _showBadgeDetail(context, badge),
              );
            },
          );
          }),
        );
      }),
    );
  }

  void _showBadgeDetail(BuildContext context, Badge badge) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.chip)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: badge.isEarned
                      ? AppColors.warning.withValues(alpha: 0.15)
                      : AppColors.shimmerBase,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  badge.displayIcon,
                  size: 40,
                  color: badge.isEarned
                      ? AppColors.warning
                      : AppColors.hintText,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                badge.name,
                style: AppTextStyles.h4,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                badge.description,
                style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.iconDefault),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              if (!badge.isEarned) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: badge.progressRatio,
                    backgroundColor: AppColors.disabledBg,
                    valueColor:
                        const AlwaysStoppedAnimation(AppColors.warning),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${badge.currentProgress} / ${badge.criteriaValue}',
                  style: AppTextStyles.bodySm.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.iconDefault,
                  ),
                ),
              ] else ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(
                        color: AppColors.success.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle,
                          size: 16, color: AppColors.verified),
                      const SizedBox(width: 6),
                      Text(
                        'Kazanıldı!',
                        style: AppTextStyles.bodySm.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.verified,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Get.back(),
                child: const Text('Kapat'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Error widget ───────────────────────────────────────────────────────
  Widget _buildError(String message, {required VoidCallback onRetry}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off_rounded,
                size: 48, color: AppColors.iconLight),
            const SizedBox(height: 16),
            Text(
              message,
              style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.iconDefault),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Tekrar Dene'),
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppRadius.xs + 2)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Shimmer loading ────────────────────────────────────────────────────
  Widget _buildShimmer() {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: LayoutBuilder(builder: (context, _) {
        final r = AppResponsive.of(context);
        return GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(r.screenPadding),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: r.gridColumns(minExtent: 110),
          childAspectRatio: 0.8,
          crossAxisSpacing: r.scale(12),
          mainAxisSpacing: r.scale(12),
        ),
        itemCount: 9,
        itemBuilder: (context, index) => Container(
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(AppRadius.searchBar),
          ),
        ),
      );
      }),
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: AppEmptyState(
        icon: Icons.military_tech_outlined,
        title: 'Henüz rozet yok',
        subtitle: 'Aktivitelerinle rozetler kazan!',
      ),
    );
  }
}

class _BadgeCard extends StatelessWidget {
  final Badge badge;
  final VoidCallback onTap;

  const _BadgeCard({required this.badge, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        // Kazanılmamış rozetler belirgin şekilde soluk görünür
        opacity: badge.isEarned ? 1.0 : 0.45,
        child: Container(
          decoration: BoxDecoration(
            color: badge.isEarned ? AppColors.cardBg : AppColors.shimmerBase,
            borderRadius: BorderRadius.circular(AppRadius.searchBar),
            border: Border.all(
              color: badge.isEarned
                  ? AppColors.warning.withValues(alpha: 0.5)
                  : AppColors.disabledBg,
              width: badge.isEarned ? 1.5 : 1.0,
            ),
            boxShadow: badge.isEarned
                ? [
                    BoxShadow(
                      color: AppColors.warning.withValues(alpha: 0.35),
                      blurRadius: 16,
                      spreadRadius: 2,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    badge.displayIcon,
                    size: 32,
                    color: badge.isEarned
                        ? AppColors.warning
                        : AppColors.subtitleText,
                  ),
                  if (!badge.isEarned)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Icon(Icons.lock_rounded,
                          size: 14, color: AppColors.iconDefault),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  badge.name,
                  style: AppTextStyles.smallLabel.copyWith(
                    color: badge.isEarned
                        ? AppColors.darkText
                        : AppColors.iconDefault,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (!badge.isEarned) ...[
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: badge.progressRatio,
                      backgroundColor: AppColors.disabledBg,
                      valueColor:
                          const AlwaysStoppedAnimation(AppColors.warning),
                      minHeight: 3,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
