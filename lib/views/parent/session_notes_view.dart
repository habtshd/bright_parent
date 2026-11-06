import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import 'session_note_detail_view.dart';

class SessionNotesView extends StatefulWidget {
  const SessionNotesView({super.key});

  @override
  State<SessionNotesView> createState() => _SessionNotesViewState();
}

class _SessionNotesViewState extends State<SessionNotesView> {
  int _selectedFilterIndex = 0; // 0: All, 1: Monthly, 2: Sessions, 3: Assess
  final List<String> _filters = const ['All', 'Monthly', 'Sessions', 'Assess'];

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

    if (!appState.hasChild) {
      return Scaffold(
        backgroundColor: bgCol,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            color: textMuted,
            onPressed: () {
              if (Navigator.canPop(context)) Navigator.pop(context);
            },
          ),
          title: Text(
            'Reports',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: textPrim,
            ),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.description_outlined,
                    color: AppColors.accent,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'No Reports Available',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: textPrim,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Connect your child profile to access finalized clinical reports.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: textMuted,
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () => appState.loadParentData(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.accentInk,
                  ),
                  child: const Text('Refresh'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final child = appState.selectedStudent;
    final students = appState.students.isNotEmpty ? appState.students : [child];
    final childName = child.name.isNotEmpty ? child.name : 'habtemariam delelew';
    final nameParts = childName.trim().split(RegExp(r'\s+'));
    final firstName = nameParts.isNotEmpty ? nameParts[0].toLowerCase() : 'habtemariam';
    final initials = nameParts.length >= 2
        ? '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase()
        : (nameParts.isNotEmpty && nameParts[0].isNotEmpty
            ? nameParts[0].substring(0, nameParts[0].length >= 2 ? 2 : 1).toUpperCase()
            : 'HD');
    final therapistName = child.therapistName.isNotEmpty ? child.therapistName : 'Sara';

    final notes = appState.approvedNotesForSelectedChild;

    return Scaffold(
      backgroundColor: bgCol,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Static Top Header: [Back Arrow] Reports ... [Action Icon]
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              color: bgCol,
              child: Row(
                children: [
                  if (Navigator.canPop(context)) ...[
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        size: 22,
                      ),
                      color: textMuted,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 14),
                  ] else ...[
                    const Icon(
                      Icons.description_outlined,
                      size: 22,
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: 14),
                  ],
                  Text(
                    'Session Notes',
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
                      Icons.tune_rounded,
                      size: 22,
                    ),
                    color: textMuted,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => _showStudentSelector(context, appState, students, child),
                  ),
                ],
              ),
            ),

            // Scrollable Content
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  // 2. Student Selector Dropdown Box
            InkWell(
              onTap: () => _showStudentSelector(context, appState, students, child),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: surfaceCol,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderCol, width: 1.2),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.accent,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        initials,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.accentInk,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        childName,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: textPrim,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: textMuted,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // 3. Filter Chips: All | Monthly | Sessions | Assess
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(_filters.length, (index) {
                  final isSelected = _selectedFilterIndex == index;
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: InkWell(
                      onTap: () => setState(() => _selectedFilterIndex = index),
                      borderRadius: BorderRadius.circular(22),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isSelected ? 20 : 18,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF151928) : surfaceCol,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: isSelected ? AppColors.accent : borderCol,
                            width: 1.2,
                          ),
                        ),
                        child: Text(
                          _filters[index],
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected ? AppColors.accent : textMuted,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 28),

            // 4. Content Area:
            if (_selectedFilterIndex == 2 && notes.isNotEmpty) ...[
              // SESSIONS FILTER (Displays available session note cards)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Session Notes (${notes.length})',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: textPrim,
                    ),
                  ),
                  Text(
                    child.therapistName.isNotEmpty ? child.therapistName : 'Care Team',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ...notes.map((note) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildSessionNoteListCard(
                      context,
                      note,
                      surfaceCol,
                      surfaceSubtle,
                      borderCol,
                      textPrim,
                      textMuted,
                    ),
                  )),
            ] else ...[
              // EMPTY STATE (Matches screenshot exactly for All / Monthly / Assess)
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 74,
                      height: 74,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF242220),
                        border: Border.all(
                          color: const Color(0xFF6B5825),
                          width: 1.4,
                        ),
                      ),
                      child: const Icon(
                        Icons.article_outlined,
                        size: 34,
                        color: AppColors.accent,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'No reports yet',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: textPrim,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        '$therapistName will share finalized reports here as $firstName\'s therapy progresses.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          height: 1.45,
                          color: textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // 5. Divider Header: What you'll receive
              Row(
                children: [
                  const Expanded(
                    child: Divider(
                      color: Color(0xFF232A44),
                      thickness: 1,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text(
                      "What you'll receive",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: textMuted,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Divider(
                      color: Color(0xFF232A44),
                      thickness: 1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // 6. Explanation Cards (3 Cards)
              // Card 1: Monthly progress report
              _buildFeatureCard(
                icon: Icons.pie_chart_outline_rounded,
                iconColor: const Color(0xFFE5A93C),
                iconBg: const Color(0xFF26231A),
                title: 'Monthly progress report',
                subtitle: 'Detailed summary of goals, attendance, and skill development each month.',
                surfaceCol: surfaceCol,
                borderCol: borderCol,
                textPrim: textPrim,
                textMuted: textMuted,
              ),
              const SizedBox(height: 12),

              // Card 2: Session notes and reviews (Tapping views Sessions)
              _buildFeatureCard(
                icon: Icons.chat_bubble_outline_rounded,
                iconColor: const Color(0xFF818CF8),
                iconBg: const Color(0xFF202640),
                title: 'Session notes and reviews',
                subtitle: 'Therapist observations and notes from individual therapy sessions.',
                surfaceCol: surfaceCol,
                borderCol: borderCol,
                textPrim: textPrim,
                textMuted: textMuted,
                onTap: () {
                  if (notes.isNotEmpty) {
                    setState(() => _selectedFilterIndex = 2);
                  }
                },
              ),
              const SizedBox(height: 12),

              // Card 3: Assessments and goal reports
              _buildFeatureCard(
                icon: Icons.verified_outlined,
                iconColor: const Color(0xFF10B981),
                iconBg: const Color(0xFF192A2C),
                title: 'Assessments and goal reports',
                subtitle: 'Formal skill assessments and progress toward therapy goals.',
                surfaceCol: surfaceCol,
                borderCol: borderCol,
                textPrim: textPrim,
                textMuted: textMuted,
              ),
            ],
          ],
        ),
      ),
    ],
  ),
),
);
  }

  // ── Feature Card Builder ────────────────────────────────────────────────────
  Widget _buildFeatureCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String subtitle,
    required Color surfaceCol,
    required Color borderCol,
    required Color textPrim,
    required Color textMuted,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: surfaceCol,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderCol, width: 1.2),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: textPrim,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      height: 1.4,
                      color: textMuted,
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

  // ── Session Note List Card ──────────────────────────────────────────────────
  Widget _buildSessionNoteListCard(
    BuildContext context,
    SessionNote note,
    Color surfaceCol,
    Color surfaceSubtle,
    Color borderCol,
    Color textPrim,
    Color textMuted,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceCol,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderCol, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF282E4E),
                ),
                alignment: Alignment.center,
                child: Text(
                  note.therapistName.isNotEmpty ? note.therapistName[0].toUpperCase() : 'S',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFA594E6),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      note.therapistName.split(',').first.trim(),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: textPrim,
                      ),
                    ),
                    Text(
                      note.date,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: textMuted,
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
                      builder: (_) => SessionNoteDetailView(noteId: note.id),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View →',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            note.summary,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              height: 1.45,
              color: const Color(0xFFD2D7E5),
            ),
          ),
        ],
      ),
    );
  }

  // ── Student Selector Modal ──────────────────────────────────────────────────
  void _showStudentSelector(
    BuildContext context,
    AppState appState,
    List<Student> students,
    Student selected,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFF28304D),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Select Child',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 14),
              ...students.map((s) {
                final isCur = s.id == selected.id;
                final sParts = s.name.trim().split(RegExp(r'\s+'));
                final sInitials = sParts.length >= 2
                    ? '${sParts[0][0]}${sParts[1][0]}'.toUpperCase()
                    : (sParts.isNotEmpty && sParts[0].isNotEmpty
                        ? sParts[0].substring(0, sParts[0].length >= 2 ? 2 : 1).toUpperCase()
                        : 'C');

                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isCur ? AppColors.accent : const Color(0xFF252C48),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      sInitials,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: isCur ? AppColors.accentInk : AppColors.darkTextSecondary,
                      ),
                    ),
                  ),
                  title: Text(
                    s.name,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14.5,
                      fontWeight: isCur ? FontWeight.w700 : FontWeight.w500,
                      color: isCur ? AppColors.accent : Colors.white,
                    ),
                  ),
                  subtitle: Text(
                    '${s.code} · ${s.primaryDiagnosis}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: AppColors.darkTextMuted,
                    ),
                  ),
                  trailing: isCur
                      ? const Icon(Icons.check_circle_rounded, color: AppColors.accent)
                      : null,
                  onTap: () {
                    appState.selectStudent(s);
                    Navigator.pop(ctx);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
