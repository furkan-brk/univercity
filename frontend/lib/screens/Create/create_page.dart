import 'package:flutter/material.dart';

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
              ...['Video', 'Blog', 'Fotoğraf', 'Tweet'].map(
                (type) => _ContentTypeCard(type: type),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContentTypeCard extends StatelessWidget {
  final String type;
  const _ContentTypeCard({required this.type});

  IconData get _icon {
    switch (type) {
      case 'Video': return Icons.videocam_outlined;
      case 'Blog': return Icons.article_outlined;
      case 'Fotoğraf': return Icons.photo_outlined;
      default: return Icons.short_text;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(_icon, color: Colors.black),
        title: Text(type,
            style: const TextStyle(
                fontWeight: FontWeight.w600, fontSize: 15)),
        subtitle: const Text('Yakında aktif',
            style: TextStyle(fontSize: 12, color: Colors.grey)),
        trailing: Icon(Icons.arrow_forward_ios,
            size: 14, color: Colors.grey.shade400),
        onTap: () {},
      ),
    );
  }
}
