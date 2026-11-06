import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../avatar_picker_dialog.dart';
import '../welcome/parent_slideshow_view.dart';
import '../parent/parent_billing_view.dart';
import '../auth/parent_login_view.dart';
import '../../services/biometric_service.dart';
import '../../services/secure_storage_service.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgCol = isDark ? AppColors.darkBg : AppColors.lightBg;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final surfaceSubtle = isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    final child = appState.selectedStudent;
    final students = appState.students.isNotEmpty ? appState.students : [child];

    return Scaffold(
      backgroundColor: bgCol,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ── Static Header (Pinned at top) ──────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              color: bgCol,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      size: 22,
                    ),
                    color: textMuted,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                    },
                  ),
                  const SizedBox(width: 14),
                  Text(
                    'Settings',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: textPrim,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.help_outline_rounded, size: 22),
                    color: textMuted,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: surfaceCol,
                          content: Text(
                            'Brightside Parent Companion · Clinical Support Desk: help@brightside.org',
                            style: GoogleFonts.plusJakartaSans(color: textPrim),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // ── Scrollable Settings Body ──────────────────────────────────
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
                children: [
                  // 1. Parent Account Summary Card (Matches Home gold avatar aesthetic)
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: surfaceCol,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderCol, width: 1.2),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: const BoxDecoration(
                            color: AppColors.accent,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            (appState.dashboardData?.parentName.isNotEmpty == true
                                    ? appState.dashboardData!.parentName[0]
                                    : 'H')
                                .toUpperCase(),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.accentInk,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                appState.dashboardData?.parentName.isNotEmpty == true
                                    ? appState.dashboardData!.parentName
                                    : 'habte',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: textPrim,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Guardian Account · Verified Family',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: textMuted,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.badgeInactiveBg,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'Linked: ${child.name}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.badgeInactiveText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 2. Child Switcher Section
                  Text(
                    'Active Child Profile',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: textMuted,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: List.generate(students.length, (index) {
                      final s = students[index];
                      final isSelected = s.id == child.id;
                      final sFirstName = s.name.split(' ').first;
                      final sInitials = s.name.split(' ').length > 1
                          ? '${s.name.split(' ')[0][0]}${s.name.split(' ')[1][0]}'.toUpperCase()
                          : sFirstName.substring(0, 2).toUpperCase();

                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: InkWell(
                          onTap: () => appState.selectStudent(s),
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.accent : surfaceCol,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected ? AppColors.accent : borderCol,
                                width: 1.2,
                              ),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 11,
                                  backgroundColor: isSelected
                                      ? AppColors.accentInk.withValues(alpha: 0.2)
                                      : surfaceSubtle,
                                  child: Text(
                                    sInitials,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      color: isSelected ? AppColors.accentInk : textMuted,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  sFirstName,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                    color: isSelected ? AppColors.accentInk : textPrim,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),

                  // 3. Quick Portal Links Card
                  Text(
                    'Portal Features',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: textMuted,
                      letterSpacing: 0.5,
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
                        _buildSettingsRow(
                          icon: Icons.shield_outlined,
                          iconColor: AppColors.accent,
                          title: 'Student Privacy Avatar',
                          subtitle: 'Change privacy avatar code',
                          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.accent),
                          onTap: () => AvatarPickerDialog.show(context, child),
                        ),
                        Divider(color: borderCol, height: 1, indent: 56),
                        _buildSettingsRow(
                          icon: Icons.receipt_long_outlined,
                          iconColor: const Color(0xFF10B981),
                          title: 'Billing & Invoices',
                          subtitle: 'Chapa gateway & Telebirr receipts',
                          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.accent),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const ParentBillingView()),
                            );
                          },
                        ),
                        Divider(color: borderCol, height: 1, indent: 56),
                        _buildSettingsRow(
                          icon: Icons.slideshow_rounded,
                          iconColor: const Color(0xFF3B82F6),
                          title: 'Welcoming Overview Slides',
                          subtitle: 'Learn about the 4 therapy domains',
                          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.accent),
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

                  // 4. Preferences & Notifications Card
                  Text(
                    'Preferences & Alerts',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: textMuted,
                      letterSpacing: 0.5,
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
                        _buildSettingsRow(
                          icon: Icons.translate_rounded,
                          iconColor: AppColors.accent,
                          title: 'Language / ቋንቋ',
                          subtitle: appState.language == AppLanguage.english ? 'English (Current)' : 'አማርኛ (አሁን የሚሰራ)',
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: surfaceSubtle,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: borderCol),
                            ),
                            child: Text(
                              appState.language == AppLanguage.english ? 'አማርኛ' : 'English',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.accent,
                              ),
                            ),
                          ),
                          onTap: () {
                            final next = appState.language == AppLanguage.english
                                ? AppLanguage.amharic
                                : AppLanguage.english;
                            appState.setLanguage(next);
                          },
                        ),
                        Divider(color: borderCol, height: 1, indent: 56),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: AppColors.accent.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.dark_mode_outlined,
                                  color: AppColors.accent,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Midnight Dark Theme',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: textPrim,
                                      ),
                                    ),
                                    Text(
                                      'Optimized for clinical contrast',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11.5,
                                        color: textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: isDark,
                                activeThumbColor: AppColors.accent,
                                activeTrackColor: AppColors.accent.withValues(alpha: 0.3),
                                onChanged: (val) => appState.toggleTheme(),
                              ),
                            ],
                          ),
                        ),
                        Divider(color: borderCol, height: 1, indent: 56),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF10B981).withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.notifications_active_outlined,
                                  color: Color(0xFF10B981),
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Session Reminders',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: textPrim,
                                      ),
                                    ),
                                    Text(
                                      appState.isFirebaseConfigured
                                          ? 'Push alerts for sessions, reports & messages'
                                          : 'Firebase awaiting google-services.json',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11.5,
                                        color: textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: appState.notificationsEnabled,
                                activeThumbColor: AppColors.accent,
                                activeTrackColor: AppColors.accent.withValues(alpha: 0.3),
                                onChanged: (val) async {
                                  appState.toggleNotifications(val);
                                  if (val) {
                                    await appState.requestPushPermissions();
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                        Divider(color: borderCol, height: 1, indent: 56),
                        _buildSettingsRow(
                          icon: Icons.send_to_mobile_rounded,
                          iconColor: const Color(0xFF38BDF8),
                          title: 'Test Push Notification',
                          subtitle: 'Trigger a real verification alert via server FCM',
                          trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.accent),
                          onTap: () async {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Requesting test push notification from backend...'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                            final res = await appState.sendTestPushNotification();
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).hideCurrentSnackBar();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  res.isSuccess
                                      ? 'Test push dispatched to registered device!'
                                      : (res.errorMessage ?? 'Could not send test push.'),
                                ),
                                backgroundColor: res.isSuccess ? AppColors.success : const Color(0xFFDC2626),
                              ),
                            );
                          },
                        ),
                        _BiometricSettingTile(
                          borderCol: borderCol,
                          textPrim: textPrim,
                          textMuted: textMuted,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 5. Institutional Compliance Notice Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: surfaceSubtle,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderCol, width: 1.2),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.verified_user_outlined, size: 22, color: Color(0xFF10B981)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Institutional encrypted portal · Compliant with child health privacy standards.',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              color: textMuted,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 6. Sign Out Button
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
                      icon: const Icon(Icons.logout_rounded, size: 18, color: Color(0xFFEF4444)),
                      label: Text(
                        'Sign Out of Parent Portal',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFEF4444),
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: const Color(0xFFEF4444).withValues(alpha: 0.5), width: 1.2),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Footer
                  Center(
                    child: Text(
                      'Brightside Educational Center · Addis Ababa\nParent Companion v1.0.0',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: textMuted.withValues(alpha: 0.7),
                        height: 1.4,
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

  Widget _buildSettingsRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required Widget trailing,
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
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 18),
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
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      color: AppColors.darkTextMuted,
                    ),
                  ),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}

