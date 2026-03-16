import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_responsive.dart';

/// Standardized network image with consistent placeholder and error states.
///
/// Wraps [CachedNetworkImage] so that every image in the app shows the same
/// loading shimmer, error icon, and null-URL fallback.
///
/// Responsive — error icon size scales via [AppResponsive].
///
/// ```dart
/// AppNetworkImage(
///   imageUrl: post.mediaUrls.first,
///   fit: BoxFit.cover,
///   borderRadius: BorderRadius.circular(AppRadius.md),
/// )
/// ```
class AppNetworkImage extends StatelessWidget {
  /// The image URL to load. Shows the error/fallback state when `null`.
  final String? imageUrl;

  /// How the image should be inscribed into the space. Defaults to [BoxFit.cover].
  final BoxFit fit;

  /// Optional fixed width.
  final double? width;

  /// Optional fixed height.
  final double? height;

  /// Optional border radius applied via [ClipRRect].
  final BorderRadius? borderRadius;

  const AppNetworkImage({
    super.key,
    this.imageUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    final child = _isValidHttpUrl(imageUrl)
        ? CachedNetworkImage(
            imageUrl: imageUrl!,
            fit: fit,
            width: width,
            height: height,
            placeholder: (_, __) => _placeholder(),
            errorWidget: (_, __, ___) => _errorFallback(r),
          )
        : _errorFallback(r);

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: child);
    }
    return child;
  }

  bool _isValidHttpUrl(String? value) {
    if (value == null || value.trim().isEmpty) return false;
    final uri = Uri.tryParse(value.trim());
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      color: AppColors.inputFill,
    );
  }

  Widget _errorFallback(AppResponsive r) {
    return Container(
      width: width,
      height: height,
      color: AppColors.inputFill,
      child: Center(
        child: Icon(
          Icons.broken_image_outlined,
          color: AppColors.iconLight,
          size: r.scale(24),
        ),
      ),
    );
  }
}
