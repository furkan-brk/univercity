import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_text_styles.dart';

/// Nallagram'ın AnimatedContainer like butonu + frosted glass pill pattern'inden
/// ilham alınarak oluşturulan puan kazanım toast göstergesi.
///
/// Like / comment / bookmark action'larından sonra PostCard üzerinde
/// "+5 puan" gibi animasyonlu bir bildirim gösterir.
///
/// Kullanım:
///   PointToastWidget.show(context, label: '+5', icon: Icons.favorite);
class PointToastWidget extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color color;

  const PointToastWidget({
    super.key,
    required this.label,
    required this.icon,
    this.color = AppColors.warningBorder,
  });

  /// PostCard içinde overlay olarak göstermek için statik yardımcı method.
  /// [context]: PostCard'ın BuildContext'i
  /// [label]: Gösterilecek metin, örn "+5"
  /// [icon]: Sol taraftaki ikon
  /// [color]: Aksan rengi (varsayılan: amber/altın)
  static void show(
    BuildContext context, {
    required String label,
    IconData icon = Icons.bolt_rounded,
    Color color = AppColors.warningBorder,
  }) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (ctx) => _PointToastOverlay(
        label: label,
        icon: icon,
        color: color,
        onDone: () => entry.remove(),
      ),
    );

    overlay.insert(entry);
  }

  @override
  State<PointToastWidget> createState() => _PointToastWidgetState();
}

class _PointToastWidgetState extends State<PointToastWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: _buildPill(),
      ),
    );
  }

  Widget _buildPill() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.black.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: widget.color.withValues(alpha: 0.6),
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, color: widget.color, size: 16),
              const SizedBox(width: 6),
              Text(
                widget.label,
                style: AppTextStyles.username.copyWith(
                  color: widget.color,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Overlay wrapper ile fade-out + yukarı kayma animasyonu ──────────────────
class _PointToastOverlay extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onDone;

  const _PointToastOverlay({
    required this.label,
    required this.icon,
    required this.color,
    required this.onDone,
  });

  @override
  State<_PointToastOverlay> createState() => _PointToastOverlayState();
}

class _PointToastOverlayState extends State<_PointToastOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _opacityAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    // 0→0.2: fade in, 0.4→1.0: fade out + yukarı kayma
    _opacityAnim = TweenSequence<double>([
      TweenSequenceItem(
          tween: Tween(begin: 0.0, end: 1.0)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 20),
      TweenSequenceItem(
          tween: ConstantTween<double>(1.0),
          weight: 30),
      TweenSequenceItem(
          tween: Tween(begin: 1.0, end: 0.0)
              .chain(CurveTween(curve: Curves.easeIn)),
          weight: 50),
    ]).animate(_ctrl);

    _slideAnim = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0, -1.2),
    ).animate(CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.5, 1.0, curve: Curves.easeIn),
    ));

    _ctrl.forward().then((_) => widget.onDone());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      // Ekranın ortası üst bölümünde göster
      top: MediaQuery.of(context).size.height * 0.35,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, child) => SlideTransition(
            position: _slideAnim,
            child: Opacity(
              opacity: _opacityAnim.value,
              child: child,
            ),
          ),
          child: Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.black.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: widget.color.withValues(alpha: 0.7),
                      width: 1.4,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(widget.icon, color: widget.color, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        widget.label,
                        style: AppTextStyles.h5.copyWith(
                          color: widget.color,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
