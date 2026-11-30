import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../../widgets/mini_app_glass_card.dart';
import 'session_note_detail_view.dart';
import 'student_profile_view.dart';

class ChildJourneyView extends StatelessWidget {
  const ChildJourneyView({super.key});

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
                  colors: [AppColors.darkBg2, AppColors.darkBg],
                ),
              )
            : null,
        child: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            onRefresh: () => appState.loadParentData(),
            color: accentCol,
            backgroundColor:
                isDark ? AppColors.darkSurface : AppColors.lightSurface,
            child: _buildContent(context, appState),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, AppState appState) {
    final isAmharic = appState.language == AppLanguage.amharic;

    if (appState.isLoading && !appState.hasChild) {
      return const _JourneySkeleton();
    }

    if (!appState.hasChild) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          _PageHeader(isAmharic: isAmharic, showDossierButton: false),
          const SizedBox(height: 24),
          _EmptyJourneyCard(
            isAmharic: isAmharic,
            onRetry: () => appState.loadParentData(),
          ),
        ],
      );
    }

    final child = appState.selectedStudent;
    final childSessions = appState.sessions
        .where((s) => s.studentId.isEmpty || s.studentId == child.id)
        .toList();
    final childGoals = appState.carePlanGoals
        .where((g) => g.studentId.isEmpty || g.studentId == child.id)
        .toList();
    final childNotes = appState.sessionNotes
        .where((n) => n.studentId.isEmpty || n.studentId == child.id)
        .toList();
    final childDocs = appState.documentsForSelectedChild;
    final timeline = _buildTimeline(appState, child, childSessions, childNotes);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        _PageHeader(
          isAmharic: isAmharic,
          showDossierButton: true,
          onOpenDossier: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StudentProfileView()),
            );
          },
        ),
        const SizedBox(height: 18),

        // 1. Child Hero Card (with Multi-Child Selector)
        _ChildHeroCard(
          child: child,
          students: appState.students,
          isAmharic: isAmharic,
          onSelectChild: (s) => appState.selectStudent(s),
        ),
        const SizedBox(height: 20),

        // 2. Current Therapy Programs
        _TherapyProgramsCard(
          child: child,
          sessions: childSessions,
          isAmharic: isAmharic,
        ),
        const SizedBox(height: 20),

        // 3. Current Goals
        _GoalsSection(
          goals: childGoals,
          therapistName: child.therapistName,
          isAmharic: isAmharic,
        ),
        const SizedBox(height: 20),

        // 4. Recent Progress (from Session Reports)
        _RecentProgressSection(
          notes: childNotes,
          isAmharic: isAmharic,
          onOpenNote: (note) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SessionNoteDetailView(noteId: note.id),
              ),
            );
          },
        ),
        const SizedBox(height: 20),

        // 5. Clinical Documents & Records
        _ParentDocumentsSection(
          documents: childDocs,
          childFirstName: child.name.trim().split(RegExp(r'\s+')).first,
          isAmharic: isAmharic,
        ),
        const SizedBox(height: 20),

        // 6. Journey Timeline
        _JourneyTimelineSection(
          timeline: timeline,
          isAmharic: isAmharic,
        ),
        const SizedBox(height: 20),

        // 7. Achievements & Celebrations
        _AchievementsSection(
          milestones: child.milestones,
          badges: appState.badgeAwards
              .where((b) => b.studentId.isEmpty || b.studentId == child.id)
              .toList(),
          isAmharic: isAmharic,
        ),
      ],
    );
  }

  List<ParentTimelineEvent> _buildTimeline(
    AppState appState,
    Student child,
    List<TherapySession> sessions,
    List<SessionNote> notes,
  ) {
    final explicit = appState.timelineEventsForSelectedChild;
    if (explicit.isNotEmpty) return explicit;

    final derived = <ParentTimelineEvent>[];
    for (final note in notes.take(4)) {
      derived.add(
        ParentTimelineEvent(
          id: 'note_${note.id}',
          studentId: child.id,
          dateFormatted: note.date.isNotEmpty ? note.date : 'Recent',
          eventType: 'REPORT_PUBLISHED',
          title: '${note.discipline} Update',
          description: note.summary,
          therapistName: note.therapistName,
        ),
      );
    }
    for (final m in child.milestones.where((m) => m.isCompleted).take(3)) {
      derived.add(
        ParentTimelineEvent(
          id: 'ms_${m.id}',
          studentId: child.id,
          dateFormatted: m.date.isNotEmpty ? m.date : 'Achieved',
          eventType: 'MILESTONE',
          title: m.title,
          description: m.description,
        ),
      );
    }
    for (final s in sessions.take(2)) {
      derived.add(
        ParentTimelineEvent(
          id: 'sess_${s.id}',
          studentId: child.id,
          dateFormatted: '${s.dayOfWeek} · ${s.time}',
          eventType: 'SESSION_COMPLETED',
          title: s.therapyType,
          description: '${s.room} • Status: ${s.status}',
          therapistName: s.therapistName,
        ),
      );
    }
    if (child.registrationInfo.enrollmentDate.isNotEmpty) {
      derived.add(
        ParentTimelineEvent(
          id: 'enroll_${child.id}',
          studentId: child.id,
          dateFormatted: child.registrationInfo.enrollmentDate,
          eventType: 'ENROLLMENT',
          title: 'Joined BrightSide',
          description:
              'Enrolled in ${child.programName} (${child.registrationInfo.enrollmentStatus}).',
          therapistName: child.therapistName,
        ),
      );
    }
    return derived;
  }
}

