import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

enum GlassCardVariant {
  standard,
  glow,
  hero,
}

/// Glassmorphic card container modeled after Brightside-Miniapp's `GlassCard` and `ChildHeroCard`.
class MiniAppGlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final GlassCardVariant variant;
  final VoidCallback? onTap;
  final Color? borderColor;
  final bool showCornerGlow;

  const MiniAppGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = 24,
    this.variant = GlassCardVariant.standard,
    this.onTap,
    this.borderColor,
    this.showCornerGlow = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultBorder = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : AppColors.lightBorder;

    final resolvedBorder = borderColor ??
        (variant == GlassCardVariant.glow
            ? AppColors.accent.withValues(alpha: isDark ? 0.25 : 0.45)
            : defaultBorder);

    final decoration = BoxDecoration(
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: resolvedBorder, width: 1),
      gradient: isDark
          ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: variant == GlassCardVariant.hero
                  ? [
                      Colors.white.withValues(alpha: 0.10),
                      Colors.white.withValues(alpha: 0.05),
                      Colors.white.withValues(alpha: 0.02),
                    ]
                  : variant == GlassCardVariant.glow
                      ? [
                          AppColors.accent.withValues(alpha: 0.08),
                          Colors.white.withValues(alpha: 0.04),
                        ]
                      : [
                          Colors.white.withValues(alpha: 0.06),
                          Colors.white.withValues(alpha: 0.03),
                        ],
            )
          : null,
      color: isDark
          ? null
          : (variant == GlassCardVariant.hero
              ? AppColors.lightSurface
              : AppColors.lightSurface),
      boxShadow: [
        BoxShadow(
          color: isDark
              ? Colors.black.withValues(alpha: 0.30)
              : Colors.black.withValues(alpha: 0.05),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ],
    );

    Widget content = Container(
      decoration: decoration,
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          if (showCornerGlow)
            Positioned(
              top: -48,
              right: -48,
              child: IgnorePointer(
                child: Container(
                  width: 144,
                  height: 144,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.accent.withValues(alpha: isDark ? 0.18 : 0.22),
                        AppColors.accent.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Padding(
            padding: padding,
            child: child,
          ),
        ],
      ),
    );

    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          splashColor: AppColors.accent.withValues(alpha: 0.12),
          highlightColor: AppColors.accent.withValues(alpha: 0.06),
          child: content,
        ),
      );
    }

    return content;
  }
}

/// Subtle inset container matching `bg-black/40 border border-border/40 rounded-2xl` in Brightside-Miniapp.
class MiniAppInsetBox extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  const MiniAppInsetBox({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    this.borderRadius = 16,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: isDark
            ? Colors.black.withValues(alpha: 0.38)
            : AppColors.lightSurface2.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : AppColors.lightBorder,
        ),
      ),
      child: child,
    );
  }
}
