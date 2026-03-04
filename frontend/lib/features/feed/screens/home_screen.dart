import 'package:flutter/material.dart';
import 'package:unipp/shared/widgets/hamburger_menu.dart';

class Home extends StatelessWidget {
  final FeedSection section;
  const Home({super.key, required this.section});

  @override
  Widget build(BuildContext context) {
    return section == FeedSection.inUniversity
        ? const _InUniversityFeed()
        : const _BetweenFeed();
  }
}

// ---------------------------------------------------------------------------
// IN UNIVERSITY — Üniversite içi akış
// ---------------------------------------------------------------------------
class _InUniversityFeed extends StatelessWidget {
  const _InUniversityFeed();

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // Stories row (placeholder)
        SliverToBoxAdapter(child: _StoriesRow()),
        // Feed posts (mock)
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => _MockPostCard(index: index),
            childCount: 10,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// BETWEEN UNIVERSITY — Gündem akışı
// ---------------------------------------------------------------------------
class _BetweenFeed extends StatelessWidget {
  const _BetweenFeed();

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // Featured/highlighted content banner
        SliverToBoxAdapter(
          child: _FeaturedBanner(),
        ),
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'GÜNDEM',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
                color: Colors.grey,
              ),
            ),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => _MockPostCard(index: index, isBetween: true),
            childCount: 8,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Placeholder widgets — replaced in Sprint 2
// ---------------------------------------------------------------------------

class _StoriesRow extends StatelessWidget {
  final List<String> _avatars = const [
    'https://i.pravatar.cc/150?img=1',
    'https://i.pravatar.cc/150?img=2',
    'https://i.pravatar.cc/150?img=3',
    'https://i.pravatar.cc/150?img=4',
    'https://i.pravatar.cc/150?img=5',
    'https://i.pravatar.cc/150?img=6',
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 90,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: _avatars.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Colors.purple.shade400, Colors.orange.shade300],
                  ),
                ),
                child: CircleAvatar(
                  radius: 26,
                  backgroundImage: NetworkImage(_avatars[i]),
                ),
              ),
              const SizedBox(height: 4),
              Text('kullanıcı$i',
                  style: const TextStyle(fontSize: 10, color: Colors.black)),
            ],
          );
        },
      ),
    );
  }
}

class _FeaturedBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      height: 140,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [Colors.blue.shade700, Colors.blue.shade400],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(Icons.star, color: Colors.amber, size: 16),
                SizedBox(width: 4),
                Text('ÖNE ÇIKAN',
                    style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1)),
              ],
            ),
            SizedBox(height: 8),
            Text(
              'Ulusal Yazılım Yarışması 2025',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 4),
            Text('IEEE CSTR SAC • Tüm üniversiteler',
                style: TextStyle(color: Colors.white70, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class _MockPostCard extends StatelessWidget {
  final int index;
  final bool isBetween;
  const _MockPostCard({required this.index, this.isBetween = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Author row
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundImage:
                      NetworkImage('https://i.pravatar.cc/150?img=${index + 10}'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('kullanıcı_$index',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 13)),
                      Text(
                        isBetween
                            ? 'Işık Üniversitesi • 2s önce'
                            : '3 dakika önce',
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.more_horiz, color: Colors.grey.shade400),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              isBetween
                  ? 'Between Universities: İnter-üniversite etkinliği duyurusu #$index'
                  : 'In University feed post içeriği #$index - lorem ipsum dolor sit amet consectetur',
              style: const TextStyle(fontSize: 14, height: 1.4),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _ActionBtn(icon: Icons.favorite_border,
                    label: '${(index + 1) * 12}'),
                const SizedBox(width: 16),
                _ActionBtn(
                    icon: Icons.chat_bubble_outline, label: '${index * 3}'),
                const SizedBox(width: 16),
                _ActionBtn(icon: Icons.bookmark_border, label: ''),
                const Spacer(),
                if (isBetween)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Devamı →',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.blue.shade700),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  const _ActionBtn({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey.shade600),
        if (label.isNotEmpty) ...[
          const SizedBox(width: 4),
          Text(label,
              style:
                  TextStyle(fontSize: 12, color: Colors.grey.shade600)),
        ],
      ],
    );
  }
}
