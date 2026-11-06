import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/network/api_result.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_state.dart';
import '../../widgets/brightside_logo.dart';
import '../schedule/schedule_view.dart';
import 'parent_notifications_modal.dart';
import 'student_profile_view.dart';

class ParentHomeView extends StatelessWidget {
  final void Function(int)? onNavigateToTab;

  const ParentHomeView({super.key, this.onNavigateToTab});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgCol = isDark ? AppColors.darkBg : AppColors.lightBg;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final surface2Col = isDark ? AppColors.darkSurface2 : AppColors.lightSurface2;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    final accentCol = isDark ? AppColors.accent : AppColors.lightAccent;
    final accentInkCol = isDark ? AppColors.accentInk : AppColors.lightAccentInk;
    final heroBg = isDark ? AppColors.darkHero : AppColors.lightHero;
    final heroBorder = isDark ? AppColors.darkHeroBorder : AppColors.lightHeroBorder;

    return Scaffold(
      backgroundColor: bgCol,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ── Static Top App Bar ─────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              color: bgCol,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Left: Redesign Brand Header (Sparkle Emblem + Brightside . + Tap to view official credentials)
                  const BrightsideHeaderBrand(),

                  // Right: Theme Sun Button + Notification Bell + "H" Avatar
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Sun / Theme Toggle Button
                      InkWell(
                        onTap: () => appState.toggleTheme(),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: surface2Col,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: borderCol,
                              width: 1,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                            size: 18,
                            color: textSec,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Notification Bell Button with unread indicator dot
                      InkWell(
                        onTap: () => ParentNotificationsModal.show(context),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: surface2Col,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: borderCol,
                              width: 1,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Icon(
                                Icons.notifications_none_rounded,
                                size: 19,
                                color: textSec,
                              ),
                              Positioned(
                                top: -1,
                                right: -1,
                                child: Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: accentCol,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Dynamic Avatar Circle
                      Builder(
                        builder: (context) {
                          final pName = appState.dashboardData?.parentName ?? appState.parentName;
                          final initial = pName.trim().isNotEmpty ? pName.trim()[0].toUpperCase() : 'H';
                          return InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const StudentProfileView()),
                              );
                            },
                            borderRadius: BorderRadius.circular(19),
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: accentCol,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                initial,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: accentInkCol,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ── Scrollable Body Content ───────────────────────────────────
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => appState.loadParentData(),
                color: accentCol,
                backgroundColor: surfaceCol,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                  children: [
                    // Network Status / Offline Banner
                    if (appState.hasNetworkError && appState.apiError != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF2D1619) : const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isDark ? const Color(0xFF5B2228) : const Color(0xFFFECACA),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                appState.networkState == NetworkState.noInternet
                                    ? Icons.wifi_off_rounded
                                    : appState.networkState == NetworkState.timeout
                                        ? Icons.timer_outlined
                                        : Icons.cloud_off_rounded,
                                size: 18,
                                color: isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  appState.apiError!,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: isDark ? const Color(0xFFFECACA) : const Color(0xFF991B1B),
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: () => appState.loadParentData(),
                                borderRadius: BorderRadius.circular(8),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                  child: Text(
                                    'Retry',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: accentCol,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Header text: YOUR FAMILY SPACE / Good morning.
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'YOUR FAMILY SPACE',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: textMuted,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Good morning.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            color: textPrim,
                            letterSpacing: -0.6,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Here's what matters for your family today.",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w400,
                            color: textSec,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // ── Hero Status Card (PENDING REVIEW) ─────────────────
                    Container(
                      decoration: BoxDecoration(
                        color: heroBg,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: heroBorder,
                          width: 1.2,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        children: [
                          // Concentric rings watermark in the top-right
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _ConcentricRingsPainter(
                                ringColor: heroBorder.withValues(alpha: 0.45),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // PENDING REVIEW pill (using decoGold12)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.decoGold12,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: accentCol,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 7),
                                      Text(
                                        'PENDING REVIEW',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                          color: accentCol,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 18),

                                // Card Title
                                Text(
                                  'One step closer to\ngetting started.',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    color: textPrim,
                                    height: 1.22,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // Card Body
                                Text(
                                  "Your child's profile is awaiting clinical review. Care details and appointments will appear here when available.",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w400,
                                    color: textSec,
                                    height: 1.45,
                                  ),
                                ),
                                const SizedBox(height: 20),

                                // View child status button
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const StudentProfileView(),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: accentCol,
                                    foregroundColor: accentInkCol,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 13,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'View child status',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: accentInkCol,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 18,
                                        color: accentInkCol,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ── Coming Up Section Header ──────────────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Coming up',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: textPrim,
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            if (onNavigateToTab != null) {
                              onNavigateToTab!(1);
                            } else {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ScheduleView(),
                                ),
                              );
                            }
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            child: Row(
                              children: [
                                Text(
                                  'Schedule',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: textSec,
                                  ),
                                ),
                                const SizedBox(width: 3),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 16,
                                  color: textSec,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // ── Coming Up Session / Empty State ─────────────────
                    Builder(
                      builder: (context) {
                        final upcoming = appState.dashboardData?.upcomingSession;
                        final firstSession = appState.sessions.isNotEmpty ? appState.sessions.first : null;
                        final hasSession = upcoming != null || firstSession != null;

                        if (hasSession) {
                          final timeStr = upcoming?.formattedTime ??
                              '${firstSession?.dayOfWeek ?? 'Upcoming'} · ${firstSession?.time ?? ''}';
                          final titleStr = upcoming?.therapistName != null
                              ? 'Session with ${upcoming!.therapistName}'
                              : (firstSession?.therapyType ?? 'Therapy Session');
                          final locationStr = upcoming?.location ?? firstSession?.room ?? 'Therapy Suite';

                          return InkWell(
                            onTap: () {
                              if (onNavigateToTab != null) {
                                onNavigateToTab!(1);
                              } else {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const ScheduleView()),
                                );
                              }
                            },
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: surfaceCol,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: borderCol, width: 1.2),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: surface2Col,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Icon(
                                      Icons.calendar_month_rounded,
                                      color: accentCol,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          titleStr,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: textPrim,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '$timeStr · $locationStr',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w400,
                                            color: textSec,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    color: textMuted,
                                    size: 22,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        // Clean Empty State matching Image 1
                        return InkWell(
                          onTap: () {
                            if (onNavigateToTab != null) {
                              onNavigateToTab!(1);
                            } else {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ScheduleView(),
                                ),
                              );
                            }
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: surfaceCol,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: borderCol,
                                width: 1.2,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: surface2Col,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    Icons.calendar_today_outlined,
                                    color: accentCol,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Nothing scheduled yet',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: textPrim,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Your upcoming sessions will show here.',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w400,
                                          color: textSec,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: textMuted,
                                  size: 22,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 18),

                    // ── Explanatory Note Below Coming Up ──────────────────
                    Text(
                      'Once the care plan is ready, this space will show appointments, published updates, and messages from the care team.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w400,
                        color: textMuted,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Custom Painter for Concentric Rings in Hero Card ──────────────────────────
class _ConcentricRingsPainter extends CustomPainter {
  final Color ringColor;

  _ConcentricRingsPainter({required this.ringColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.95, -size.height * 0.1);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = ringColor;

    final radii = [60.0, 110.0, 160.0, 220.0, 290.0];
    for (final r in radii) {
      canvas.drawCircle(center, r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ConcentricRingsPainter oldDelegate) =>
      oldDelegate.ringColor != ringColor;
}
