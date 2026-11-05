import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_colors.dart';

/// The official Brightside Educational Center brand logo widget.
/// Supports both:
/// 1. The official high-resolution 3D Isometric Cube Logo (`assets/images/logo.png`)
/// 2. The prototype 2026 Golden Sparkle Squircle Emblem (from the new redesign)
class BrightsideLogo extends StatelessWidget {
  final double size;
  final double borderRadius;
  final bool showShadow;
  final VoidCallback? onTap;

  const BrightsideLogo({
    super.key,
    this.size = 38,
    this.borderRadius = 10,
    this.showShadow = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget imageWidget = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.asset(
        'assets/images/logo.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          // Graceful vector fallback if asset is unavailable
          return BrightsideSparkleEmblem(size: size);
        },
      ),
    );

    if (showShadow) {
      imageWidget = Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: [
            BoxShadow(
              color: AppColors.accent.withValues(alpha: 0.25),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: imageWidget,
      );
    }

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: imageWidget,
      );
    }

    return imageWidget;
  }
}

/// Pixel-perfect 4-pointed sparkle brand mark inside a golden squircle,
/// exactly matching the prototype header redesign.
class BrightsideSparkleEmblem extends StatelessWidget {
  final double size;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? iconColor;

  const BrightsideSparkleEmblem({
    super.key,
    this.size = 38,
    this.onTap,
    this.backgroundColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = backgroundColor ?? (isDark ? AppColors.accent : AppColors.lightAccent);
    final ink = iconColor ?? (isDark ? AppColors.accentInk : AppColors.lightAccentInk);

    final widget = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size * 0.29), // ~11px on 38px
        boxShadow: [
          BoxShadow(
            color: bg.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _SparkleMarkPainter(inkColor: ink),
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(size * 0.29),
        child: widget,
      );
    }

    return widget;
  }
}

/// Custom painter for the 4-pointed concave star with secondary sparkle,
/// exactly matching `header_zoom.png`.
class _SparkleMarkPainter extends CustomPainter {
  final Color inkColor;

  _SparkleMarkPainter({required this.inkColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = inkColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Center of main star slightly offset up-left to leave room for secondary star
    final cx = size.width * 0.46;
    final cy = size.height * 0.46;
    final r = size.width * 0.27;

    // Main 4-point concave star
    final mainPath = Path();
    mainPath.moveTo(cx, cy - r);
    mainPath.quadraticBezierTo(cx, cy, cx + r, cy);
    mainPath.quadraticBezierTo(cx, cy, cx, cy + r);
    mainPath.quadraticBezierTo(cx, cy, cx - r, cy);
    mainPath.quadraticBezierTo(cx, cy, cx, cy - r);
    mainPath.close();

    canvas.drawPath(mainPath, paint);

    // Secondary smaller 4-point star at bottom-right
    final sCx = size.width * 0.72;
    final sCy = size.height * 0.72;
    final sR = size.width * 0.11;

    final secPath = Path();
    secPath.moveTo(sCx, sCy - sR);
    secPath.quadraticBezierTo(sCx, sCy, sCx + sR, sCy);
    secPath.quadraticBezierTo(sCx, sCy, sCx, sCy + sR);
    secPath.quadraticBezierTo(sCx, sCy, sCx - sR, sCy);
    secPath.quadraticBezierTo(sCx, sCy, sCx, sCy - sR);
    secPath.close();

    canvas.drawPath(secPath, paint);
  }

  @override
  bool shouldRepaint(covariant _SparkleMarkPainter oldDelegate) =>
      oldDelegate.inkColor != inkColor;
}

/// Unified Header Badge: renders the emblem and on tap presents the official
/// Brightside Educational Center credentials sheet with the 3D cube logo.
class BrightsideHeaderBrand extends StatelessWidget {
  final VoidCallback? onLogoTap;

  const BrightsideHeaderBrand({super.key, this.onLogoTap});

  static void showBrandModal(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final accentCol = isDark ? AppColors.accent : AppColors.lightAccent;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        decoration: BoxDecoration(
          color: bgCol,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: borderCol),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: textMuted.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            // Official 3D Cube Logo
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                'assets/images/logo.png',
                width: 90,
                height: 90,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Brightside Educational Center',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: textPrim,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Specialized Developmental & Behavioral Pediatric Care',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: textMuted,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface2 : AppColors.lightSurface2,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderCol),
              ),
              child: Row(
                children: [
                  Icon(Icons.verified_rounded, color: accentCol, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Official Parent Companion Portal • Version 1.0.0',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: textPrim,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final accentCol = isDark ? AppColors.accent : AppColors.lightAccent;

    return InkWell(
      onTap: onLogoTap ?? () => showBrandModal(context),
      borderRadius: BorderRadius.circular(12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BrightsideSparkleEmblem(size: 38),
          const SizedBox(width: 10),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                'Brightside',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: textPrim,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(width: 4),
              Container(
                width: 5,
                height: 5,
                margin: const EdgeInsets.only(bottom: 2),
                decoration: BoxDecoration(
                  color: accentCol,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