class _PageHeader extends StatelessWidget {
  final bool isAmharic;
  final bool showDossierButton;
  final VoidCallback? onOpenDossier;

  const _PageHeader({
    required this.isAmharic,
    required this.showDossierButton,
    this.onOpenDossier,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final accentCol = isDark ? AppColors.brandYellow : AppColors.lightAccentInk;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isAmharic ? 'ብራይትሳይድ አጃቢ' : 'BRIGHTSIDE COMPANION',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: accentCol,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                isAmharic ? 'የልጁ ጉዞ እና እድገት' : 'Child Journey & Progress',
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
        if (showDossierButton && onOpenDossier != null)
          OutlinedButton.icon(
            onPressed: onOpenDossier,
            icon: Icon(Icons.badge_outlined, size: 15, color: accentCol),
            label: Text(
              isAmharic ? 'ሙሉ መረጃ' : 'Clinical Dossier',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: textPrim,
              ),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              side: BorderSide(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.14)
                    : AppColors.lightBorder,
              ),
              backgroundColor: isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : AppColors.lightSurface,
            ),
          ),
      ],
    );
  }
}

class _ChildHeroCard extends StatelessWidget {
  final Student child;
  final List<Student> students;
  final bool isAmharic;
  final ValueChanged<Student> onSelectChild;

  const _ChildHeroCard({
    required this.child,
    required this.students,
    required this.isAmharic,
    required this.onSelectChild,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final accentCol = isDark ? AppColors.brandYellow : AppColors.lightAccent;
    final statusCol = child.supportLevel.toLowerCase().contains('inactive') ||
            child.supportLevel.toLowerCase().contains('pending')
        ? AppColors.warning
        : (isDark ? AppColors.success : AppColors.lightSuccess);

    final parts = child.name.trim().split(RegExp(r'\s+'));
    final initials = parts.length >= 2
        ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
        : (child.name.isNotEmpty ? child.name[0].toUpperCase() : 'C');

    final programs = child.programName
        .split(RegExp(r'[&,]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    return MiniAppGlassCard(
      variant: GlassCardVariant.hero,
      showCornerGlow: true,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (students.length > 1) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isAmharic ? 'የተመረጠ ልጅ' : 'SELECTED CHILD',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.9,
                    color: textSec,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : AppColors.lightSurface2,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.12)
                          : AppColors.lightBorder,
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: child.id,
                      isDense: true,
                      dropdownColor: isDark
                          ? AppColors.darkSurface2
                          : AppColors.lightSurface,
                      icon: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: textPrim,
                      ),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: textPrim,
                      ),
                      items: students
                          .map(
                            (s) => DropdownMenuItem<String>(
                              value: s.id,
                              child: Text(s.name),
                            ),
                          )
                          .toList(),
                      onChanged: (selectedId) {
                        if (selectedId == null) return;
                        final match = students.firstWhere(
                          (s) => s.id == selectedId,
                          orElse: () => child,
                        );
                        onSelectChild(match);
                      },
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
            const SizedBox(height: 14),
          ],

