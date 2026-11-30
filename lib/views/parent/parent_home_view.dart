import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/network/api_result.dart';
import '../../core/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../../widgets/brightside_logo.dart';
import '../../widgets/mini_app_glass_card.dart';
import '../schedule/schedule_view.dart';
import 'parent_notifications_modal.dart';
import 'student_profile_view.dart';

class ParentHomeView extends StatelessWidget {
  final void Function(int)? onNavigateToTab;

  const ParentHomeView({super.key, this.onNavigateToTab});

  void _openChildTab(BuildContext context) {
    if (onNavigateToTab != null) {
      onNavigateToTab!(1);
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const StudentProfileView()),
      );
    }
  }

  void _openSchedule(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ScheduleView()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgCol = isDark ? AppColors.darkBg : AppColors.lightBg;
    final accentCol = isDark ? AppColors.brandYellow : AppColors.lightAccent;

    return Scaffold(
      backgroundColor: bgCol,
      body: Container(
        decoration: isDark
            ? const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(-0.85, -0.85),
                  radius: 1.35,
                  colors: [
                    AppColors.darkBg2,
                    AppColors.darkBg,
                  ],
                ),
              )
            : null,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _TopUtilityBar(appState: appState),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => appState.loadParentData(),
                  color: accentCol,
                  backgroundColor:
                      isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  child: _buildBody(context, appState),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, AppState appState) {
    final dash = appState.dashboardData;

    if (appState.isLoading && dash == null) {
      return const _DashboardSkeleton();
    }

    if (appState.hasNetworkError && dash == null) {
      return _DashboardErrorState(
        message: appState.apiError,
        onRetry: () => appState.loadParentData(),
      );
    }

    final child = _resolveChildSummary(appState);
    final parentName = dash?.parentName.isNotEmpty == true
        ? dash!.parentName
        : (appState.parentName.isNotEmpty ? appState.parentName : 'Parent');

    if (child == null) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          _ParentHeaderSection(
            parentName: parentName,
            childFirstName: appState.translate('your child', 'ልጅዎ'),
            avatarUrl: dash?.parentAvatarUrl,
          ),
          const SizedBox(height: 20),
          MiniAppGlassCard(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.brandYellow.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.brandYellow.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Icon(
                    Icons.favorite_rounded,
                    size: 28,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.brandYellow
                        : AppColors.lightAccent,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  appState.translate(
                    'Welcome to BrightSide Parent Portal',
                    'እንኳን ወደ ብራይትሳይድ የወላጅ ፖርታል በደህና መጡ',
                  ),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  appState.translate(
                    'No active student profile is linked to your guardian account yet. Please contact BrightSide reception to connect your child\'s profile.',
                    'ከእርስዎ መለያ ጋር የተገናኘ የተማሪ መገለጫ ገና የለም። እባክዎ የብራይትሳይድ መቀበያን ያነጋግሩ።',
                  ),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    final upcoming = _resolveUpcomingSession(appState);
    final latestReport = _resolveLatestReport(appState);
    final progressList = dash?.recentProgress ?? const <ParentProgressHighlight>[];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        if (appState.hasNetworkError && appState.apiError != null) ...[
          _OfflineRetryBanner(
            appState: appState,
            onRetry: () => appState.loadParentData(),
          ),
          const SizedBox(height: 14),
        ],

        // 1. Parent Header Greeting
        _ParentHeaderSection(
          parentName: parentName,
          childFirstName: child.firstName,
          avatarUrl: dash?.parentAvatarUrl,
        ),
        const SizedBox(height: 20),

        // 2. Child Overview Hero Card
        _ChildHeroCard(
          child: child,
          onTap: () => _openChildTab(context),
        ),
        const SizedBox(height: 20),

        // 3. Clinic Announcements & Reminders
        _ClinicNoticesCard(
          announcements: appState.announcements,
          isAmharic: appState.language == AppLanguage.amharic,
        ),
        const SizedBox(height: 20),

        // 4. Companion Quick Actions
        _QuickActionsSection(
          isAmharic: appState.language == AppLanguage.amharic,
          onJourneyTap: () => _openChildTab(context),
          onReportsTap: () => onNavigateToTab?.call(2),
          onMessageTap: () => onNavigateToTab?.call(3),
        ),
        const SizedBox(height: 20),

        // 5. Upcoming Session Card
        _UpcomingSessionCard(
          session: upcoming,
          isAmharic: appState.language == AppLanguage.amharic,
          onViewDetails: () => _openSchedule(context),
        ),
        const SizedBox(height: 20),

        // 6. Latest Therapist Update Card
        _LatestReportCard(
          report: latestReport,
          isAmharic: appState.language == AppLanguage.amharic,
          onViewReport: () => onNavigateToTab?.call(2),
        ),
        const SizedBox(height: 20),

        // 7. Recent Progress Highlights
        _RecentProgressCard(
          progressList: progressList,
          isAmharic: appState.language == AppLanguage.amharic,
        ),
      ],
    );
  }

  ParentChildSummary? _resolveChildSummary(AppState appState) {
    if (appState.dashboardData?.child != null) {
      return appState.dashboardData!.child;
    }
    if (appState.students.isEmpty) return null;
    final st = appState.selectedStudent;
    if (st.id.isEmpty) return null;
    final parts = st.name.trim().split(RegExp(r'\s+'));
    return ParentChildSummary(
      id: st.id,
      fullName: st.name,
      firstName: parts.isNotEmpty ? parts.first : st.name,
      lastName: parts.length > 1 ? parts.sublist(1).join(' ') : '',
      age: int.tryParse(st.age.replaceAll(RegExp(r'[^0-9]'), '')) ?? 4,
      dob: st.dob,
      status: st.supportLevel,
      progressMessage: 'Making steady progress 🌱',
      therapyFocus: st.programName
          .split('&')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
    );
  }

  ParentUpcomingSession? _resolveUpcomingSession(AppState appState) {
    if (appState.dashboardData?.upcomingSession != null) {
      return appState.dashboardData!.upcomingSession;
    }
    if (appState.sessions.isEmpty) return null;
    final s = appState.sessions.first;
    return ParentUpcomingSession(
      id: s.id,
      serviceName: s.therapyType,
      sessionDate: s.dayOfWeek,
      formattedTime: s.time,
      therapistName: s.therapistName,
      location: s.room,
      status: s.status,
    );
  }

  ParentReportPreview? _resolveLatestReport(AppState appState) {
    if (appState.dashboardData?.latestReport != null) {
      return appState.dashboardData!.latestReport;
    }
    if (appState.sessionNotes.isEmpty) return null;
    final n = appState.sessionNotes.first;
    return ParentReportPreview(
      id: n.id,
      title: n.discipline,
      generatedDate: n.date,
      summary: n.summary,
      authorName: n.therapistName,
    );
  }
}

