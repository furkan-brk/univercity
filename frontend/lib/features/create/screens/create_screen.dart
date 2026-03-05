import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/features/auth/controllers/auth_controller.dart';
import 'package:unipp/features/feed/controllers/feed_controller.dart';
import 'package:unipp/features/feed/services/post_service.dart';

class Create extends StatelessWidget {
  const Create({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              const Text(
                'İçerik Oluştur',
                style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Colors.black),
              ),
              const SizedBox(height: 6),
              Text('Ne paylaşmak istiyorsun?',
                  style:
                      TextStyle(fontSize: 14, color: Colors.grey.shade500)),
              const SizedBox(height: 32),
              _ContentTypeCard(
                type: 'Tweet',
                icon: Icons.short_text,
                subtitle: 'Kısa metin paylaş',
                onTap: () => _openTweetComposer(context),
              ),
              _ContentTypeCard(
                type: 'Fotoğraf',
                icon: Icons.photo_outlined,
                subtitle: 'Yakında aktif',
                onTap: null,
              ),
              _ContentTypeCard(
                type: 'Blog',
                icon: Icons.article_outlined,
                subtitle: 'Yakında aktif',
                onTap: null,
              ),
              _ContentTypeCard(
                type: 'Video',
                icon: Icons.videocam_outlined,
                subtitle: 'Yakında aktif',
                onTap: null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openTweetComposer(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _TweetComposer(),
    );
  }
}

class _ContentTypeCard extends StatelessWidget {
  final String type;
  final IconData icon;
  final String subtitle;
  final VoidCallback? onTap;

  const _ContentTypeCard({
    required this.type,
    required this.icon,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = onTap != null;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border.all(
            color: isActive
                ? Colors.blue.shade100
                : Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
        color: isActive ? Colors.blue.shade50 : Colors.white,
      ),
      child: ListTile(
        leading: Icon(icon,
            color: isActive ? Colors.blue : Colors.grey.shade400),
        title: Text(type,
            style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: isActive ? Colors.black : Colors.grey.shade400)),
        subtitle: Text(subtitle,
            style: TextStyle(
                fontSize: 12,
                color:
                    isActive ? Colors.grey.shade600 : Colors.grey.shade400)),
        trailing: Icon(Icons.arrow_forward_ios,
            size: 14,
            color: isActive
                ? Colors.blue.shade300
                : Colors.grey.shade300),
        onTap: onTap,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tweet Composer
// ---------------------------------------------------------------------------

class _TweetComposer extends StatefulWidget {
  const _TweetComposer();

  @override
  State<_TweetComposer> createState() => _TweetComposerState();
}

class _TweetComposerState extends State<_TweetComposer> {
  final _contentCtrl = TextEditingController();
  String _scope = 'in_university';
  bool _isPosting = false;

  @override
  void dispose() {
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _post() async {
    final content = _contentCtrl.text.trim();
    if (content.isEmpty) return;

    setState(() => _isPosting = true);

    final postService = Get.find<PostService>();
    final post = await postService.createPost(
      content: content,
      type: 'tweet',
      scope: _scope,
    );

    setState(() => _isPosting = false);

    if (post != null) {
      // Add to feed
      if (Get.isRegistered<FeedController>()) {
        Get.find<FeedController>().addPost(post);
      }
      Get.back();
      Get.snackbar(
        'Paylaşıldı!',
        'Gönderin yayınlandı',
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade800,
        snackPosition: SnackPosition.BOTTOM,
      );
    } else {
      Get.snackbar(
        'Hata',
        'Gönderi yayınlanamadı, tekrar dene',
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade800,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Get.find<AuthController>().user.value;
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const Text('Yeni Gönderi',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700)),
                const Spacer(),
                ElevatedButton(
                  onPressed: _isPosting
                      ? null
                      : () {
                          if (_contentCtrl.text.trim().isNotEmpty) _post();
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 8),
                  ),
                  child: _isPosting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Paylaş'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Composer area
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 12,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.grey.shade200,
                    child: Text(
                      user?.displayName.isNotEmpty == true
                          ? user!.displayName[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _contentCtrl,
                      autofocus: true,
                      maxLines: null,
                      maxLength: 500,
                      decoration: const InputDecoration(
                        hintText: 'Ne düşünüyorsun?',
                        border: InputBorder.none,
                        counterText: '',
                      ),
                      style: const TextStyle(fontSize: 16, height: 1.4),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Scope selector
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              border: Border(
                  top: BorderSide(color: Colors.grey.shade100)),
            ),
            child: Row(
              children: [
                Icon(Icons.public, size: 18, color: Colors.grey.shade600),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: _scope,
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(
                        value: 'in_university',
                        child: Text('Üniversitemde',
                            style: TextStyle(fontSize: 13))),
                    DropdownMenuItem(
                        value: 'between',
                        child: Text('Herkese',
                            style: TextStyle(fontSize: 13))),
                  ],
                  onChanged: (v) => setState(() => _scope = v!),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
