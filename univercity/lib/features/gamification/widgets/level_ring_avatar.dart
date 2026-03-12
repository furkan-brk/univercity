import 'package:flutter/material.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/features/gamification/models/gamification_model.dart';

/// Nallagram story_widget.dart'taki pink→orange gradient border ring pattern'inden
/// ilham alınarak oluşturulmuş seviye-bazlı gradient avatar halkası.
///
/// Kullanıcının seviyesine göre renk temaları:
///   newcomer → gri gradient
///   active   → mavi gradient
///   popular  → mor gradient
///   leader   → altın/sarı parlayan gradient
///
/// Kullanım yerleri:
///   - PostCard yazar avatarı (_AuthorHeader)
///   - Profil sayfası baş kısmı
///   - LeaderboardScreen podium avatarları
///   - Comments yazarları
class LevelRingAvatar extends StatelessWidget {
  final String? imageUrl;
  final String displayName;
  final String level;
  final double radius;
  final VoidCallback? onTap;
  final LevelConfig config;

  /// [glowEnabled]: leader seviyesinde parlayan glow efekti
  final bool glowEnabled;

  const LevelRingAvatar({
    super.key,
    required this.displayName,
    required this.level,
    this.imageUrl,
    this.radius = 22,
    this.onTap,
    this.config = const LevelConfig(),
    this.glowEnabled = true,
  });

  /// Seviyeye göre gradient renkleri döner (Nallagram story gradient'inden ilham)
  static const _activeStart = Color(0xFF60A5FA);
  static const _activeEnd = Color(0xFF2563EB);
  static const _popularStart = Color(0xFFA78BFA);
  static const _popularEnd = Color(0xFF7C3AED);

  List<Color> _gradientColors() {
    switch (level) {
      case 'active':
        return [_activeStart, _activeEnd];
      case 'popular':
        return [_popularStart, _popularEnd];
      case 'leader':
        return [
          AppColors.warning,
          AppColors.warningBorder,
          AppColors.error,
        ];
      case 'newcomer':
      default:
        return AppColors.storyViewed;
    }
  }

  /// Leader seviyesinde glow shadow rengi
  Color _glowColor() {
    switch (level) {
      case 'active':
        return _activeStart.withValues(alpha: 0.4);
      case 'popular':
        return _popularStart.withValues(alpha: 0.4);
      case 'leader':
        return AppColors.warning.withValues(alpha: 0.5);
      default:
        return Colors.transparent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final gradientColors = _gradientColors();
    final glowColor = glowEnabled ? _glowColor() : Colors.transparent;
    final ringWidth = radius * 0.1 + 1.5; // Radius'a orantılı ring kalınlığı
    final padding = ringWidth + 1.5; // Ring + iç boşluk

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: radius * 2 + padding * 2,
        height: radius * 2 + padding * 2,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: level != 'newcomer'
              ? [
                  BoxShadow(
                    color: glowColor,
                    spreadRadius: level == 'leader' ? 2 : 1,
                    blurRadius: level == 'leader' ? 12 : 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Padding(
          padding: EdgeInsets.all(padding),
          child: CircleAvatar(
            radius: radius,
            backgroundColor: AppColors.avatarFallbackBg,
            backgroundImage: imageUrl != null && imageUrl!.isNotEmpty
                ? NetworkImage(imageUrl!)
                : null,
            child: imageUrl == null || imageUrl!.isEmpty
                ? Text(
                    displayName.isNotEmpty
                        ? displayName[0].toUpperCase()
                        : '?',
                    style: TextStyle(
                      fontSize: radius * 0.55,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textOnPrimary,
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

/// PostCard, LeaderBoard gibi koyu arka plan üzerinde kullanılacak
/// beyaz fallback renkli varyant.
class LevelRingAvatarDark extends StatelessWidget {
  final String? imageUrl;
  final String displayName;
  final String level;
  final double radius;
  final VoidCallback? onTap;

  const LevelRingAvatarDark({
    super.key,
    required this.displayName,
    required this.level,
    this.imageUrl,
    this.radius = 22,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LevelRingAvatar(
      imageUrl: imageUrl,
      displayName: displayName,
      level: level,
      radius: radius,
      onTap: onTap,
      glowEnabled: true,
    );
  }
}