class _BiometricSettingTile extends StatefulWidget {
  final Color borderCol;
  final Color textPrim;
  final Color textMuted;

  const _BiometricSettingTile({
    required this.borderCol,
    required this.textPrim,
    required this.textMuted,
  });

  @override
  State<_BiometricSettingTile> createState() => _BiometricSettingTileState();
}

class _BiometricSettingTileState extends State<_BiometricSettingTile> {
  bool _isAvailable = false;
  bool _isEnabled = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    final available = await BiometricService().canCheckBiometrics();
    final enabled = await SecureStorageService().isBiometricsEnabled();
    if (mounted) {
      setState(() {
        _isAvailable = available;
        _isEnabled = enabled;
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleBiometrics(bool value) async {
    if (value) {
      // Prompt user to verify biometrics or device PIN before enabling
      final success = await BiometricService().authenticate(
        localizedReason: 'Confirm fingerprint or face recognition to enable biometric lock.',
      );
      if (success) {
        await SecureStorageService().setBiometricsEnabled(true);
        if (mounted) setState(() => _isEnabled = true);
      }
    } else {
      await SecureStorageService().setBiometricsEnabled(false);
      if (mounted) setState(() => _isEnabled = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || !_isAvailable) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        Divider(color: widget.borderCol, height: 1, indent: 56),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.fingerprint_rounded,
                  color: AppColors.accent,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Biometric App Lock',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: widget.textPrim,
                      ),
                    ),
                    Text(
                      'Unlock family portal with fingerprint or Face ID',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        color: widget.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _isEnabled,
                activeThumbColor: AppColors.accent,
                activeTrackColor: AppColors.accent.withValues(alpha: 0.3),
                onChanged: _toggleBiometrics,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