          // Child Avatar & Identity
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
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
                    fontSize: 18,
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
                      child.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: textPrim,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          child.age,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: textSec,
                          ),
                        ),
                        Text('•', style: TextStyle(color: textSec)),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.verified_user_rounded,
                                size: 13, color: statusCol),
                            const SizedBox(width: 4),
                            Text(
                              child.supportLevel,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: statusCol,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Enrollment Date & Primary Therapists Grid
          Row(
            children: [
              Expanded(
                child: MiniAppInsetBox(
                  padding: const EdgeInsets.all(11),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today_outlined,
                          size: 16, color: accentCol),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isAmharic ? 'የተመዘገበበት' : 'JOINED BRIGHTSIDE',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                color: textSec,
                              ),
                            ),
                            Text(
                              child.registrationInfo.enrollmentDate.isNotEmpty
                                  ? child.registrationInfo.enrollmentDate
                                  : 'Active Cycle',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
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
                      Icon(Icons.groups_outlined, size: 17, color: accentCol),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isAmharic ? 'ዋና ቴራፒስት' : 'PRIMARY THERAPIST',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                color: textSec,
                              ),
                            ),
                            Text(
                              child.therapistName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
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

          if (programs.isNotEmpty) ...[
            const SizedBox(height: 14),
            Divider(
              height: 1,
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : AppColors.lightBorder,
            ),
            const SizedBox(height: 10),
            Text(
              isAmharic ? 'ንቁ የቴራፒ ፕሮግራሞች' : 'Active Therapy Programs',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: textSec,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: programs.map((prog) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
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
                        prog,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: textPrim,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String badgeText;

  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.badgeText,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final accentCol = isDark ? AppColors.brandYellow : AppColors.lightAccentInk;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: accentCol),
              const SizedBox(width: 6),
              Text(
                title.toUpperCase(),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: textSec,
                ),
              ),
            ],
          ),
          Text(
            badgeText,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: accentCol,
            ),
          ),
        ],
      ),
    );
  }
}

class _TherapyProgramsCard extends StatelessWidget {
  final Student child;
  final List<TherapySession> sessions;
  final bool isAmharic;

  const _TherapyProgramsCard({
    required this.child,
    required this.sessions,
    required this.isAmharic,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final accentCol = isDark ? AppColors.brandYellow : AppColors.lightAccent;
    final emerald = isDark ? AppColors.success : AppColors.lightSuccess;

    final programs = _buildProgramItems();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          icon: Icons.monitor_heart_outlined,
          title: isAmharic ? 'ወቅታዊ የቴራፒ ፕሮግራሞች' : 'Current Therapy Programs',
          badgeText: isAmharic ? 'ንቁ አገልግሎቶች' : 'Active Services',
        ),
        const SizedBox(height: 10),
        if (programs.isEmpty)
          MiniAppGlassCard(
            borderRadius: 18,
            padding: const EdgeInsets.all(18),
            child: Center(
              child: Text(
                isAmharic
                    ? 'ገና የተመደበ የቴራፒ ፕሮግራም የለም።'
                    : 'No active therapy programs assigned yet.',
                style: GoogleFonts.plusJakartaSans(fontSize: 12.5, color: textSec),
              ),
            ),
          )
        else
          Column(
            children: programs.map((prog) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: MiniAppGlassCard(
                  borderRadius: 18,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              prog.name,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: textPrim,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: emerald.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: emerald.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Text(
                              prog.status,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: emerald,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Divider(
                        height: 1,
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : AppColors.lightBorder,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Icon(Icons.person_outline_rounded,
                                    size: 14, color: accentCol),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Therapist: ${prog.therapist}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: textSec,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Row(
                              children: [
                                Icon(Icons.calendar_today_outlined,
                                    size: 14, color: accentCol),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    prog.schedule,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: textSec,
                                    ),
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
              );
            }).toList(),
          ),
      ],
    );
  }

