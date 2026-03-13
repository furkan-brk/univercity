import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_gradients.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/shared/widgets/app_empty_state.dart';

class UniversityDetailScreen extends StatelessWidget {
  const UniversityDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    final universityName = args['name'] as String? ?? 'Üniversite';
    final city = args['city'] as String? ?? '';
    final studentCount = args['studentCount'] as int? ?? 0;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.sectionBg,
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            // ── Hero header ──
            SliverAppBar(
              expandedHeight: AppResponsive.of(context).scale(220),
              pinned: true,
              backgroundColor: AppColors.secondary,
              foregroundColor: AppColors.white,
              title: Text(
                universityName,
                style: AppTextStyles.h5.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w800,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: AppGradients.purpleDark,
                  ),
                  child: Stack(
                    children: [
                      // Decorative circles
                      Positioned(
                        top: -40,
                        right: -30,
                        child: Builder(builder: (context) {
                          final r = AppResponsive.of(context);
                          return Container(
                          width: r.scale(160),
                          height: r.scale(160),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.white.withValues(alpha: 0.05),
                          ),
                          );
                        }),
                      ),
                      Positioned(
                        bottom: -20,
                        left: -20,
                        child: Builder(builder: (ctx) {
                          final r = AppResponsive.of(ctx);
                          return Container(
                          width: r.scale(100),
                          height: r.scale(100),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.white.withValues(alpha: 0.04),
                          ),
                          );
                        }),
                      ),
                      // University icon
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(height: 40),
                            Builder(builder: (ctx) {
                              final r = AppResponsive.of(ctx);
                              return Container(
                              width: r.scale(72),
                              height: r.scale(72),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.white.withValues(alpha: 0.15),
                              ),
                              child: Icon(
                                Icons.school,
                                size: r.scale(36),
                                color: AppColors.white,
                              ),
                              );
                            }),
                            AppSpacing.vMd,
                            if (city.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: AppSpacing.xs,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.white.withValues(alpha: 0.15),
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.chip),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.location_on,
                                        size: 14, color: AppColors.white),
                                    AppSpacing.hXs,
                                    Text(
                                      city,
                                      style: AppTextStyles.caption.copyWith(
                                        color: AppColors.white,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ── Stats row ──
            SliverToBoxAdapter(
              child: Container(
                color: AppColors.cardBg,
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _StatItem(label: 'Gönderi', value: '—'),
                    _divider(),
                    _StatItem(label: 'Üye', value: studentCount > 0 ? '$studentCount' : '—'),
                    _divider(),
                    _StatItem(label: 'Etkinlik', value: '—'),
                  ],
                ),
              ),
            ),

            // ── University badge ──
            SliverToBoxAdapter(
              child: Container(
                color: AppColors.cardBg,
                padding: const EdgeInsets.only(
                  left: AppSpacing.lg,
                  right: AppSpacing.lg,
                  bottom: AppSpacing.lg,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.universityBlueBg,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.verified,
                          size: 16, color: AppColors.universityBlue),
                      AppSpacing.hXs,
                      Text(
                        'Doğrulanmış Üniversite',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.universityBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ── Tab bar ──
            SliverPersistentHeader(
              pinned: true,
              delegate: _TabBarDelegate(
                TabBar(
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.textSecondary,
                  indicatorColor: AppColors.primary,
                  indicatorWeight: 2.5,
                  labelStyle: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  unselectedLabelStyle: AppTextStyles.body,
                  tabs: const [
                    Tab(text: 'Gönderiler'),
                    Tab(text: 'Etkinlikler'),
                    Tab(text: 'Kulüpler'),
                  ],
                ),
              ),
            ),
          ],
          body: const TabBarView(
            children: [
              // Posts tab
              AppEmptyState(
                icon: Icons.photo_library_outlined,
                title: 'Henüz gönderi yok',
                subtitle: 'Bu üniversiteden gönderiler burada görünecek',
              ),
              // Events tab
              AppEmptyState(
                icon: Icons.event_outlined,
                title: 'Henüz etkinlik yok',
                subtitle: 'Bu üniversitedeki etkinlikler burada görünecek',
              ),
              // Clubs tab
              AppEmptyState(
                icon: Icons.groups_outlined,
                title: 'Henüz kulüp yok',
                subtitle: 'Bu üniversitedeki kulüpler burada görünecek',
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _divider() {
    return Container(
      width: 1,
      height: 32,
      color: AppColors.cardBorder,
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.h4.copyWith(fontWeight: FontWeight.w800),
        ),
        AppSpacing.vXs,
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  _TabBarDelegate(this.tabBar);

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppColors.cardBg,
      child: tabBar,
    );
  }

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  bool shouldRebuild(covariant _TabBarDelegate oldDelegate) => false;
}
