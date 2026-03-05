import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/features/gamification/controllers/gamification_controller.dart';
import 'package:unipp/features/gamification/models/gamification_model.dart';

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
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Siralama',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: Obx(() {
        if (_controller.leaderboardLoading.value) {
          return _buildShimmer();
        }

        if (_controller.leaderboard.isEmpty) {
          return _buildEmpty();
        }

        return RefreshIndicator(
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
        );
      }),
    );
  }

  Widget _buildPodium() {
    final entries = _controller.leaderboard;
    final first = entries.isNotEmpty ? entries[0] : null;
    final second = entries.length > 1 ? entries[1] : null;
    final third = entries.length > 2 ? entries[2] : null;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.amber.shade50, Colors.white],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (second != null)
            _PodiumItem(
              entry: second,
              height: 80,
              medalColor: Colors.grey.shade400,
              medalLabel: '2',
            ),
          if (first != null)
            _PodiumItem(
              entry: first,
              height: 100,
              medalColor: Colors.amber,
              medalLabel: '1',
              isFirst: true,
            ),
          if (third != null)
            _PodiumItem(
              entry: third,
              height: 64,
              medalColor: Colors.brown.shade300,
              medalLabel: '3',
            ),
        ],
      ),
    );
  }

  Widget _buildShimmer() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 8,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.leaderboard_outlined,
              size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(
            'Henuz siralama yok',
            style: TextStyle(fontSize: 15, color: Colors.grey.shade400),
          ),
          const SizedBox(height: 4),
          Text(
            'Puan kazanarak siralamaya gir!',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
          ),
        ],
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isFirst)
          const Icon(Icons.emoji_events, size: 28, color: Colors.amber),
        if (isFirst) const SizedBox(height: 4),
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            CircleAvatar(
              radius: isFirst ? 36 : 28,
              backgroundColor: Colors.grey.shade200,
              backgroundImage: entry.avatarUrl != null
                  ? NetworkImage(entry.avatarUrl!)
                  : null,
              child: entry.avatarUrl == null
                  ? Text(
                      entry.username.isNotEmpty
                          ? entry.username[0].toUpperCase()
                          : '?',
                      style: TextStyle(
                        fontSize: isFirst ? 24 : 18,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  : null,
            ),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: medalColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Text(
                medalLabel,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          entry.username,
          style: TextStyle(
            fontSize: isFirst ? 14 : 13,
            fontWeight: FontWeight.w600,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          '${entry.totalPoints} puan',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: entry.levelColor,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: height,
          width: 70,
          decoration: BoxDecoration(
            color: medalColor.withValues(alpha: 0.2),
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(8)),
            border: Border.all(color: medalColor.withValues(alpha: 0.4)),
          ),
          alignment: Alignment.center,
          child: Text(
            '#$medalLabel',
            style: TextStyle(
              fontSize: 18,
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
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade500,
                  ),
                ),
              ),
              CircleAvatar(
                radius: 18,
                backgroundColor: Colors.grey.shade200,
                backgroundImage: widget.entry.avatarUrl != null
                    ? NetworkImage(widget.entry.avatarUrl!)
                    : null,
                child: widget.entry.avatarUrl == null
                    ? Text(
                        widget.entry.username.isNotEmpty
                            ? widget.entry.username[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.entry.username,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${widget.entry.totalPoints}',
                style: TextStyle(
                  fontSize: 15,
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
