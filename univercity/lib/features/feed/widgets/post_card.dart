import 'package:flutter/material.dart';
import 'package:unipp/features/feed/models/post_model.dart';

class PostCard extends StatelessWidget {
  final Post post;
  final VoidCallback? onLike;
  final bool showUniversity;

  const PostCard({
    super.key,
    required this.post,
    this.onLike,
    this.showUniversity = false,
  });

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
            _AuthorRow(post: post, showUniversity: showUniversity),
            if (post.content != null && post.content!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                post.content!,
                style: const TextStyle(fontSize: 14, height: 1.4),
              ),
            ],
            if (post.mediaUrls.isNotEmpty) ...[
              const SizedBox(height: 12),
              _MediaGrid(urls: post.mediaUrls),
            ],
            if (post.tags.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 4,
                children: post.tags.map((tag) => _TagChip(tag: tag)).toList(),
              ),
            ],
            const SizedBox(height: 12),
            _ActionRow(post: post, onLike: onLike),
          ],
        ),
      ),
    );
  }
}

class _AuthorRow extends StatelessWidget {
  final Post post;
  final bool showUniversity;
  const _AuthorRow({required this.post, required this.showUniversity});

  @override
  Widget build(BuildContext context) {
    final timeAgo = _formatTime(post.createdAt);
    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: Colors.grey.shade200,
          backgroundImage: post.authorAvatarUrl != null
              ? NetworkImage(post.authorAvatarUrl!)
              : null,
          child: post.authorAvatarUrl == null
              ? Text(
                  post.authorUsername.isNotEmpty
                      ? post.authorUsername[0].toUpperCase()
                      : '?',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 14),
                )
              : null,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '@${post.authorUsername}',
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 13),
              ),
              Text(
                timeAgo,
                style:
                    TextStyle(fontSize: 11, color: Colors.grey.shade500),
              ),
            ],
          ),
        ),
        if (post.type != PostType.tweet)
          _TypeBadge(type: post.type),
        const SizedBox(width: 8),
        Icon(Icons.more_horiz, color: Colors.grey.shade400),
      ],
    );
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Az önce';
    if (diff.inMinutes < 60) return '${diff.inMinutes}dk önce';
    if (diff.inHours < 24) return '${diff.inHours}s önce';
    return '${diff.inDays}g önce';
  }
}

class _TypeBadge extends StatelessWidget {
  final PostType type;
  const _TypeBadge({required this.type});

  @override
  Widget build(BuildContext context) {
    final label = switch (type) {
      PostType.photo => 'Fotoğraf',
      PostType.video => 'Video',
      PostType.blog => 'Blog',
      PostType.tweet => '',
    };
    if (label.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 10,
              color: Colors.blue.shade700,
              fontWeight: FontWeight.w600)),
    );
  }
}

class _MediaGrid extends StatelessWidget {
  final List<String> urls;
  const _MediaGrid({required this.urls});

  @override
  Widget build(BuildContext context) {
    if (urls.length == 1) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          urls.first,
          width: double.infinity,
          height: 200,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            height: 200,
            color: Colors.grey.shade100,
            child: Icon(Icons.broken_image, color: Colors.grey.shade400),
          ),
        ),
      );
    }
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 4,
      crossAxisSpacing: 4,
      children: urls
          .take(4)
          .map((url) => ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.network(url, fit: BoxFit.cover),
              ))
          .toList(),
    );
  }
}

class _TagChip extends StatelessWidget {
  final String tag;
  const _TagChip({required this.tag});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text('#$tag',
          style: TextStyle(fontSize: 11, color: Colors.blue.shade600)),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final Post post;
  final VoidCallback? onLike;
  const _ActionRow({required this.post, this.onLike});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: onLike,
          child: Row(children: [
            Icon(
              post.isLiked ? Icons.favorite : Icons.favorite_border,
              size: 20,
              color: post.isLiked ? Colors.red : Colors.grey.shade600,
            ),
            if (post.likeCount > 0) ...[
              const SizedBox(width: 4),
              Text('${post.likeCount}',
                  style: TextStyle(
                      fontSize: 12, color: Colors.grey.shade600)),
            ],
          ]),
        ),
        const SizedBox(width: 16),
        Row(children: [
          Icon(Icons.chat_bubble_outline,
              size: 20, color: Colors.grey.shade600),
          if (post.commentCount > 0) ...[
            const SizedBox(width: 4),
            Text('${post.commentCount}',
                style: TextStyle(
                    fontSize: 12, color: Colors.grey.shade600)),
          ],
        ]),
        const SizedBox(width: 16),
        Icon(Icons.bookmark_border,
            size: 20, color: Colors.grey.shade600),
      ],
    );
  }
}
