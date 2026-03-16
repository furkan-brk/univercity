import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:unipp/core/theme/app_colors.dart';

/// Unified avatar widget with consistent fallback behavior.
///
/// Uses [CachedNetworkImage] for proper image caching and error handling.
/// Displays network image when [url] is available, otherwise shows
/// the first letter of [displayName] on a consistent background.
class AppAvatar extends StatelessWidget {
  final String? url;
  final String displayName;
  final double radius;
  final Color? bgColor;

  const AppAvatar({
    super.key,
    this.url,
    required this.displayName,
    this.radius = 24,
    this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    final bg = bgColor ?? AppColors.avatarFallbackBg;
    final fallbackChild = Text(
      displayName.isNotEmpty ? displayName[0].toUpperCase() : '?',
      style: TextStyle(
        color: AppColors.white,
        fontWeight: FontWeight.bold,
        fontSize: radius * 0.7,
      ),
    );

    if (!_isValidHttpUrl(url)) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: bg,
        child: fallbackChild,
      );
    }

    return CachedNetworkImage(
      imageUrl: url!,
      imageBuilder: (_, imageProvider) => CircleAvatar(
        radius: radius,
        backgroundColor: bg,
        backgroundImage: imageProvider,
      ),
      placeholder: (_, __) => CircleAvatar(
        radius: radius,
        backgroundColor: bg,
        child: SizedBox(
          width: radius,
          height: radius,
          child: const CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.iconLight,
          ),
        ),
      ),
      errorWidget: (_, __, ___) => CircleAvatar(
        radius: radius,
        backgroundColor: bg,
        child: fallbackChild,
      ),
    );
  }

  bool _isValidHttpUrl(String? value) {
    if (value == null || value.trim().isEmpty) return false;
    final uri = Uri.tryParse(value.trim());
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }
}
