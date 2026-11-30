import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../../services/biometric_service.dart';
import '../../services/secure_storage_service.dart';
import '../../widgets/mini_app_glass_card.dart';
import '../auth/parent_login_view.dart';
import '../avatar_picker_dialog.dart';
import '../parent/parent_billing_view.dart';
import '../welcome/parent_slideshow_view.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgCol = isDark ? AppColors.darkBg : AppColors.lightBg;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final accentCol = isDark ? AppColors.brandYellow : AppColors.lightAccent;
    final accentInk = isDark ? AppColors.brandYellow : AppColors.lightAccentInk;
    final emerald = isDark ? AppColors.success : AppColors.lightSuccess;
    final isAmharic = appState.language == AppLanguage.amharic;

    final child = appState.selectedStudent;
    final students = appState.students;
    final parentName = appState.dashboardData?.parentName.isNotEmpty == true
        ? appState.dashboardData!.parentName
        : (appState.parentName.isNotEmpty ? appState.parentName : 'Parent Guardian');
    final parentEmail = appState.parentEmail.isNotEmpty
        ? appState.parentEmail
        : 'guardian@brightside.com';
    final parentPhone = appState.parentPhone.isNotEmpty
        ? appState.parentPhone
        : '+251 91 123 4561';
    final pInitial =
        parentName.trim().isNotEmpty ? parentName.trim()[0].toUpperCase() : 'P';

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
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
            children: [
              // Header
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (Navigator.canPop(context)) ...[
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.06)
                              : AppColors.lightSurface2,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.10)
                                : AppColors.lightBorder,
                          ),
                        ),
                        child: Icon(Icons.arrow_back_rounded,
                            size: 18, color: textPrim),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isAmharic ? 'የወላጅ ፖርታል' : 'PARENT PORTAL',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                            color: accentInk,
                          ),
                        ),
                        Text(
                          isAmharic
                              ? 'የወላጅ መገለጫ እና ምርጫዎች'
                              : 'Guardian Profile & Preferences',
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
                ],
              ),
              const SizedBox(height: 6),
              Text(
                isAmharic
                    ? 'የቤተሰብ መለያ ዝርዝሮችን እና የክሊኒክ ማሳወቂያዎችን ያስተዳድሩ።'
                    : 'Manage your family account details and clinic communication preferences.',
                style: GoogleFonts.plusJakartaSans(fontSize: 12.5, color: textSec),
              ),
              const SizedBox(height: 18),

              // 1. Guardian Identity Card
              MiniAppGlassCard(
                variant: GlassCardVariant.glow,
                showCornerGlow: true,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: accentCol.withValues(alpha: 0.18),
                            border: Border.all(
                              color: accentCol.withValues(alpha: 0.65),
                              width: 2,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            pInitial,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 20,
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
                                isAmharic ? 'ዋና ወላጅ / አሳዳጊ' : 'PRIMARY GUARDIAN',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                  color: accentInk,
                                ),
                              ),
                              Text(
                                parentName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: textPrim,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(Icons.verified_user_rounded,
                                      size: 13, color: emerald),
                                  const SizedBox(width: 5),
                                  Text(
                                    isAmharic
                                        ? 'የተረጋገጠ የወላጅ መለያ'
                                        : 'Verified Parent Account',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11.5,
                                      color: textSec,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Divider(
                      height: 1,
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : AppColors.lightBorder,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: MiniAppInsetBox(
                            padding: const EdgeInsets.all(11),
                            child: Row(
                              children: [
                                Icon(Icons.mail_outline_rounded,
                                    size: 16, color: accentCol),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'EMAIL ADDRESS',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w800,
                                          color: textSec,
                                        ),
                                      ),
                                      Text(
                                        parentEmail,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: textPrim,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: MiniAppInsetBox(
                            padding: const EdgeInsets.all(11),
                            child: Row(
                              children: [
                                Icon(Icons.phone_outlined,
                                    size: 16, color: accentCol),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'REGISTERED PHONE',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w800,
                                          color: textSec,
                                        ),
                                      ),
                                      Text(
                                        parentPhone,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: textPrim,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 2. Linked Children Overview Card
              MiniAppGlassCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.favorite_rounded,
                                size: 16, color: Color(0xFFFB7185)),
                            const SizedBox(width: 8),
                            Text(
                              'LINKED CHILDREN (${students.length})',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.7,
                                color: textPrim,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'ENROLLED STUDENTS',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: textSec,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Divider(
                      height: 1,
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : AppColors.lightBorder,
                    ),
                    const SizedBox(height: 12),
                    if (students.isEmpty)
                      MiniAppInsetBox(
                        padding: const EdgeInsets.all(14),
                        child: Text(
                          'No student profiles currently linked to your guardian account. Please contact reception.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                              fontSize: 12, color: textSec),
                        ),
                      )
                    else
                      Column(
                        children: students.map((s) {
                          final isSelected = s.id == child.id;
                          final initials = s.name
                              .trim()
                              .split(RegExp(r'\s+'))
                              .where((p) => p.isNotEmpty)
                              .take(2)
                              .map((p) => p[0].toUpperCase())
                              .join();
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.brandYellow
                                        .withValues(alpha: 0.12)
                                    : (isDark
                                        ? Colors.white.withValues(alpha: 0.04)
                                        : AppColors.lightSurface2),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.brandYellow
                                          .withValues(alpha: 0.45)
                                      : (isDark
                                          ? Colors.white.withValues(alpha: 0.10)
                                          : AppColors.lightBorder),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: accentCol.withValues(alpha: 0.18),
                                      border: Border.all(
                                        color: isSelected
                                            ? accentCol
                                            : textSec.withValues(alpha: 0.3),
                                        width: 1.5,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      initials.isNotEmpty ? initials : 'C',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: accentInk,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                s.name,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: textPrim,
                                                ),
                                              ),
                                            ),
                                            if (isSelected) ...[
                                              const SizedBox(width: 6),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 7,
                                                        vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: AppColors.brandYellow,
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                child: Text(
                                                  'ACTIVE',
                                                  style: GoogleFonts
                                                      .plusJakartaSans(
                                                    fontSize: 9,
                                                    fontWeight: FontWeight.w800,
                                                    color: Colors.black,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        Text(
                                          s.primaryDiagnosis,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11.5,
                                            color: textSec,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (!isSelected)
                                    OutlinedButton(
                                      onPressed: () =>
                                          appState.selectStudent(s),
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 6),
                                        minimumSize: Size.zero,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                      child: Text(
                                        'Select',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 3. Communication & Alerts + Portal Preferences
              MiniAppGlassCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.notifications_none_rounded,
                            size: 17, color: accentCol),
                        const SizedBox(width: 8),
                        Text(
                          isAmharic
                              ? 'መገናኛ እና ምርጫዎች'
                              : 'COMMUNICATION & PREFERENCES',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                            color: textPrim,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Divider(
                      height: 1,
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : AppColors.lightBorder,
                    ),
                    const SizedBox(height: 8),
                    _SettingsActionTile(
                      icon: Icons.translate_rounded,
                      iconColor: accentCol,
                      title: 'Language / ቋንቋ',
                      subtitle: isAmharic
                          ? 'አማርኛ (አሁን የሚሰራ)'
                          : 'English (Current)',
                      textPrim: textPrim,
                      textSec: textSec,
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.brandYellow.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.brandYellow.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          isAmharic ? 'English' : 'አማርኛ',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: accentInk,
                          ),
                        ),
                      ),
                      onTap: () {
                        appState.setLanguage(
                          isAmharic
                              ? AppLanguage.english
                              : AppLanguage.amharic,
                        );
                      },
                    ),
                    _SettingsSwitchTile(
                      icon: Icons.dark_mode_outlined,
                      iconColor: accentCol,
                      title: 'Midnight Dark Theme',
                      subtitle: 'Optimized obsidian & Brightside yellow UI',
                      value: isDark,
                      textPrim: textPrim,
                      textSec: textSec,
                      onChanged: (_) => appState.toggleTheme(),
                    ),
                    _SettingsSwitchTile(
                      icon: Icons.notifications_active_outlined,
                      iconColor: emerald,
                      title: 'Session & Report Alerts',
                      subtitle: appState.isFirebaseConfigured
                          ? 'Push alerts for sessions, reports & announcements'
                          : 'Alerts active when connected to clinic server',
                      value: appState.notificationsEnabled,
                      textPrim: textPrim,
                      textSec: textSec,
                      onChanged: (val) async {
                        appState.toggleNotifications(val);
                        if (val) {
                          await appState.requestPushPermissions();
                        }
                      },
                    ),
                    _SettingsActionTile(
                      icon: Icons.send_to_mobile_rounded,
                      iconColor: AppColors.info,
                      title: 'Test Push Notification',
                      subtitle: 'Verify alert delivery with clinic server',
                      textPrim: textPrim,
                      textSec: textSec,
                      trailing:
                          Icon(Icons.chevron_right_rounded, color: accentCol),
                      onTap: () async {
                        final res = await appState.sendTestPushNotification();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              res.isSuccess
                                  ? 'Test push dispatched!'
                                  : (res.errorMessage ??
                                      'Could not send test push.'),
                            ),
                          ),
                        );
                      },
                    ),
                    _BiometricSettingTile(
                      textPrim: textPrim,
                      textSec: textSec,
                      accentCol: accentCol,
                    ),
                    if (appState.hasChild)
                      _SettingsActionTile(
                        icon: Icons.shield_outlined,
                        iconColor: accentCol,
                        title: 'Student Privacy Avatar',
                        subtitle: 'Change privacy avatar code',
                        textPrim: textPrim,
                        textSec: textSec,
                        trailing:
                            Icon(Icons.chevron_right_rounded, color: accentCol),
                        onTap: () => AvatarPickerDialog.show(context, child),
                      ),
                    _SettingsActionTile(
                      icon: Icons.receipt_long_outlined,
                      iconColor: emerald,
                      title: 'Billing & Invoices',
                      subtitle: 'Chapa gateway & Telebirr receipts',
                      textPrim: textPrim,
                      textSec: textSec,
                      trailing:
                          Icon(Icons.chevron_right_rounded, color: accentCol),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const ParentBillingView()),
                        );
                      },
                    ),
                    _SettingsActionTile(
                      icon: Icons.slideshow_rounded,
                      iconColor: AppColors.info,
                      title: 'Welcome Overview Slides',
                      subtitle: 'Learn about the 4 therapy domains',
                      textPrim: textPrim,
                      textSec: textSec,
                      trailing:
                          Icon(Icons.chevron_right_rounded, color: accentCol),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const ParentSlideshowView()),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 4. BrightSide Center Helpdesk (matching ParentSettingsPage.tsx)
              MiniAppGlassCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.apartment_rounded,
                            size: 17, color: accentCol),
                        const SizedBox(width: 8),
                        Text(
                          'BRIGHTSIDE CENTER HELPDESK',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                            color: textPrim,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Divider(
                      height: 1,
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : AppColors.lightBorder,
                    ),
                    const SizedBox(height: 12),
                    _HelpdeskInfoBox(
                      icon: Icons.location_on_outlined,
                      iconColor: accentCol,
                      label: 'CLINIC ADDRESS',
                      value:
                          'Bole Subcity, Near Atlas Hotel, Addis Ababa, Ethiopia',
                      textPrim: textPrim,
                      textSec: textSec,
                    ),
                    const SizedBox(height: 8),
                    _HelpdeskInfoBox(
                      icon: Icons.phone_in_talk_outlined,
                      iconColor: emerald,
                      label: 'FRONT DESK & INTAKE HOTLINE',
                      value: '+251 91 123 4567 • +251 11 661 2345',
                      textPrim: textPrim,
                      textSec: textSec,
                    ),
                    const SizedBox(height: 8),
                    _HelpdeskInfoBox(
                      icon: Icons.access_time_rounded,
                      iconColor: AppColors.info,
                      label: 'WORKING HOURS',
                      value: 'Monday – Saturday: 8:00 AM – 5:30 PM (EAT)',
                      textPrim: textPrim,
                      textSec: textSec,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // 5. Sign Out Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () {
                    appState.logout();
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ParentLoginView()),
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.logout_rounded,
                      size: 18, color: AppColors.error),
                  label: Text(
                    isAmharic ? 'ከመተግበሪያው ውጣ' : 'Sign Out of Parent Portal',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.error,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                        color: AppColors.error.withValues(alpha: 0.45)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsActionTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget trailing;
  final Color textPrim;
  final Color textSec;
  final VoidCallback onTap;

  const _SettingsActionTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.textPrim,
    required this.textSec,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: textPrim,
                    ),
                  ),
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
            trailing,
          ],
        ),
      ),
    );
  }
}

