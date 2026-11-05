import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import 'parent_notifications_modal.dart';
import 'session_note_detail_view.dart';

class StudentProfileView extends StatefulWidget {
  const StudentProfileView({super.key});

  @override
  State<StudentProfileView> createState() => _StudentProfileViewState();
}

class _StudentProfileViewState extends State<StudentProfileView> {
  int _selectedTabIndex = 0; // 0: Sessions, 1: Progress, 2: Overview, 3: Docs

  final List<String> _tabs = const ['Sessions', 'Progress', 'Overview', 'Docs'];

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

    // Compute initials for avatar
    final nameParts = child.name.trim().split(RegExp(r'\s+'));
    final initials = nameParts.length >= 2
        ? '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase()
        : (nameParts.isNotEmpty && nameParts[0].isNotEmpty ? nameParts[0].substring(0, nameParts[0].length >= 2 ? 2 : 1).toUpperCase() : 'HD');

    return Scaffold(
      backgroundColor: bgCol,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Static Top Header: [Back Arrow] My child ... [Bell]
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
                    'My child',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: textPrim,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(
                      Icons.notifications_none_rounded,
                      size: 24,
                    ),
                    color: textMuted,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => ParentNotificationsModal.show(context),
                  ),
                ],
              ),
            ),

            // Scrollable Content
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  // 2. Child Selector Chips Row (habtemariam / Simeon)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: students.map((s) {
                  final isSelected = s.id == child.id;
                  final sParts = s.name.trim().split(RegExp(r'\s+'));
                  final firstName = sParts.isNotEmpty ? sParts[0] : s.name;
                  final sInitials = sParts.length >= 2
                      ? '${sParts[0][0]}${sParts[1][0]}'.toUpperCase()
                      : (sParts.isNotEmpty && sParts[0].isNotEmpty ? sParts[0].substring(0, sParts[0].length >= 2 ? 2 : 1).toUpperCase() : 'C');

                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: InkWell(
                      onTap: () {
                        appState.selectStudent(s);
                      },
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.accent : const Color(0xFF1E243A),
                          borderRadius: BorderRadius.circular(24),
                          border: isSelected ? null : Border.all(color: const Color(0xFF28304D), width: 1),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isSelected ? const Color(0xFF382E1E) : const Color(0xFF252C48),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                sInitials,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: isSelected ? const Color(0xFFE5A93C) : const Color(0xFF8F9BB3),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              firstName,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                color: isSelected ? const Color(0xFF101422) : textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 18),

            // 3. Child Overview Hero Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: surfaceCol,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderCol, width: 1.2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top row: Avatar + Name / Code / Tags
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.accent,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          initials,
                          style: GoogleFonts.plusJakartaSans(
                            color: const Color(0xFF101422),
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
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
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 17.5,
                                fontWeight: FontWeight.w800,
                                color: textPrim,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${child.code.isNotEmpty ? child.code : "ST_0001"} · ${child.gender.isNotEmpty ? child.gender : "Male"}',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: textMuted,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF262042),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    child.primaryDiagnosis.isNotEmpty ? child.primaryDiagnosis : 'Autism spectrum disorder',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF9E8CDE),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF23283E),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    'Center',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: textMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Info Boxes Row: Therapist | Next session
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: surfaceSubtle,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFF1E243A)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Therapist',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                  color: textMuted,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Container(
                                    width: 22,
                                    height: 22,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0xFF382E1E),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      child.therapistName.isNotEmpty ? child.therapistName[0].toUpperCase() : 'S',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: const Color(0xFFE5A93C),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    child.therapistName.isNotEmpty ? child.therapistName : 'Sara',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: textPrim,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: surfaceSubtle,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFF1E243A)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Next session',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                  color: textMuted,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                child.nextSession.isNotEmpty ? child.nextSession : 'Not scheduled',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                  color: textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Action Buttons Row: Full profile | Summary
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => _showFullProfileModal(context, child),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E243A),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: const Color(0xFF2E3756), width: 1.2),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.assignment_ind_outlined,
                                  size: 16,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Full profile',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InkWell(
                          onTap: () => _showSummaryModal(context, child),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF23222B),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: const Color(0xFF7A6428), width: 1.2),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.description_outlined,
                                  size: 16,
                                  color: AppColors.accent,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Summary',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.accent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 4. Sub-Tab Navigation Pills: Sessions / Progress / Overview / Docs
            Row(
              children: List.generate(_tabs.length, (index) {
                final isTabActive = _selectedTabIndex == index;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    onTap: () => setState(() => _selectedTabIndex = index),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isTabActive ? 18 : 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isTabActive ? AppColors.accent : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _tabs[index],
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: isTabActive ? FontWeight.w700 : FontWeight.w500,
                          color: isTabActive ? const Color(0xFF101422) : textMuted,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 18),

            // 5. Active Tab Content
            if (_selectedTabIndex == 0) ...[
              // SESSIONS TAB (Exact match to screenshot)

              // 5a. Session Note Card
              _buildSessionNoteCard(context, appState, child, surfaceCol, borderCol, textPrim, textMuted),
              const SizedBox(height: 14),

              // 5b. Primary Goal Card
              _buildPrimaryGoalCard(surfaceCol, borderCol, textPrim, textMuted),
              const SizedBox(height: 14),

              // 5c. Attendance Card
              _buildAttendanceCard(surfaceCol, surfaceSubtle, borderCol, textPrim, textMuted),
            ] else if (_selectedTabIndex == 1) ...[
              // PROGRESS TAB
              _buildProgressTabContent(child, surfaceCol, surfaceSubtle, borderCol, textPrim, textMuted),
            ] else if (_selectedTabIndex == 2) ...[
              // OVERVIEW TAB
              _buildOverviewTabContent(child, surfaceCol, surfaceSubtle, borderCol, textPrim, textMuted),
            ] else ...[
              // DOCS TAB
              _buildDocsTabContent(child, surfaceCol, surfaceSubtle, borderCol, textPrim, textMuted),
            ],
          ],
        ),
      ),
    ],
  ),
),
);
  }

  // ── Session Note Card (Matches screenshot exactly) ──────────────────────────
  Widget _buildSessionNoteCard(
    BuildContext context,
    AppState appState,
    Student child,
    Color surfaceCol,
    Color borderCol,
    Color textPrim,
    Color textMuted,
  ) {
    // Lookup latest note or use exact demonstration text from screenshot
    final note = appState.sessionNotes.isNotEmpty ? appState.sessionNotes.first : null;
    final noteSummary = note?.summary ??
        'Had a great session today! We focused on requesting preferred items and taking turns during play.';
    final therapistName = note?.therapistName.split(',').first.replaceAll('Dr.', '').trim() ?? 'Sara';
    final noteDate = note?.date ?? 'Aug 11, 2026';

    return InkWell(
      onTap: () {
        if (note != null) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => SessionNoteDetailView(noteId: note.id)),
          );
        }
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: surfaceCol,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderCol, width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF282E4E),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    therapistName.isNotEmpty ? therapistName[0].toUpperCase() : 'S',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFA594E6),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      therapistName,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: textPrim,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      noteDate,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: textMuted,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF23283E),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Session note',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: textMuted,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              noteSummary,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13.5,
                height: 1.45,
                color: const Color(0xFFD2D7E5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Primary Goal Card (Matches screenshot exactly) ──────────────────────────
  Widget _buildPrimaryGoalCard(
    Color surfaceCol,
    Color borderCol,
    Color textPrim,
    Color textMuted,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surfaceCol,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderCol, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.bookmark_outline_rounded,
                size: 16,
                color: AppColors.accent,
              ),
              const SizedBox(width: 8),
              Text(
                'Primary goal',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 3.5,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Develop communication skills, task endurance, and social interaction.',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: textPrim,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Core objectives',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textMuted,
            ),
          ),
          const SizedBox(height: 10),
          _buildObjectiveBullet('Expressive language & requesting items'),
          const SizedBox(height: 8),
          _buildObjectiveBullet('Following multi-step verbal prompts'),
          const SizedBox(height: 8),
          _buildObjectiveBullet('Emotion regulation and smooth transitions'),
        ],
      ),
    );
  }

  Widget _buildObjectiveBullet(String title) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text(
          '• ',
          style: TextStyle(
            color: AppColors.accent,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              fontWeight: FontWeight.w400,
              color: const Color(0xFFD2D7E5),
            ),
          ),
        ),
      ],
    );
  }

  // ── Attendance Card (Matches screenshot exactly) ────────────────────────────
  Widget _buildAttendanceCard(
    Color surfaceCol,
    Color surfaceSubtle,
    Color borderCol,
    Color textPrim,
    Color textMuted,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surfaceCol,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderCol, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                'Attendance',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textPrim,
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '20%',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'consistency',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _buildAttendanceMetricBox('Total', '5', textPrim, surfaceSubtle),
              const SizedBox(width: 8),
              _buildAttendanceMetricBox('Attended', '1', const Color(0xFF10B981), surfaceSubtle),
              const SizedBox(width: 8),
              _buildAttendanceMetricBox('Missed', '0', textPrim, surfaceSubtle),
              const SizedBox(width: 8),
              _buildAttendanceMetricBox('Cancelled', '0', textPrim, surfaceSubtle),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Last attended: Aug 14, 2026',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceMetricBox(String label, String value, Color valueColor, Color bg) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF1E243A)),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF8F9BB3),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: valueColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── PROGRESS TAB ────────────────────────────────────────────────────────────
  Widget _buildProgressTabContent(
    Student child,
    Color surfaceCol,
    Color surfaceSubtle,
    Color borderCol,
    Color textPrim,
    Color textMuted,
  ) {
    final breakdown = child.therapyBreakdown;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surfaceCol,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderCol, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Therapy Domain Progress',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: textPrim,
            ),
          ),
          const SizedBox(height: 16),
          _buildDomainProgressRow('Speech & Communication', breakdown.speech, AppColors.accent),
          const SizedBox(height: 12),
          _buildDomainProgressRow('Behavioral (ABA)', breakdown.behavioral, const Color(0xFF38BDF8)),
          const SizedBox(height: 12),
          _buildDomainProgressRow('Academic & Cognition', breakdown.academic, const Color(0xFF818CF8)),
          const SizedBox(height: 12),
          _buildDomainProgressRow('Sensory & Maintenance', breakdown.maintenance, const Color(0xFF10B981)),
        ],
      ),
    );
  }

  Widget _buildDomainProgressRow(String title, double score, Color barColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
            Text(
              '${score.toInt()}%',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: barColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: (score / 100.0).clamp(0.0, 1.0),
            backgroundColor: const Color(0xFF131728),
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
            minHeight: 6,
          ),
        ),
      ],
    );
  }

  // ── OVERVIEW TAB ────────────────────────────────────────────────────────────
  Widget _buildOverviewTabContent(
    Student child,
    Color surfaceCol,
    Color surfaceSubtle,
    Color borderCol,
    Color textPrim,
    Color textMuted,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surfaceCol,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderCol, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Clinical Information',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: textPrim,
            ),
          ),
          const SizedBox(height: 14),
          _buildDetailRow('Age', '${child.age} years old', textMuted),
          _buildDetailRow('Date of Birth', child.dob, textMuted),
          _buildDetailRow('Primary Diagnosis', child.primaryDiagnosis, textMuted),
          _buildDetailRow('Support Level', child.supportLevel, textMuted),
          _buildDetailRow('Program', child.programName, textMuted),
          _buildDetailRow('Lead Therapist', child.therapistName, textMuted),
        ],
      ),
    );
  }

  // ── DOCS TAB ────────────────────────────────────────────────────────────────
  Widget _buildDocsTabContent(
    Student child,
    Color surfaceCol,
    Color surfaceSubtle,
    Color borderCol,
    Color textPrim,
    Color textMuted,
  ) {
    final reg = child.registrationInfo;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surfaceCol,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderCol, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Registration & Institutional Docs',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: textPrim,
            ),
          ),
          const SizedBox(height: 14),
          _buildDetailRow('Enrollment Date', reg.enrollmentDate, textMuted),
          _buildDetailRow('Care Plan Cycle', reg.carePlanCycle, textMuted),
          _buildDetailRow('Lead Clinical Director', reg.supervisingDirector, textMuted),
          _buildDetailRow('Room Assignment', reg.room, textMuted),
          _buildDetailRow('Schedule Cadence', reg.weeklyFrequency, textMuted),
          _buildDetailRow('Consent Form', reg.consentFormSigned ? 'Signed & Verified' : 'Pending', textMuted),
          _buildDetailRow('Medical Release', reg.medicalReleaseSigned ? 'Active' : 'Pending', textMuted),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, Color textMuted) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: textMuted,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // ── Modals ──────────────────────────────────────────────────────────────────
  void _showFullProfileModal(BuildContext context, Student child) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFF28304D),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Student Clinical Dossier',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 14),
              _buildDetailRow('Student ID', child.code, AppColors.darkTextMuted),
              _buildDetailRow('Full Legal Name', child.name, AppColors.darkTextMuted),
              _buildDetailRow('Program', child.programName, AppColors.darkTextMuted),
              _buildDetailRow('Lead Therapist', child.therapistName, AppColors.darkTextMuted),
              _buildDetailRow('Enrolled Since', child.registrationInfo.enrollmentDate, AppColors.darkTextMuted),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: const Color(0xFF101422),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  child: Text(
                    'Close',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSummaryModal(BuildContext context, Student child) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFF28304D),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Care Summary & Milestones',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${child.name} has maintained a consistent 20% attendance cycle with positive communicative momentum observed during structured tabletop activities.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  height: 1.45,
                  color: const Color(0xFFD2D7E5),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: const Color(0xFF101422),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  child: Text(
                    'Done',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
