import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_state.dart';
import '../settings/settings_view.dart';
import 'child_milestones_view.dart';
import 'parent_billing_view.dart';
import 'parent_speech_practice_view.dart';
import 'parent_video_modeling_view.dart';
import 'session_notes_view.dart';
import 'student_profile_view.dart';
import 'student_progress_view.dart';

class ParentMoreHubView extends StatelessWidget {
  const ParentMoreHubView({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgCol = isDark ? AppColors.darkBg : AppColors.lightBg;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    final child = appState.selectedStudent;

    return Scaffold(
      backgroundColor: bgCol,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Static Top Header: More ... [Settings Gear]
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              color: bgCol,
              child: Row(
                children: [
                  const Icon(
                    Icons.grid_view_outlined,
                    size: 22,
                    color: AppColors.accent,
                  ),
                  const SizedBox(width: 14),
                  Text(
                    'More',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: textPrim,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.settings_outlined, size: 22),
                    color: textMuted,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SettingsView()),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Scrollable Content
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                children: [
                  // Child Quick Access Card
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const StudentProfileView()),
                      );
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
                              color: AppColors.accent.withValues(alpha: 0.18),
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.accent, width: 1.5),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              child.name.isNotEmpty
                                  ? '${child.name.split(' ')[0][0]}${child.name.split(' ').length > 1 ? child.name.split(' ')[1][0] : ''}'.toUpperCase()
                                  : 'HD',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.accent,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  child.name.isNotEmpty ? child.name : 'habtemariam delelew',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: textPrim,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${child.code} · ${child.primaryDiagnosis}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    color: textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 14,
                            color: AppColors.accent,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Section 1: Clinical & Care Portal
                  Text(
                    'CLINICAL & CARE',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: textMuted,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: surfaceCol,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderCol, width: 1.2),
                    ),
                    child: Column(
                      children: [
                        _buildHubRow(
                          icon: Icons.person_outline_rounded,
                          iconColor: AppColors.accent,
                          title: 'My Child Profile',
                          subtitle: 'Overview, attendance, goals & documentation',
                          borderCol: borderCol,
                          textPrim: textPrim,
                          textMuted: textMuted,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const StudentProfileView()),
                            );
                          },
                        ),
                        Divider(color: borderCol, height: 1, indent: 56),
                        _buildHubRow(
                          icon: Icons.description_outlined,
                          iconColor: const Color(0xFF38BDF8),
                          title: 'Reports & Session Notes',
                          subtitle: 'Monthly progress, assessments & therapist reviews',
                          borderCol: borderCol,
                          textPrim: textPrim,
                          textMuted: textMuted,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const SessionNotesView()),
                            );
                          },
                        ),
                        Divider(color: borderCol, height: 1, indent: 56),
                        _buildHubRow(
                          icon: Icons.trending_up_rounded,
                          iconColor: const Color(0xFF10B981),
                          title: 'Journey & Progress',
                          subtitle: 'Therapy domain mastery & active cycle targets',
                          borderCol: borderCol,
                          textPrim: textPrim,
                          textMuted: textMuted,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const StudentProgressView()),
                            );
                          },
                        ),
                        Divider(color: borderCol, height: 1, indent: 56),
                        _buildHubRow(
                          icon: Icons.emoji_events_outlined,
                          iconColor: const Color(0xFFF59E0B),
                          title: 'Child Milestones',
                          subtitle: 'Celebrated developmental achievements',
                          borderCol: borderCol,
                          textPrim: textPrim,
                          textMuted: textMuted,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const ChildMilestonesView()),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Section 2: Home Practice & Therapy Learning
                  Text(
                    'PRACTICE & TOOLS',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: textMuted,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: surfaceCol,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderCol, width: 1.2),
                    ),
                    child: Column(
                      children: [
                        _buildHubRow(
                          icon: Icons.record_voice_over_outlined,
                          iconColor: AppColors.accent,
                          title: 'Speech & AAC Practice Cards',
                          subtitle: 'Target vocabulary & Amharic guidance',
                          borderCol: borderCol,
                          textPrim: textPrim,
                          textMuted: textMuted,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const ParentSpeechPracticeView()),
                            );
                          },
                        ),
                        Divider(color: borderCol, height: 1, indent: 56),
                        _buildHubRow(
                          icon: Icons.smart_display_outlined,
                          iconColor: const Color(0xFFA855F7),
                          title: 'Video Modeling Guides',
                          subtitle: 'Step-by-step clinical routines for family home support',
                          borderCol: borderCol,
                          textPrim: textPrim,
                          textMuted: textMuted,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const ParentVideoModelingView()),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Section 3: Billing & Settings
                  Text(
                    'FINANCIALS & ACCOUNT',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: textMuted,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: surfaceCol,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderCol, width: 1.2),
                    ),
                    child: Column(
                      children: [
                        _buildHubRow(
                          icon: Icons.receipt_long_outlined,
                          iconColor: const Color(0xFF10B981),
                          title: 'Billing & Invoices',
                          subtitle: 'Chapa gateway, Telebirr payments & official receipts',
                          borderCol: borderCol,
                          textPrim: textPrim,
                          textMuted: textMuted,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const ParentBillingView()),
                            );
                          },
                        ),
                        Divider(color: borderCol, height: 1, indent: 56),
                        _buildHubRow(
                          icon: Icons.settings_outlined,
                          iconColor: const Color(0xFF94A3B8),
                          title: 'Settings & Security',
                          subtitle: 'Language, theme, notifications & portal safeguards',
                          borderCol: borderCol,
                          textPrim: textPrim,
                          textMuted: textMuted,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const SettingsView()),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Institutional branding & logo
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            'assets/images/logo.png',
                            width: 40,
                            height: 40,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                const SizedBox.shrink(),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Brightside Educational Center · Parent Companion v1.0.0\nSecure Institutional Clinical Care',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            color: textMuted.withValues(alpha: 0.6),
                            height: 1.4,
                          ),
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
    );
  }

  Widget _buildHubRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required Color borderCol,
    required Color textPrim,
    required Color textMuted,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: textPrim,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: Color(0xFF64748B),
            ),
          ],
        ),
      ),
    );
  }
}
