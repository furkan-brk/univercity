import 'package:flutter/material.dart';
import 'package:unipp/core/theme/app_colors.dart';

/// Unified avatar widget with consistent fallback behavior.
///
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
    return CircleAvatar(
      radius: radius,
      backgroundColor: bg,
      backgroundImage: url != null ? NetworkImage(url!) : null,
      child: url == null
          ? Text(
              displayName.isNotEmpty ? displayName[0].toUpperCase() : '?',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: radius * 0.7,
              ),
            )
          : null,
    );
  }
}
