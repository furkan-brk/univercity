// Profile — Sprint 2 redesign (placeholder)
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/features/auth/controllers/auth_controller.dart';

class Profile extends StatelessWidget {
  const Profile({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Obx(() {
      final user = authController.user.value;
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 24),
                CircleAvatar(
                  radius: 44,
                  backgroundColor: Colors.grey.shade200,
                  child: Text(
                    user?.displayName.isNotEmpty == true
                        ? user!.displayName[0].toUpperCase()
                        : '?',
                    style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 12),
                Text(user?.displayName ?? 'Kullanıcı',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                Text('@${user?.username ?? ''}',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade500)),
                if (user?.universityName != null) ...[
                  const SizedBox(height: 4),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.school, size: 14, color: Colors.blue.shade400),
                    const SizedBox(width: 4),
                    Text(user!.universityName!,
                        style: TextStyle(fontSize: 13, color: Colors.blue.shade600)),
                  ]),
                ],
                const SizedBox(height: 20),
                Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                  _Stat(label: 'Takipçi', value: '${user?.followers ?? 0}'),
                  _Stat(label: 'Takip', value: '${user?.following ?? 0}'),
                  _Stat(label: 'Post', value: '${user?.posts ?? 0}'),
                ]),
                const SizedBox(height: 24),
                // Gamification placeholders
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(children: const [
                    Expanded(
                        child: _GamCard(
                            title: 'Seviye',
                            value: '—',
                            icon: Icons.military_tech_outlined)),
                    SizedBox(width: 8),
                    Expanded(
                        child: _GamCard(
                            title: 'Başarım',
                            value: '0/10',
                            icon: Icons.emoji_events_outlined)),
                    SizedBox(width: 8),
                    Expanded(
                        child: _GamCard(
                            title: 'Streak',
                            value: 'Gün 1',
                            icon: Icons.local_fire_department_outlined)),
                  ]),
                ),
                const SizedBox(height: 24),
                Text('İçerik — Sprint 2\'de aktif',
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
    ]);
  }
}

class _GamCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  const _GamCard({required this.title, required this.value, required this.icon});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(children: [
        Icon(icon, size: 22, color: Colors.grey.shade600),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
        Text(title, style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
      ]),
    );
  }
}
