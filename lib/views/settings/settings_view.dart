import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_state.dart';
import '../../widgets/common_widgets.dart';
import '../avatar_picker_dialog.dart';
import '../welcome/parent_slideshow_view.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    final child = appState.selectedStudent;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Settings',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          // Profile Summary Card for Parent
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: surfaceCol,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderCol, width: 1),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.accent.withValues(alpha: 0.18),
                  child: Text(
                    'P',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.accentDark,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Parent Account',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: textPrim,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'parent@brightside.org',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: textMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Child: ${child.name}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accentDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Family & Child Settings
          const CleanSectionHeader(
            title: 'Child & Family Care',
            subtitle: 'Linked profile and welcoming experience',
          ),
          const SizedBox(height: 8),

          Material(
            color: surfaceCol,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: borderCol, width: 1),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: AvatarBadge(avatar: child.avatar, size: 36),
                  title: Text(
                    'Privacy Avatar',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textPrim,
                    ),
                  ),
                  subtitle: Text(
                    'Badge: ${child.avatar.code} • Color: ${child.avatar.label}',
                    style: GoogleFonts.plusJakartaSans(fontSize: 12, color: textMuted),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.accentDark),
                  onTap: () => AvatarPickerDialog.show(context, child),
                ),
                Divider(color: borderCol, height: 1),
                ListTile(
                  leading: const Icon(Icons.celebration_outlined, color: AppColors.accentDark),
                  title: Text(
                    'View Welcoming Screen',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textPrim,
                    ),
                  ),
                  subtitle: Text(
                    'Revisit child snapshot and milestone intro',
                    style: GoogleFonts.plusJakartaSans(fontSize: 12, color: textMuted),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.accentDark),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ParentSlideshowView()),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Preferences & Theme
          const CleanSectionHeader(
            title: 'Appearance & System',
            subtitle: '60-30-10 palette and display configuration',
          ),
          const SizedBox(height: 8),

          Material(
            color: surfaceCol,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: borderCol, width: 1),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(
                    isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                    color: AppColors.accentDark,
                  ),
                  title: Text(
                    'Dark Mode',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textPrim,
                    ),
                  ),
                  subtitle: Text(
                    isDark ? 'Deep slate and dark card surfaces' : 'Clean porcelain canvas',
                    style: GoogleFonts.plusJakartaSans(fontSize: 12, color: textMuted),
                  ),
                  value: isDark,
                  activeColor: AppColors.accent,
                  onChanged: (val) => appState.toggleTheme(),
                ),
                Divider(color: borderCol, height: 1),
                ListTile(
                  leading: const Icon(Icons.notifications_outlined, color: AppColors.accentDark),
                  title: Text(
                    'Session Reminders',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textPrim,
                    ),
                  ),
                  subtitle: Text(
                    'Receive 1-hour pre-session notifications',
                    style: GoogleFonts.plusJakartaSans(fontSize: 12, color: textMuted),
                  ),
                  trailing: Switch(
                    value: true,
                    activeColor: AppColors.accent,
                    onChanged: (val) {},
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Privacy & Support
          const CleanSectionHeader(
            title: 'Privacy & Safety',
            subtitle: 'Anonymized identity compliance',
          ),
          const SizedBox(height: 8),

          Material(
            color: surfaceCol,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: borderCol, width: 1),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined, color: AppColors.success),
                  title: Text(
                    'Data Privacy Compliance',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textPrim,
                    ),
                  ),
                  subtitle: Text(
                    'Zero student photos stored • Anonymous identifiers active',
                    style: GoogleFonts.plusJakartaSans(fontSize: 12, color: textMuted),
                  ),
                ),
                Divider(color: borderCol, height: 1),
                ListTile(
                  leading: const Icon(Icons.support_agent_outlined, color: AppColors.accentDark),
                  title: Text(
                    'Brightside Support Desk',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textPrim,
                    ),
                  ),
                  subtitle: Text(
                    'help@brightside.org • Center front desk',
                    style: GoogleFonts.plusJakartaSans(fontSize: 12, color: textMuted),
                  ),
                  trailing: const Icon(Icons.open_in_new, size: 16),
                  onTap: () {},
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Version badge
          Center(
            child: Text(
              'Brightside Parent Companion v1.0.0\nSecure & Child-First Care',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                color: textMuted,
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
