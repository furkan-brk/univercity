import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/features/auth/controllers/auth_controller.dart';
import 'package:unipp/shared/models/user_model.dart';

enum FeedSection { inUniversity, between }

class HamburgerMenu extends StatelessWidget {
  final FeedSection currentSection;
  final ValueChanged<FeedSection> onSectionChanged;
  final AppUser? user;

  const HamburgerMenu({
    super.key,
    required this.currentSection,
    required this.onSectionChanged,
    this.user,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User info header
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.grey.shade200,
                    backgroundImage: user?.avatarUrl != null
                        ? NetworkImage(user!.avatarUrl!)
                        : null,
                    child: user?.avatarUrl == null
                        ? Text(
                            (user?.displayName.isNotEmpty == true)
                                ? user!.displayName[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.w700),
                          )
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user?.displayName ?? 'Kullanıcı',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    '@${user?.username ?? ''}',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  if (user?.universityName != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.school,
                            size: 13, color: Colors.blue.shade400),
                        const SizedBox(width: 4),
                        Text(
                          user!.universityName!,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue.shade600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const Divider(height: 1),
            const SizedBox(height: 8),
            // Section header
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Text(
                'BÖLÜM',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade400,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            // IN UNIVERSITY tile
            _SectionTile(
              icon: Icons.school_outlined,
              activeIcon: Icons.school,
              label: 'IN UNIVERSITY',
              subtitle: 'Akış · Üniversite içi',
              isSelected: currentSection == FeedSection.inUniversity,
              isLocked: user?.isEduUser == false,
              onTap: () {
                if (user?.isEduUser == false) {
                  _showEduRequired(context);
                  return;
                }
                onSectionChanged(FeedSection.inUniversity);
                Navigator.pop(context);
              },
            ),
            // BETWEEN UNIVERSITY tile
            _SectionTile(
              icon: Icons.public_outlined,
              activeIcon: Icons.public,
              label: 'BETWEEN UNIVERSITY',
              subtitle: 'Gündem · Üniversiteler arası',
              isSelected: currentSection == FeedSection.between,
              isLocked: false,
              onTap: () {
                onSectionChanged(FeedSection.between);
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 8),
            const Divider(height: 1),
            const SizedBox(height: 8),
            // Nav items
            _NavTile(
              icon: Icons.bookmark_border,
              label: 'Kaydedilenler',
              onTap: () => Navigator.pop(context),
            ),
            _NavTile(
              icon: Icons.groups_outlined,
              label: 'Kulüpler',
              onTap: () => Navigator.pop(context),
            ),
            _NavTile(
              icon: Icons.event_outlined,
              label: 'Etkinlikler',
              onTap: () => Navigator.pop(context),
            ),
            const Spacer(),
            const Divider(height: 1),
            _NavTile(
              icon: Icons.settings_outlined,
              label: 'Ayarlar',
              onTap: () => Navigator.pop(context),
            ),
            _NavTile(
              icon: Icons.logout,
              label: 'Çıkış Yap',
              color: Colors.red.shade400,
              onTap: () {
                Navigator.pop(context);
                Get.find<AuthController>().logout();
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showEduRequired(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Üniversite Doğrulaması Gerekli',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: const Text(
          'In University akışını görmek için üniversite (.edu.tr) mailinle doğrulama yapman gerekiyor.',
          style: TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }
}

class _SectionTile extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String subtitle;
  final bool isSelected;
  final bool isLocked;
  final VoidCallback onTap;

  const _SectionTile({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.subtitle,
    required this.isSelected,
    required this.isLocked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Material(
        color: isSelected ? Colors.black : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(
                  isSelected ? activeIcon : icon,
                  size: 22,
                  color: isSelected
                      ? Colors.white
                      : isLocked
                          ? Colors.grey.shade400
                          : Colors.black,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? Colors.white
                              : isLocked
                                  ? Colors.grey.shade400
                                  : Colors.black,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 11,
                          color: isSelected
                              ? Colors.white70
                              : Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isLocked)
                  Icon(Icons.lock_outline,
                      size: 16, color: Colors.grey.shade400),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _NavTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? Colors.black;
    return ListTile(
      leading: Icon(icon, size: 22, color: c),
      title: Text(label,
          style: TextStyle(
              fontSize: 14, fontWeight: FontWeight.w500, color: c)),
      horizontalTitleGap: 8,
      onTap: onTap,
      dense: true,
    );
  }
}