  List<({String name, String therapist, String schedule, String status})>
      _buildProgramItems() {
    if (sessions.isNotEmpty) {
      final seen = <String>{};
      final items =
          <({String name, String therapist, String schedule, String status})>[];
      for (final s in sessions) {
        if (seen.add(s.therapyType)) {
          items.add((
            name: s.therapyType,
            therapist: s.therapistName,
            schedule: '${s.dayOfWeek} · ${s.time}',
            status: s.status.toLowerCase() == 'completed' ? 'Completed' : 'Active',
          ));
        }
      }
      return items;
    }

    return child.programName
        .split(RegExp(r'[&,]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .map(
          (name) => (
            name: name,
            therapist: child.therapistName,
            schedule: child.registrationInfo.weeklyFrequency.isNotEmpty
                ? child.registrationInfo.weeklyFrequency
                : 'Regular Sessions',
            status: 'Active',
          ),
        )
        .toList();
  }
}

class _GoalsSection extends StatelessWidget {
  final List<CarePlanGoal> goals;
  final String therapistName;
  final bool isAmharic;

  const _GoalsSection({
    required this.goals,
    required this.therapistName,
    required this.isAmharic,
  });

  ({String label, Color color}) _badgeFor(GoalProgressState state, bool isDark) {
    switch (state) {
      case GoalProgressState.achieved:
        return (label: '⭐ Goal Achieved', color: AppColors.info);
      case GoalProgressState.consistent:
        return (
          label: '🌳 Consistent',
          color: isDark ? AppColors.success : AppColors.lightSuccess
        );
      case GoalProgressState.inProgress:
        return (
          label: '🌿 Improving',
          color: isDark ? AppColors.success : AppColors.lightSuccess
        );
      case GoalProgressState.notStarted:
        return (
          label: '🌱 Just Started',
          color: isDark ? AppColors.brandYellow : AppColors.lightAccentInk
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final accentCol = isDark ? AppColors.brandYellow : AppColors.lightAccent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          icon: Icons.track_changes_rounded,
          title: isAmharic ? 'ወቅታዊ ግቦች' : 'Current Goals',
          badgeText: isAmharic ? 'የእንክብካቤ እቅድ' : 'Care Plan Focus',
        ),
        const SizedBox(height: 10),
        if (goals.isEmpty)
          MiniAppGlassCard(
            borderRadius: 18,
            padding: const EdgeInsets.all(18),
            child: Center(
              child: Text(
                isAmharic
                    ? 'በአሁኑ የእንክብካቤ እቅድ ውስጥ ንቁ ግቦች የሉም።'
                    : 'No active therapy goals assigned in current care plan.',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(fontSize: 12.5, color: textSec),
              ),
            ),
          )
        else
          Column(
            children: goals.map((g) {
              final badge = _badgeFor(g.state, isDark);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: MiniAppGlassCard(
                  borderRadius: 18,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              g.title,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: textPrim,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: badge.color.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: badge.color.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Text(
                              badge.label,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: badge.color,
                              ),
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isAmharic ? 'ወቅታዊ ትኩረት' : 'CURRENT FOCUS',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                                color: textSec,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '"${g.description.isNotEmpty ? g.description : g.targetCriteria}"',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: textPrim.withValues(alpha: 0.92),
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Divider(
                        height: 1,
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : AppColors.lightBorder,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.how_to_reg_outlined,
                              size: 13, color: accentCol),
                          const SizedBox(width: 6),
                          Text(
                            '${g.domain} • $therapistName',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: textSec,
                            ),
                          ),
                        ],
                      ),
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

class _RecentProgressSection extends StatelessWidget {
  final List<SessionNote> notes;
  final bool isAmharic;
  final ValueChanged<SessionNote> onOpenNote;

  const _RecentProgressSection({
    required this.notes,
    required this.isAmharic,
    required this.onOpenNote,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final accentCol = isDark ? AppColors.brandYellow : AppColors.lightAccent;
    final emerald = isDark ? AppColors.success : AppColors.lightSuccess;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          icon: Icons.auto_awesome_rounded,
          title: isAmharic ? 'የቅርብ ጊዜ እድገት' : 'Recent Progress',
          badgeText: isAmharic ? 'የክፍለ ጊዜ ሪፖርቶች' : 'Session Reports',
        ),
        const SizedBox(height: 10),
        if (notes.isEmpty)
          MiniAppGlassCard(
            borderRadius: 18,
            padding: const EdgeInsets.all(18),
            child: Center(
              child: Text(
                isAmharic
                    ? 'ገና የተመዘገበ የቴራፒስት ምልከታ የለም።'
                    : 'No recent therapist observations recorded yet.',
                style: GoogleFonts.plusJakartaSans(fontSize: 12.5, color: textSec),
              ),
            ),
          )
        else
          Column(
            children: notes.take(3).map((note) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: MiniAppGlassCard(
                  borderRadius: 18,
                  padding: const EdgeInsets.all(16),
                  onTap: () => onOpenNote(note),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.favorite_rounded,
                              size: 14, color: accentCol),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              note.discipline,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: textPrim,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: accentCol.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: accentCol.withValues(alpha: 0.28),
                              ),
                            ),
                            child: Text(
                              note.date,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppColors.brandYellow
                                    : AppColors.lightAccentInk,
                              ),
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
                          '"${note.summary}"',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: textPrim.withValues(alpha: 0.92),
                            height: 1.4,
                          ),
                        ),
                      ),
                      if (note.studentResponse.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        MiniAppInsetBox(
                          borderRadius: 12,
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isAmharic ? 'የልጁ ምላሽ' : "CHILD'S RESPONSE",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: isDark
                                      ? AppColors.brandYellow
                                      : AppColors.lightAccentInk,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                note.studentResponse,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  color: textSec,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (note.parentRecommendations.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: emerald.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: emerald.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.home_outlined,
                                  size: 15, color: emerald),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isAmharic
                                          ? 'የቤት ልምምድ መመሪያ'
                                          : 'RECOMMENDATION FOR HOME',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: emerald,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      note.parentRecommendations.first,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11.5,
                                        color: textPrim.withValues(alpha: 0.85),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Text(
                        'Observed by ${note.therapistName}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10.5,
                          color: textSec,
                        ),
                      ),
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

class _ParentDocumentsSection extends StatelessWidget {
  final List<ParentDocumentViewModel> documents;
  final String childFirstName;
  final bool isAmharic;

  const _ParentDocumentsSection({
    required this.documents,
    required this.childFirstName,
    required this.isAmharic,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final accentCol = isDark ? AppColors.brandYellow : AppColors.lightAccent;
    final emerald = isDark ? AppColors.success : AppColors.lightSuccess;

    return MiniAppGlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.folder_shared_outlined, size: 17, color: accentCol),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isAmharic
                      ? 'ክሊኒካዊ ሰነዶች እና መዝገቦች'
                      : 'CLINICAL DOCUMENTS & RECORDS',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                    color: textPrim,
                  ),
                ),
              ),
              Row(
                children: [
                  Icon(Icons.check_circle_outline_rounded,
                      size: 13, color: emerald),
                  const SizedBox(width: 4),
                  Text(
                    isAmharic ? 'የተረጋገጠ' : 'Verified',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: emerald,
                    ),
                  ),
                ],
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
          if (documents.isEmpty)
            MiniAppInsetBox(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: Text(
                  isAmharic
                      ? 'ለ$childFirstName የተጫነ ሰነድ ገና የለም።'
                      : 'No parent-visible clinical documents uploaded yet for $childFirstName.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(fontSize: 12, color: textSec),
                ),
              ),
            )
          else
            Column(
              children: documents.map((doc) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: MiniAppInsetBox(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: accentCol.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.description_outlined,
                              size: 17, color: accentCol),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                doc.fileName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: textPrim,
                                ),
                              ),
                              Text(
                                '${doc.category} • ${doc.dateFormatted}',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10.5,
                                  color: textSec,
                                ),
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  doc.filePath != null && doc.filePath!.isNotEmpty
                                      ? 'Document ready: ${doc.fileName}'
                                      : 'Contact Brightside reception for a printed copy of ${doc.fileName}.',
                                ),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            minimumSize: Size.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            isAmharic ? 'ይመልከቱ' : 'View',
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
    );
  }
}