class _SettingsSwitchTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final Color textPrim;
  final Color textSec;
  final ValueChanged<bool> onChanged;

  const _SettingsSwitchTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.textPrim,
    required this.textSec,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: textPrim,
                  ),
                ),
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
          Switch(
            value: value,
            activeThumbColor: AppColors.brandYellow,
            activeTrackColor: AppColors.brandYellow.withValues(alpha: 0.35),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _HelpdeskInfoBox extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final Color textPrim;
  final Color textSec;

  const _HelpdeskInfoBox({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.textPrim,
    required this.textSec,
  });

  @override
  Widget build(BuildContext context) {
    return MiniAppInsetBox(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: iconColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: textSec,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: textPrim,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BiometricSettingTile extends StatefulWidget {
  final Color textPrim;
  final Color textSec;
  final Color accentCol;

  const _BiometricSettingTile({
    required this.textPrim,
    required this.textSec,
    required this.accentCol,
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
      final success = await BiometricService().authenticate(
        localizedReason:
            'Confirm fingerprint or face recognition to enable biometric lock.',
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

    return _SettingsSwitchTile(
      icon: Icons.fingerprint_rounded,
      iconColor: widget.accentCol,
      title: 'Biometric App Lock',
      subtitle: 'Unlock family portal with fingerprint or Face ID',
      value: _isEnabled,
      textPrim: widget.textPrim,
      textSec: widget.textSec,
      onChanged: _toggleBiometrics,
    );
  }
}
