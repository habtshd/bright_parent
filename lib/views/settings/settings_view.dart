import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../../widgets/common_widgets.dart';
import '../avatar_picker_dialog.dart';
import '../welcome/parent_slideshow_view.dart';
import '../parent/parent_billing_view.dart';
import '../auth/parent_login_view.dart';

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
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(
          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
        ),
        title: Text(
          'Settings',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: textPrim,
            letterSpacing: -0.3,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          // Parent Account Summary Card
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
                  child: const Icon(
                    Icons.family_restroom_outlined,
                    size: 28,
                    color: AppColors.accentDark,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appState.dashboardData?.parentName ?? (appState.hasChild ? child.registrationInfo.primaryParentName : 'Guardian Account'),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: textPrim,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        appState.hasChild ? child.registrationInfo.parentEmail : 'Connected to BrightSide Portal',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: textMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          appState.hasChild ? 'Linked Child: ${child.name}' : 'No Child Profile Linked',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accent,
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
          const CleanSectionHeader(title: 'Child & Family'),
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
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.accentDark),
                  onTap: () => AvatarPickerDialog.show(context, child),
                ),
                Divider(color: borderCol, height: 1),
                ListTile(
                  leading: const Icon(Icons.celebration_outlined, color: AppColors.accentDark),
                  title: Text(
                    'Welcoming Screen',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textPrim,
                    ),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.accentDark),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ParentSlideshowView()),
                    );
                  },
                ),
                Divider(color: borderCol, height: 1),
                ListTile(
                  leading: const Icon(Icons.receipt_long_outlined, color: Color(0xFF10B981)),
                  title: Text(
                    'Tuition & Billing',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textPrim,
                    ),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.accentDark),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ParentBillingView()),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Preferences & Theme
          const CleanSectionHeader(title: 'Preferences'),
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
                  leading: const Icon(Icons.translate_outlined, color: AppColors.accentDark),
                  title: Text(
                    'Language',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textPrim,
                    ),
                  ),
                  trailing: OutlinedButton(
                    onPressed: () {
                      final next = appState.language == AppLanguage.english
                          ? AppLanguage.amharic
                          : AppLanguage.english;
                      appState.setLanguage(next);
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      side: BorderSide(color: borderCol),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Text(
                      appState.language == AppLanguage.english ? 'አማርኛ' : 'English',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.accentDark),
                    ),
                  ),
                ),
                Divider(color: borderCol, height: 1),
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
                  value: isDark,
                  activeThumbColor: AppColors.accent,
                  onChanged: (val) => appState.toggleTheme(),
                ),
                Divider(color: borderCol, height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_outlined, color: AppColors.accentDark),
                  title: Text(
                    'Session Reminders',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textPrim,
                    ),
                  ),
                  value: true,
                  activeThumbColor: AppColors.accent,
                  onChanged: (val) {},
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Privacy & Support
          const CleanSectionHeader(title: 'Support & Safety'),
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
                    'Data Privacy',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textPrim,
                    ),
                  ),
                  trailing: Text(
                    'Protected',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF10B981),
                    ),
                  ),
                ),
                Divider(color: borderCol, height: 1),
                ListTile(
                  leading: const Icon(Icons.support_agent_outlined, color: AppColors.accentDark),
                  title: Text(
                    'Clinic Support Desk',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textPrim,
                    ),
                  ),
                  trailing: const Icon(Icons.open_in_new, size: 16),
                  onTap: () {},
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Sign Out Button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () {
                appState.logout();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const ParentLoginView()),
                  (route) => false,
                );
              },
              icon: const Icon(Icons.logout, size: 18, color: Color(0xFFE11D48)),
              label: Text(
                'Sign Out of Parent Portal',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFE11D48),
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFFDA4AF)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Version badge
          Center(
            child: Text(
              'Brightside Parent Companion v1.0.0\nDedicated Family Care & Progress Monitoring',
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