class _JourneyTimelineSection extends StatelessWidget {
  final List<ParentTimelineEvent> timeline;
  final bool isAmharic;

  const _JourneyTimelineSection({
    required this.timeline,
    required this.isAmharic,
  });

  ({IconData icon, Color color}) _styleForType(String type, bool isDark) {
    if (type.contains('ENROLL')) {
      return (icon: Icons.favorite_rounded, color: const Color(0xFFFB7185));
    }
    if (type.contains('ASSESS')) {
      return (icon: Icons.assignment_turned_in_outlined, color: const Color(0xFF38BDF8));
    }
    if (type.contains('CARE_PLAN')) {
      return (icon: Icons.playlist_add_check_rounded, color: AppColors.success);
    }
    if (type.contains('SESSION')) {
      return (icon: Icons.check_circle_outline_rounded, color: AppColors.info);
    }
    if (type.contains('GOAL') || type.contains('AWARD')) {
      return (icon: Icons.emoji_events_outlined, color: const Color(0xFFC084FC));
    }
    if (type.contains('MILESTONE')) {
      return (icon: Icons.star_rounded, color: AppColors.warning);
    }
    return (
      icon: Icons.auto_awesome_rounded,
      color: isDark ? AppColors.brandYellow : AppColors.lightAccent
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final accentCol = isDark ? AppColors.brandYellow : AppColors.lightAccent;

    return MiniAppGlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_awesome_rounded, size: 17, color: accentCol),
                  const SizedBox(width: 8),
                  Text(
                    isAmharic ? 'የጉዞ የጊዜ ሰሌዳ' : 'JOURNEY TIMELINE',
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
                isAmharic ? 'ታሪክ እና ምዕራፎች' : 'HISTORY & MILESTONES',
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
          const SizedBox(height: 14),
          if (timeline.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  isAmharic
                      ? 'ገና የተመዘገበ የጉዞ ክስተት የለም።'
                      : 'No journey events recorded yet.',
                  style: GoogleFonts.plusJakartaSans(fontSize: 12, color: textSec),
                ),
              ),
            )
          else
            Column(
              children: List.generate(timeline.length, (idx) {
                final evt = timeline[idx];
                final style = _styleForType(evt.eventType, isDark);
                final isLast = idx == timeline.length - 1;
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isDark
                                  ? AppColors.darkSurface2
                                  : AppColors.lightSurface,
                              border: Border.all(
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.14)
                                    : AppColors.lightBorder,
                              ),
                            ),
                            child: Icon(style.icon, size: 13, color: style.color),
                          ),
                          if (!isLast)
                            Expanded(
                              child: Container(
                                width: 1.2,
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.10)
                                    : AppColors.lightBorder,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      evt.title,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                        color: textPrim,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    evt.dateFormatted,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 10.5,
                                      color: textSec,
                                    ),
                                  ),
                                ],
                              ),
                              if (evt.description.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  evt.description,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    color: textSec,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                              if (evt.therapistName != null &&
                                  evt.therapistName!.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  'Therapist: ${evt.therapistName}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? AppColors.brandYellow.withValues(alpha: 0.85)
                                        : AppColors.lightAccentInk,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }
}

