import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../../widgets/mini_app_glass_card.dart';
import '../schedule/schedule_view.dart';
import '../settings/settings_view.dart';
import 'child_journey_view.dart';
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
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final accentCol = isDark ? AppColors.brandYellow : AppColors.lightAccent;
    final accentInk = isDark ? AppColors.brandYellow : AppColors.lightAccentInk;
    final isAmharic = appState.language == AppLanguage.amharic;

    final child = appState.selectedStudent;
    final childName = child.name.isNotEmpty ? child.name : 'Linked Child';
    final initials = childName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();

    return Scaffold(
      backgroundColor: bgCol,
      body: Container(
        decoration: isDark
            ? const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(-0.85, -0.85),
                  radius: 1.35,
                  colors: [AppColors.darkBg2, AppColors.darkBg],
                ),
              )
            : null,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Top Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isAmharic ? 'ብራይትሳይድ ፖርታል' : 'BRIGHTSIDE PORTAL',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                              color: accentInk,
                            ),
                          ),
                          Text(
                            isAmharic ? 'ተጨማሪ እና ቅንብሮች' : 'More & Resources',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: textPrim,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const SettingsView()),
                        );
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.06)
                              : AppColors.lightSurface2,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.10)
                                : AppColors.lightBorder,
                          ),
                        ),
                        child: Icon(Icons.settings_outlined,
                            size: 19, color: textPrim),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  children: [
                    // Child Quick Access Card
                    MiniAppGlassCard(
                      variant: GlassCardVariant.glow,
                      padding: const EdgeInsets.all(16),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const ChildJourneyView()),
                        );
                      },
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: accentCol.withValues(alpha: 0.18),
                              shape: BoxShape.circle,
                              border: Border.all(color: accentCol, width: 1.5),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              initials.isNotEmpty ? initials : 'C',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: accentInk,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  childName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                    color: textPrim,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${child.code} · ${child.primaryDiagnosis}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    color: textSec,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded,
                              size: 20, color: accentCol),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    _SectionLabel(
                      label: isAmharic ? 'ክሊኒካዊ እና እንክብካቤ' : 'CLINICAL & CARE',
                      textSec: textSec,
                    ),
                    const SizedBox(height: 10),
                    MiniAppGlassCard(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        children: [
                          _HubRow(
                            icon: Icons.calendar_month_outlined,
                            iconColor: accentCol,
                            title: 'Therapy Schedule',
                            subtitle: 'Monthly calendar & session details',
                            textPrim: textPrim,
                            textSec: textSec,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const ScheduleView()),
                            ),
                          ),
                          _HubDivider(isDark: isDark),
                          _HubRow(
                            icon: Icons.person_outline_rounded,
                            iconColor: accentCol,
                            title: 'Clinical Profile & Dossier',
                            subtitle:
                                'Diagnosis, precautions, sensory & registration',
                            textPrim: textPrim,
                            textSec: textSec,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const StudentProfileView()),
                            ),
                          ),
                          _HubDivider(isDark: isDark),
                          _HubRow(
                            icon: Icons.description_outlined,
                            iconColor: AppColors.info,
                            title: 'Reports & Session Notes',
                            subtitle:
                                'Approved progress summaries & home guidance',
                            textPrim: textPrim,
                            textSec: textSec,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const SessionNotesView()),
                            ),
                          ),
                          _HubDivider(isDark: isDark),
                          _HubRow(
                            icon: Icons.trending_up_rounded,
                            iconColor: AppColors.success,
                            title: 'Skill Analytics & Progress',
                            subtitle:
                                'Therapy domain mastery & care plan targets',
                            textPrim: textPrim,
                            textSec: textSec,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const StudentProgressView()),
                            ),
                          ),
                          _HubDivider(isDark: isDark),
                          _HubRow(
                            icon: Icons.emoji_events_outlined,
                            iconColor: AppColors.warning,
                            title: 'Child Milestones',
                            subtitle: 'Celebrated developmental achievements',
                            textPrim: textPrim,
                            textSec: textSec,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const ChildMilestonesView()),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    _SectionLabel(
                      label: isAmharic ? 'የቤት ልምምድ እና መሳሪያዎች' : 'PRACTICE & TOOLS',
                      textSec: textSec,
                    ),
                    const SizedBox(height: 10),
                    MiniAppGlassCard(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        children: [
                          _HubRow(
                            icon: Icons.record_voice_over_outlined,
                            iconColor: accentCol,
                            title: 'Speech & AAC Practice Cards',
                            subtitle: 'Target vocabulary & Amharic guidance',
                            textPrim: textPrim,
                            textSec: textSec,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const ParentSpeechPracticeView()),
                            ),
                          ),
                          _HubDivider(isDark: isDark),
                          _HubRow(
                            icon: Icons.smart_display_outlined,
                            iconColor: const Color(0xFFA855F7),
                            title: 'Video Modeling Guides',
                            subtitle:
                                'Step-by-step clinical routines for home support',
                            textPrim: textPrim,
                            textSec: textSec,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const ParentVideoModelingView()),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    _SectionLabel(
                      label: isAmharic ? 'ክፍያ እና መለያ' : 'FINANCIALS & ACCOUNT',
                      textSec: textSec,
                    ),
                    const SizedBox(height: 10),
                    MiniAppGlassCard(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        children: [
                          _HubRow(
                            icon: Icons.receipt_long_outlined,
                            iconColor: AppColors.success,
                            title: 'Billing & Invoices',
                            subtitle:
                                'Chapa gateway, Telebirr payments & receipts',
                            textPrim: textPrim,
                            textSec: textSec,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const ParentBillingView()),
                            ),
                          ),
                          _HubDivider(isDark: isDark),
                          _HubRow(
                            icon: Icons.manage_accounts_outlined,
                            iconColor: accentCol,
                            title: 'Guardian Profile & Preferences',
                            subtitle:
                                'Linked children, alerts, language, theme & helpdesk',
                            textPrim: textPrim,
                            textSec: textSec,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const SettingsView()),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    Center(
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              'assets/images/logo.png',
                              width: 36,
                              height: 36,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) =>
                                  const SizedBox.shrink(),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Brightside Educational Center · Parent Companion\nSecure Institutional Clinical Care',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              color: textSec.withValues(alpha: 0.75),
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
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  final Color textSec;

  const _SectionLabel({required this.label, required this.textSec});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 2),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.9,
          color: textSec,
        ),
      ),
    );
  }
}

class _HubDivider extends StatelessWidget {
  final bool isDark;
  const _HubDivider({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: 62,
      color: isDark
          ? Colors.white.withValues(alpha: 0.08)
          : AppColors.lightBorder,
    );
  }
}

class _HubRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Color textPrim;
  final Color textSec;
  final VoidCallback onTap;

  const _HubRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.textPrim,
    required this.textSec,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 19),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: textPrim,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      color: textSec,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 20, color: textSec),
          ],
        ),
      ),
    );
  }
}
