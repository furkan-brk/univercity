import 'package:flutter/material.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_text_styles.dart';

/// Nallagram-style gradient action card with gallery and camera buttons.
///
/// Used on the create screen for photo, story, and video sharing options.
/// Supports a "coming soon" variant with reduced opacity.
///
/// ```dart
/// AppGradientActionCard(
///   label: 'Fotograf Paylas',
///   gradientColors: AppColors.instagramGradient,
///   icon: Icons.photo_outlined,
///   onGalleryTap: () => openGallery(),
///   onCameraTap: () => openCamera(),
/// )
/// ```
class AppGradientActionCard extends StatelessWidget {
  /// Label text displayed on the main button.
  final String label;

  /// Gradient colors for the card background.
  final List<Color> gradientColors;

  /// Icon displayed before the label.
  final IconData icon;

  /// Called when the gallery (main) button is tapped.
  final VoidCallback? onGalleryTap;

  /// Called when the camera button is tapped.
  final VoidCallback? onCameraTap;

  /// Whether to show as "coming soon" (reduced opacity, disabled).
  final bool comingSoon;

  const AppGradientActionCard({
    super.key,
    required this.label,
    required this.gradientColors,
    required this.icon,
    required this.onGalleryTap,
    required this.onCameraTap,
    this.comingSoon = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          // Gallery button
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: comingSoon
                    ? LinearGradient(
                        colors: gradientColors
                            .map((c) => c.withValues(alpha: 0.35))
                            .toList(),
                        begin: Alignment.bottomRight,
                        end: Alignment.topLeft,
                      )
                    : LinearGradient(
                        colors: gradientColors,
                        begin: Alignment.bottomRight,
                        end: Alignment.topLeft,
                      ),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: TextButton.icon(
                onPressed: comingSoon ? null : onGalleryTap,
                icon: Icon(icon, color: AppColors.white, size: 18),
                label: Text(
                  comingSoon ? '$label (Yakinda)' : label,
                  style: AppTextStyles.buttonLabel.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          if (!comingSoon) ...[
            const SizedBox(width: 8),
            // Camera button
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: gradientColors,
                  begin: Alignment.bottomRight,
                  end: Alignment.topLeft,
                ),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: IconButton(
                onPressed: onCameraTap,
                icon: const Icon(Icons.camera_alt,
                    color: AppColors.white, size: 20),
                tooltip: 'Kamera',
              ),
            ),
          ],
        ],
      ),
    );
  }
}
