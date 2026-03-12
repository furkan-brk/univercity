import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Unified back button widget for consistent navigation across all screens.
/// Uses CupertinoIcons.back (iOS-style chevron) as the standard icon.
class AppBackButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const AppBackButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(CupertinoIcons.back, size: 20),
      onPressed: onPressed ?? () => Get.back(),
    );
  }
}