class _TopUtilityBar extends StatelessWidget {
  final AppState appState;

  const _TopUtilityBar({required this.appState});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface2Col = isDark ? AppColors.darkSurface2 : AppColors.lightSurface2;
    final borderCol = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : AppColors.lightBorder;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final accentCol = isDark ? AppColors.brandYellow : AppColors.lightAccent;
    final unreadCount = appState.unreadNotificationCount;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const BrightsideHeaderBrand(),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _UtilityIconButton(
                icon: isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                surfaceColor: surface2Col,
                borderColor: borderCol,
                iconColor: textSec,
                onTap: () => appState.toggleTheme(),
              ),
              const SizedBox(width: 8),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  _UtilityIconButton(
                    icon: Icons.notifications_none_rounded,
                    surfaceColor: surface2Col,
                    borderColor: borderCol,
                    iconColor: textSec,
                    onTap: () => ParentNotificationsModal.show(context),
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: accentCol,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UtilityIconButton extends StatelessWidget {
  final IconData icon;
  final Color surfaceColor;
  final Color borderColor;
  final Color iconColor;
  final VoidCallback onTap;

  const _UtilityIconButton({
    required this.icon,
    required this.surfaceColor,
    required this.borderColor,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: 1),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 19, color: iconColor),
      ),
    );
  }
}

class _ParentHeaderSection extends StatelessWidget {
  final String parentName;
  final String childFirstName;
  final String? avatarUrl;

