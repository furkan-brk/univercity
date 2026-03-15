import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_gradients.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_shadows.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/gamification/controllers/gamification_controller.dart';
import 'package:unipp/features/gamification/models/gamification_model.dart';
import 'package:unipp/features/gamification/widgets/level_ring_avatar.dart';
import 'package:unipp/shared/widgets/app_back_button.dart';
import 'package:unipp/shared/widgets/app_empty_state.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  final _controller = Get.find<GamificationController>();

  @override
  void initState() {
    super.initState();
    _controller.fetchLeaderboard();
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
        title: Text('Sıralama', style: AppTextStyles.screenTitle),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(44),
          child: _buildFilterChips(),
        ),
      ),
      body: Obx(() {
        // ── Error state ──────────────────────────────────────────────
        if (_controller.leaderboardError.value != null) {
          return _buildError(
            _controller.leaderboardError.value!,
            onRetry: _controller.fetchLeaderboard,
          );
        }

        // ── Loading state ────────────────────────────────────────────
        if (_controller.leaderboardLoading.value) {
          return _buildShimmer();
        }

        // ── Empty state ──────────────────────────────────────────────
        if (_controller.leaderboard.isEmpty) {
          return _buildEmpty();
        }

        // ── Data ─────────────────────────────────────────────────────
        return Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: _controller.fetchLeaderboard,
                child: CustomScrollView(
                  slivers: [
                    // Top 3 podium
                    SliverToBoxAdapter(child: _buildPodium()),
                    const SliverToBoxAdapter(child: Divider(height: 1)),
                    // Rest of the list
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          if (index + 3 >= _controller.leaderboard.length) {
                            return null;
                          }
                          final entry = _controller.leaderboard[index + 3];
                          return _LeaderboardTile(
                            entry: entry,
                            animationIndex: index,
                          );
                        },
                        childCount: (_controller.leaderboard.length - 3)
                            .clamp(0, _controller.leaderboard.length),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // ── Kendi sıram footer ─────────────────────────────────
            _buildMyRankFooter(),
          ],
        );
      }),
    );
  }

  Widget _buildPodium() {
    final entries = _controller.leaderboard;
    final first = entries.isNotEmpty ? entries[0] : null;
    final second = entries.length > 1 ? entries[1] : null;
    final third = entries.length > 2 ? entries[2] : null;
    final r = AppResponsive.of(context);

    return Container(
      padding: EdgeInsets.fromLTRB(r.screenPadding, r.scale(24), r.screenPadding, r.scale(32)),
      decoration: const BoxDecoration(
        gradient: AppGradients.darkPodium,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (second != null)
            _PodiumItem(
              entry: second,
              height: r.scale(80),
              medalColor: AppColors.hintText,
              medalLabel: '2',
            ),
          if (first != null)
            _PodiumItem(
              entry: first,
              height: r.scale(100),
              medalColor: AppColors.warning,
              medalLabel: '1',
              isFirst: true,
            ),
          if (third != null)
            _PodiumItem(
              entry: third,
              height: r.scale(64),
              medalColor: AppColors.bronzeMedal,
              medalLabel: '3',
            ),
        ],
      ),
    );
  }

  // ── Kendi sıram: sticky footer ───────────────────────────────────────
  Widget _buildMyRankFooter() {
    return Obx(() {
      final myRank = _controller.myRank.value;
      if (myRank == null) return const SizedBox.shrink();

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceDim,
          border: Border(top: BorderSide(color: AppColors.cardBorder)),
          boxShadow: AppShadows.sm,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.darkText,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Text(
                '#${myRank.rank}',
                style: AppTextStyles.h6.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textOnDark,
                ),
              ),
            ),
            const SizedBox(width: 10),
            LevelRingAvatar(
              radius: 16,
              level: myRank.level,
              displayName: myRank.username,
              imageUrl: myRank.avatarUrl,
              glowEnabled: false,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Senin sıran',
                    style: AppTextStyles.smallLabel.copyWith(
                      fontWeight: FontWeight.w400,
                      color: AppColors.subtitleText,
                    ),
                  ),
                  Text(
                    myRank.username,
                    style: AppTextStyles.h6,
                  ),
                ],
              ),
            ),
            Text(
              '${myRank.totalPoints} puan',
              style: AppTextStyles.h5.copyWith(
                fontWeight: FontWeight.w700,
                color: myRank.levelColor,
              ),
            ),
          ],
        ),
      );
    });
  }

  // ── Filter chips ───────────────────────────────────────────────────────
  Widget _buildFilterChips() {
    return Obx(() {
      final filter = _controller.leaderboardFilter.value;
      return Container(
        color: AppColors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _FilterChip(
              label: 'Tümü',
              selected: filter == 'all',
              onTap: () {
                HapticFeedback.selectionClick();
                _controller.setLeaderboardFilter('all');
              },
            ),
            const SizedBox(width: 8),
            _FilterChip(
              label: 'Üniversitem',
              selected: filter == 'university',
              onTap: () {
                HapticFeedback.selectionClick();
                _controller.setLeaderboardFilter('university');
              },
            ),
          ],
        ),
      );
    });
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
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: 8,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 16,
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
              ),
              const SizedBox(width: 10),
              const CircleAvatar(
                  radius: 18, backgroundColor: AppColors.cardBg),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 14,
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 40,
                height: 14,
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: AppEmptyState(
        icon: Icons.leaderboard_outlined,
        title: 'Henüz sıralama yok',
        subtitle: 'Puan kazanarak sıralamaya gir!',
      ),
    );
  }
}