class _AchievementsSection extends StatelessWidget {
  final List<Milestone> milestones;
  final List<StudentBadgeAward> badges;
  final bool isAmharic;

  const _AchievementsSection({
    required this.milestones,
    required this.badges,
    required this.isAmharic,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final accentCol = isDark ? AppColors.brandYellow : AppColors.lightAccent;

    final items = <({String title, String desc, String date, String category})>[
      for (final b in badges)
        (
          title: b.badgeName,
          desc: b.therapistNote.isNotEmpty ? b.therapistNote : b.badgeDescription,
          date: b.awardedDate,
          category: 'Weekly Award',
        ),
      for (final m in milestones)
        (
          title: m.title,
          desc: m.description,
          date: m.date,
          category: m.category,
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          icon: Icons.favorite_rounded,
          title: isAmharic ? 'ስኬቶች እና በዓላት' : 'Achievements & Celebrations',
          badgeText: isAmharic ? 'ምዕራፎች' : 'Milestones',
        ),
        const SizedBox(height: 10),
        if (items.isEmpty)
          MiniAppGlassCard(
            borderRadius: 18,
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accentCol.withValues(alpha: 0.12),
                    border: Border.all(color: accentCol.withValues(alpha: 0.25)),
                  ),
                  child: Icon(Icons.emoji_events_outlined,
                      size: 22, color: accentCol),
                ),
                const SizedBox(height: 10),
                Text(
                  isAmharic ? 'እያንዳንዱ እርምጃ ዋጋ አለው 🌱' : 'Every Step Matters 🌱',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: textPrim,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isAmharic
                      ? 'የቴራፒ ግቦች ሲሳኩ ስኬቶች እዚህ ይከበራሉ።'
                      : 'Milestone achievements will be celebrated here as therapy goals are mastered.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    color: textSec,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          )
        else
          Column(
            children: items.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: MiniAppGlassCard(
                  variant: GlassCardVariant.hero,
                  borderRadius: 18,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.auto_awesome_rounded,
                              size: 15, color: accentCol),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              item.title,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: textPrim,
                              ),
                            ),
                          ),
                          if (item.date.isNotEmpty)
                            Text(
                              item.date,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppColors.brandYellow
                                    : AppColors.lightAccentInk,
                              ),
                            ),
                        ],
                      ),
                      if (item.desc.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          item.desc,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: textSec,
                            height: 1.4,
                          ),
                        ),
                      ],
                      if (item.category.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Category: ${item.category}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10.5,
                            color: textSec.withValues(alpha: 0.8),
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

class _EmptyJourneyCard extends StatelessWidget {
  final bool isAmharic;
  final VoidCallback onRetry;

  const _EmptyJourneyCard({
    required this.isAmharic,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return MiniAppGlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(
            Icons.favorite_border_rounded,
            size: 32,
            color: isDark ? AppColors.brandYellow : AppColors.lightAccent,
          ),
          const SizedBox(height: 12),
          Text(
            isAmharic
                ? 'ለተመረጠው ልጅ የቴራፒ መዝገብ አልተገኘም።'
                : "No active therapy record found for the selected child. Contact BrightSide reception to connect your child's profile.",
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              color: textSec,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 17),
            label: Text(isAmharic ? 'እንደገና ሞክር' : 'Refresh'),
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
    );
  }
}

class _JourneySkeleton extends StatelessWidget {
  const _JourneySkeleton();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final boxCol = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);

    Widget block(double height) => Container(
          height: height,
          decoration: BoxDecoration(
            color: boxCol,
            borderRadius: BorderRadius.circular(22),
          ),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        block(42),
        const SizedBox(height: 16),
        block(180),
        const SizedBox(height: 16),
        block(130),
        const SizedBox(height: 16),
        block(140),
      ],
    );
  }
}