  const _ParentHeaderSection({
    required this.parentName,
    required this.childFirstName,
    this.avatarUrl,
  });

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context, listen: false);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final accentCol = isDark ? AppColors.brandYellow : AppColors.lightAccent;
    final initial = parentName.trim().isNotEmpty
        ? parentName.trim()[0].toUpperCase()
        : 'P';

    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: accentCol.withValues(alpha: 0.16),
            border: Border.all(color: accentCol.withValues(alpha: 0.55), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: accentCol.withValues(alpha: 0.18),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            initial,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.brandYellow : AppColors.lightAccentInk,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                appState.translate(
                  'Welcome, $parentName',
                  'እንኳን ደህና መጡ፣ $parentName',
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: textPrim,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                appState.translate(
                  "Here is $childFirstName's therapy progress today.",
                  'የ$childFirstName የዛሬው የቴራፒ እድገት እነሆ።',
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: textSec,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ChildHeroCard extends StatelessWidget {
  final ParentChildSummary child;
  final VoidCallback onTap;

  const _ChildHeroCard({
    required this.child,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context, listen: false);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final accentCol = isDark ? AppColors.brandYellow : AppColors.lightAccent;
    final isPending = child.status.toLowerCase().contains('pending');
    final statusCol = isPending
        ? AppColors.warning
        : (isDark ? AppColors.success : AppColors.lightSuccess);

    final nameParts = child.fullName.trim().split(RegExp(r'\s+'));
    final initials = nameParts.length >= 2
        ? '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase()
        : (child.fullName.isNotEmpty ? child.fullName[0].toUpperCase() : 'C');

    return MiniAppGlassCard(
      variant: GlassCardVariant.hero,
      showCornerGlow: true,
      padding: const EdgeInsets.all(22),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: Child avatar + identity + chevron
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accentCol.withValues(alpha: 0.16),
                  border: Border.all(
                    color: accentCol.withValues(alpha: 0.6),
                    width: 2,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  initials,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: isDark ? AppColors.brandYellow : AppColors.lightAccentInk,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      child.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: textPrim,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          appState.translate('Age ${child.age}', 'ዕድሜ ${child.age}'),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: textSec,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: statusCol.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: statusCol.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.verified_user_rounded, size: 12, color: statusCol),
                              const SizedBox(width: 4),
                              Text(
                                child.status,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: statusCol,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(9),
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
                child: Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: textSec,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Supportive Progress Message Banner
          MiniAppInsetBox(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  appState.translate('Therapy Journey Status', 'የቴራፒ ጉዞ ሁኔታ'),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: textSec,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    child.progressMessage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: isDark ? AppColors.brandYellow : AppColors.lightAccentInk,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Therapy Focus Pills
          Divider(
            height: 1,
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : AppColors.lightBorder,
          ),
          const SizedBox(height: 12),
          Text(
            appState.translate(
              '${child.firstName} is currently working on:',
              '${child.firstName} በአሁኑ ጊዜ እየሰራበት ያለው:',
            ),
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textSec,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: child.therapyFocus.map((focus) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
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
                child: Text(
                  focus,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: textPrim,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _ClinicNoticesCard extends StatelessWidget {
  final List<CenterAnnouncement> announcements;
  final bool isAmharic;

  const _ClinicNoticesCard({
    required this.announcements,
    required this.isAmharic,
  });

  Color _priorityColor(String tag, bool isDark) {
    switch (tag.toLowerCase()) {
      case 'urgent':
        return AppColors.error;
      case 'high':
        return AppColors.warning;
      case 'medium':
        return AppColors.info;
      default:
        return isDark ? AppColors.brandYellow : AppColors.lightAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final accentCol = isDark ? AppColors.brandYellow : AppColors.lightAccent;
    final latest = announcements.take(3).toList();

    return MiniAppGlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accentCol.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.campaign_rounded, size: 18, color: accentCol),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isAmharic
                      ? 'የክሊኒክ ማስታወቂያዎች'
                      : 'CLINIC NOTICES & REMINDERS',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: textPrim,
                  ),
                ),
              ),
              if (latest.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: accentCol,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${latest.length}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                    ),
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
          if (latest.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.notifications_paused_outlined,
                      size: 26,
                      color: textSec.withValues(alpha: 0.7),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isAmharic
                          ? 'አዲስ ማስታወቂያ የለም'
                          : 'No active announcements',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: textSec,
                      ),
                    ),
                    Text(
                      isAmharic
                          ? 'ሁሉንም መረጃ አንብበዋል።'
                          : "You're completely up to date.",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        color: textSec.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Column(
              children: latest.map((item) {
                final tagCol = _priorityColor(item.tag, isDark);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: MiniAppInsetBox(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: textPrim,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: tagCol.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: tagCol.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Text(
                                item.tag.toUpperCase(),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: tagCol,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (item.content.isNotEmpty) ...[
                          const SizedBox(height: 5),
                          Text(
                            item.content,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: textSec,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

class _QuickActionsSection extends StatelessWidget {
  final bool isAmharic;
  final VoidCallback onJourneyTap;
  final VoidCallback onReportsTap;
  final VoidCallback onMessageTap;

  const _QuickActionsSection({
    required this.isAmharic,
    required this.onJourneyTap,
    required this.onReportsTap,
    required this.onMessageTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final actions = [
      (
        label: isAmharic ? 'ጉዞ ይመልከቱ' : 'View Journey',
        icon: Icons.timeline_rounded,
        onTap: onJourneyTap,
      ),
      (
        label: isAmharic ? 'ሪፖርቶች' : 'View Reports',
        icon: Icons.description_outlined,
        onTap: onReportsTap,
      ),
      (
        label: isAmharic ? 'ቴራፒስት ያነጋግሩ' : 'Message Therapist',
        icon: Icons.chat_bubble_outline_rounded,
        onTap: onMessageTap,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 10),
          child: Text(
            isAmharic ? 'ፈጣን ተግባራት' : 'COMPANION ACTIONS',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.9,
              color: textSec,
            ),
          ),
        ),
        Row(
          children: List.generate(actions.length, (index) {
            final action = actions[index];
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: index < actions.length - 1 ? 10 : 0,
                ),
                child: MiniAppGlassCard(
                  borderRadius: 18,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
                  onTap: action.onTap,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: AppColors.brandYellow.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.brandYellow.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Icon(
                          action.icon,
                          size: 20,
                          color: isDark
                              ? AppColors.brandYellow
                              : AppColors.lightAccentInk,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        action.label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _UpcomingSessionCard extends StatelessWidget {
  final ParentUpcomingSession? session;
  final bool isAmharic;
  final VoidCallback onViewDetails;

  const _UpcomingSessionCard({
    required this.session,
    required this.isAmharic,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final accentCol = isDark ? AppColors.brandYellow : AppColors.lightAccent;

    if (session == null) {
      return MiniAppGlassCard(
        padding: const EdgeInsets.all(20),
        onTap: onViewDetails,
        child: Column(
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 26,
              color: accentCol.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 8),
            Text(
              isAmharic
                  ? 'ገና የታቀደ ክፍለ ጊዜ የለም'
                  : 'No upcoming sessions scheduled yet',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: textPrim,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              isAmharic
                  ? 'አዲስ የቴራፒ ቀጠሮዎች እዚህ ይታያሉ።'
                  : 'New scheduled therapy sessions will appear here.',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                color: textSec,
              ),
            ),
          ],
        ),
      );
    }

    return MiniAppGlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: accentCol.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: accentCol.withValues(alpha: 0.3)),
                ),
                child: Icon(Icons.calendar_month_rounded, size: 20, color: accentCol),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAmharic ? 'ቀጣይ ክፍለ ጊዜ' : 'NEXT SESSION',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: isDark ? AppColors.brandYellow : AppColors.lightAccentInk,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      session!.serviceName,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: textPrim,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.brandYellow,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.brandYellow.withValues(alpha: 0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Text(
                  session!.formattedTime,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          MiniAppInsetBox(
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.how_to_reg_outlined, size: 16, color: accentCol),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isAmharic
                            ? 'ከ ${session!.therapistName} ጋር'
                            : 'with ${session!.therapistName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: textPrim,
                        ),
                      ),
                    ),
                  ],
                ),
                if (session!.location != null && session!.location!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 16, color: accentCol),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          session!.location!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            color: textSec,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: onViewDetails,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                side: BorderSide(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.12)
                      : AppColors.lightBorder,
                ),
                backgroundColor: isDark
                    ? Colors.white.withValues(alpha: 0.04)
                    : AppColors.lightSurface2,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    isAmharic ? 'ዝርዝሮችን ይመልከቱ' : 'View Details',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: textPrim,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(Icons.chevron_right_rounded, size: 18, color: accentCol),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LatestReportCard extends StatelessWidget {
  final ParentReportPreview? report;
  final bool isAmharic;
  final VoidCallback onViewReport;

  const _LatestReportCard({
    required this.report,
    required this.isAmharic,
    required this.onViewReport,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final accentCol = isDark ? AppColors.brandYellow : AppColors.lightAccent;

    if (report == null) {
      return MiniAppGlassCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              Icons.description_outlined,
              size: 26,
              color: accentCol.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 8),
            Text(
              isAmharic ? 'ገና ሪፖርት የለም' : 'No reports available yet',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: textPrim,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              isAmharic
                  ? 'የታተሙ የእድገት ሪፖርቶች እዚህ ይታያሉ።'
                  : 'Published progress reports will appear here.',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                color: textSec,
              ),
            ),
          ],
        ),
      );
    }

    return MiniAppGlassCard(
      variant: GlassCardVariant.hero,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.description_outlined, size: 17, color: accentCol),
                  const SizedBox(width: 7),
                  Text(
                    isAmharic
                        ? 'የቴራፒስት የቅርብ ጊዜ መረጃ'
                        : 'Latest Update from Therapist',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: isDark ? AppColors.brandYellow : AppColors.lightAccentInk,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Icon(Icons.calendar_today_outlined, size: 12, color: textSec),
                  const SizedBox(width: 4),
                  Text(
                    report!.generatedDate,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      color: textSec,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            report!.title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: textPrim,
            ),
          ),
          const SizedBox(height: 10),
          MiniAppInsetBox(
            child: Text(
              '"${report!.summary}"',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontStyle: FontStyle.italic,
                color: textPrim.withValues(alpha: 0.9),
                height: 1.45,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  isAmharic
                      ? 'ያዘጋጀው: ${report!.authorName}'
                      : 'Prepared by: ${report!.authorName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: textSec,
                  ),
                ),
              ),
              InkWell(
                onTap: onViewReport,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Row(
                    children: [
                      Text(
                        isAmharic ? 'ሪፖርቱን ይመልከቱ' : 'View Report',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? AppColors.brandYellow
                              : AppColors.lightAccentInk,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 16,
                        color: isDark
                            ? AppColors.brandYellow
                            : AppColors.lightAccentInk,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecentProgressCard extends StatelessWidget {
  final List<ParentProgressHighlight> progressList;
  final bool isAmharic;

  const _RecentProgressCard({
    required this.progressList,
    required this.isAmharic,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final accentCol = isDark ? AppColors.brandYellow : AppColors.lightAccent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_awesome_rounded, size: 15, color: accentCol),
                  const SizedBox(width: 6),
                  Text(
                    isAmharic ? 'የቅርብ ጊዜ እድገት 🌱' : 'RECENT PROGRESS 🌱',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.9,
                      color: textSec,
                    ),
                  ),
                ],
              ),
              Text(
                isAmharic ? 'በዚህ ሳምንት' : 'This Week',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.brandYellow : AppColors.lightAccentInk,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (progressList.isEmpty)
          MiniAppGlassCard(
            borderRadius: 18,
            padding: const EdgeInsets.all(16),
            child: Center(
              child: Text(
                isAmharic
                    ? 'ገና የተመዘገበ የእድገት ማስታወሻ የለም።'
                    : 'No recent progress notes recorded yet.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  color: textSec,
                ),
              ),
            ),
          )
        else
          Column(
            children: progressList.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: MiniAppGlassCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Icon(Icons.favorite_rounded, size: 16, color: accentCol),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    item.domainTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: textPrim,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            item.dateStr,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              color: textSec,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.only(left: 12),
                        decoration: BoxDecoration(
                          border: Border(
                            left: BorderSide(color: accentCol, width: 2.5),
                          ),
                        ),
                        child: Text(
                          '"${item.achievementText}"',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: textPrim.withValues(alpha: 0.92),
                            height: 1.45,
                          ),
                        ),
                      ),
                      if (item.therapistName != null &&
                          item.therapistName!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.only(left: 14),
                          child: Text(
                            isAmharic
                                ? 'የቴራፒስት ማስታወሻ • ${item.therapistName}'
                                : 'Therapist note • ${item.therapistName}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              color: textSec,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }
}

class _OfflineRetryBanner extends StatelessWidget {
  final AppState appState;
  final VoidCallback onRetry;

  const _OfflineRetryBanner({
    required this.appState,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D1619) : const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF5B2228) : const Color(0xFFFECACA),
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
          TextButton(
            onPressed: onRetry,
            child: Text(
              'Retry',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: isDark ? AppColors.brandYellow : AppColors.lightAccentInk,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final boxCol = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);

    Widget block(double height, {double radius = 24}) => Container(
          height: height,
          decoration: BoxDecoration(
            color: boxCol,
            borderRadius: BorderRadius.circular(radius),
          ),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(color: boxCol, shape: BoxShape.circle),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  block(18, radius: 8),
                  const SizedBox(height: 8),
                  block(12, radius: 6),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        block(190),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(child: block(88, radius: 18)),
            const SizedBox(width: 10),
            Expanded(child: block(88, radius: 18)),
            const SizedBox(width: 10),
            Expanded(child: block(88, radius: 18)),
          ],
        ),
        const SizedBox(height: 20),
        block(140),
        const SizedBox(height: 20),
        block(160),
      ],
    );
  }
}

class _DashboardErrorState extends StatelessWidget {
  final String? message;
  final VoidCallback onRetry;

  const _DashboardErrorState({
    this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.brandYellow.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.brandYellow.withValues(alpha: 0.25),
                ),
              ),
              child: Icon(
                Icons.error_outline_rounded,
                size: 28,
                color: isDark ? AppColors.brandYellow : AppColors.lightAccent,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Parent Portal Unavailable',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message ?? "We couldn't connect to your child's therapy workspace right now.",
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                color: textSec,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandYellow,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