class _PodiumItem extends StatelessWidget {
  final LeaderboardEntry entry;
  final double height;
  final Color medalColor;
  final String medalLabel;
  final bool isFirst;

  const _PodiumItem({
    required this.entry,
    required this.height,
    required this.medalColor,
    required this.medalLabel,
    this.isFirst = false,
  });

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isFirst)
          Icon(Icons.emoji_events_rounded,
              size: r.scale(28), color: AppColors.warning),
        if (isFirst) const SizedBox(height: 4),
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            LevelRingAvatar(
              radius: isFirst ? r.scale(36) : r.scale(28),
              level: entry.level,
              displayName: entry.username,
              imageUrl: entry.avatarUrl,
              glowEnabled: true,
            ),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: medalColor,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.secondary, width: 2),
              ),
              child: Text(
                medalLabel,
                style: AppTextStyles.smallLabel.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textOnDark,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: r.scale(80),
          child: Text(
            entry.username,
            style: AppTextStyles.bodySm.copyWith(
              fontSize: isFirst ? 14 : 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textOnDark,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
        Text(
          '${entry.totalPoints} puan',
          style: AppTextStyles.caption.copyWith(
            fontWeight: FontWeight.w700,
            color: entry.levelColor,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: height,
          width: r.scale(70),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                medalColor.withValues(alpha: 0.35),
                medalColor.withValues(alpha: 0.15),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(AppRadius.xs)),
            border: Border.all(color: medalColor.withValues(alpha: 0.6)),
          ),
          alignment: Alignment.center,
          child: Text(
            '#$medalLabel',
            style: AppTextStyles.h4.copyWith(
              fontWeight: FontWeight.w800,
              color: medalColor,
            ),
          ),
        ),
      ],
    );
  }
}

class _LeaderboardTile extends StatefulWidget {
  final LeaderboardEntry entry;
  final int animationIndex;

  const _LeaderboardTile({
    required this.entry,
    required this.animationIndex,
  });

  @override
  State<_LeaderboardTile> createState() => _LeaderboardTileState();
}

class _LeaderboardTileState extends State<_LeaderboardTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    final delay = (widget.animationIndex * 0.1).clamp(0.0, 0.5);
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.3, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Interval(delay, 1.0, curve: Curves.easeOut),
    ));
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
      parent: _animController,
      curve: Interval(delay, 1.0, curve: Curves.easeOut),
    ));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            children: [
              SizedBox(
                width: 32,
                child: Text(
                  '#${widget.entry.rank}',
                  style: AppTextStyles.h6.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.subtitleText,
                  ),
                ),
              ),
              LevelRingAvatar(
                radius: 18,
                level: widget.entry.level,
                displayName: widget.entry.username,
                imageUrl: widget.entry.avatarUrl,
                glowEnabled: false,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.entry.username,
                      style: AppTextStyles.bodyMd.copyWith(
                          fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 2),
                    // Seviye rozeti
                    _LevelChip(entry: widget.entry),
                  ],
                ),
              ),
              Text(
                '${widget.entry.totalPoints}',
                style: AppTextStyles.h5.copyWith(
                  fontWeight: FontWeight.w700,
                  color: widget.entry.levelColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Filter chip widget ────────────────────────────────────────────────────────
class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.darkText : AppColors.inputFill,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: selected ? AppColors.darkText : AppColors.disabledBg,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.chipLabel.copyWith(
            color: selected ? AppColors.textOnDark : AppColors.iconDefault,
          ),
        ),
      ),
    );
  }
}

// Leaderboard tile içinde seviye göstergesi
class _LevelChip extends StatelessWidget {
  final LeaderboardEntry entry;
  const _LevelChip({required this.entry});

  String get _label {
    switch (entry.level) {
      case 'newcomer': return 'Yeni Üye';
      case 'active':   return 'Aktif';
      case 'popular':  return 'Popüler';
      case 'leader':   return 'Lider';
      default:         return 'Yeni Üye';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _label,
      style: AppTextStyles.smallLabel.copyWith(
        color: entry.levelColor,
      ),
    );
  }
}
