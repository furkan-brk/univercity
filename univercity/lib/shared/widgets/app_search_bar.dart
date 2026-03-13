import 'package:flutter/material.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';

/// Unified search bar widget used in explore and chat screens.
///
/// Responsive — horizontal padding adapts via [AppResponsive.screenPadding],
/// vertical padding and content scale proportionally.
class AppSearchBar extends StatelessWidget {
  final String hint;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final TextEditingController? controller;

  const AppSearchBar({
    super.key,
    this.hint = 'Ara...',
    this.onChanged,
    this.onClear,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        r.screenPadding,
        r.scale(10),
        r.screenPadding,
        r.scale(AppSpacing.sm),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppTextStyles.searchHint.copyWith(
            fontSize: r.sp(AppTextStyles.searchHint.fontSize ?? 14),
          ),
          prefixIcon: Icon(Icons.search, color: Colors.grey.shade400, size: r.scale(22)),
          suffixIcon: controller != null
              ? ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller!,
                  builder: (_, value, __) => value.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear,
                              color: Colors.grey.shade400, size: r.scale(18)),
                          onPressed: () {
                            controller!.clear();
                            onChanged?.call('');
                            onClear?.call();
                          },
                        )
                      : const SizedBox.shrink(),
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.searchBar),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: AppColors.inputFill,
          contentPadding: EdgeInsets.symmetric(vertical: r.scale(12)),
        ),
        style: TextStyle(
          fontFamily: 'Metropolis',
          fontSize: r.sp(14),
        ),
      ),
    );
  }
}
