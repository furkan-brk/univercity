import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_responsive.dart';

/// Unified back button widget for consistent navigation across all screens.
///
/// Responsive — icon size scales via [AppResponsive].
class AppBackButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const AppBackButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    return IconButton(
      icon: Icon(CupertinoIcons.back, size: r.scale(20)),
      onPressed: onPressed ?? () => Get.back(),
    );
  }
}
