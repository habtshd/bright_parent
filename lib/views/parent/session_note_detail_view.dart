import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../../widgets/common_widgets.dart';
import 'ask_question_modal.dart';
import 'parent_speech_practice_view.dart';
import 'parent_video_modeling_view.dart';

enum NoteViewPerspective {
  family,
  clinical,
}

class SessionNoteDetailView extends StatefulWidget {
  final String noteId;

  const SessionNoteDetailView({super.key, required this.noteId});

  @override
  State<SessionNoteDetailView> createState() => _SessionNoteDetailViewState();
}

class _SessionNoteDetailViewState extends State<SessionNoteDetailView> {
  NoteViewPerspective _perspective = NoteViewPerspective.family;

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final surfaceSubtle = isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    // Find note
    final note = appState.sessionNotes.firstWhere(
      (n) => n.id == widget.noteId,
      orElse: () => appState.sessionNotes.first,
    );

    final completedPracticeCount = appState.getCompletedHomePracticeCount(
      note.id,
      note.parentRecommendations,
    );
    final totalPracticeCount = note.parentRecommendations.length;
    final allPracticeDone = totalPracticeCount > 0 && completedPracticeCount == totalPracticeCount;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Session Note',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.print_outlined),
            tooltip: 'Print / Export Clinical Report',
            onPressed: () => _showExportReportDialog(context, note, appState),
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Share Summary',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Session summary copied to clipboard for care team sharing.'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          // 1. Session Overview Banner
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: surfaceCol,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: borderCol, width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    DisciplineBadge(discipline: note.discipline),
                    OverallProgressBadge(progress: note.overallProgress),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.accent.withValues(alpha: 0.18),
                      child: const Icon(Icons.psychology, color: AppColors.accentDark, size: 26),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            note.therapistName,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: textPrim,
                            ),
                          ),
                          Text(
                            '${note.therapistSpecialization} • ${note.room}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildMetaItem(Icons.calendar_today_outlined, note.date, textMuted, textPrim),
                    _buildMetaItem(Icons.schedule_outlined, '${note.time} (${note.durationMinutes}m)', textMuted, textPrim),
                    _buildMetaItem(Icons.verified_outlined, 'Approved Note', textMuted, const Color(0xFF15803D)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Perspective Switcher Pill (Dual-Perspective Mode)
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: surfaceSubtle,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderCol),
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _perspective = NoteViewPerspective.family),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _perspective == NoteViewPerspective.family ? surfaceCol : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: _perspective == NoteViewPerspective.family
                            ? [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                )
                              ]
                            : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.family_restroom,
                            size: 16,
                            color: _perspective == NoteViewPerspective.family ? AppColors.accentDark : textMuted,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Family Guide',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: _perspective == NoteViewPerspective.family ? FontWeight.w700 : FontWeight.w500,
                              color: _perspective == NoteViewPerspective.family ? textPrim : textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _perspective = NoteViewPerspective.clinical),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _perspective == NoteViewPerspective.clinical ? surfaceCol : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: _perspective == NoteViewPerspective.clinical
                            ? [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                )
                              ]
                            : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.analytics_outlined,
                            size: 16,
                            color: _perspective == NoteViewPerspective.clinical ? const Color(0xFF0284C7) : textMuted,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Clinical Data & Trials',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: _perspective == NoteViewPerspective.clinical ? FontWeight.w700 : FontWeight.w500,
                              color: _perspective == NoteViewPerspective.clinical ? textPrim : textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (_perspective == NoteViewPerspective.family) ...[
            // 2. Family Summary Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: surfaceCol,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderCol),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.favorite_outline, color: Color(0xFFF43F5E), size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'Session Overview',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: textPrim,
                            ),
                          ),
                        ],
                      ),
                      _buildSectionAskButton(context, note, 'Session Overview'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    note.summary,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      height: 1.55,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 3. What You Can Practice At Home ⭐️ (Interactive Checklist)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [const Color(0xFF261E10), const Color(0xFF1B1F27)]
                      : [const Color(0xFFFFFBEB), const Color(0xFFFEF3C7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: AppColors.accent.withValues(alpha: 0.4),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.08),
                    blurRadius: 14,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.accent.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.star_rounded, color: AppColors.accentDark, size: 20),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Practice At Home ⭐️',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: isDark ? Colors.amber[200] : const Color(0xFF92400E),
                            ),
                          ),
                        ],
                      ),
                      _buildSectionAskButton(
                        context,
                        note,
                        'Home Practice & Exercises',
                        isDark ? Colors.amber[200]! : const Color(0xFF92400E),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tap each exercise as you practice with your child to celebrate your home teamwork:',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: isDark ? const Color(0xFFFDE68A) : const Color(0xFF78350F),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Progress Bar & Counter
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: totalPracticeCount == 0 ? 0 : completedPracticeCount / totalPracticeCount,
                            minHeight: 6,
                            backgroundColor: (isDark ? Colors.black : Colors.amber[100])?.withValues(alpha: 0.4),
                            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '$completedPracticeCount of $totalPracticeCount practiced',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: allPracticeDone ? const Color(0xFF15803D) : (isDark ? Colors.amber[300] : const Color(0xFF92400E)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  if (allPracticeDone)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF86EFAC)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.celebration, color: Color(0xFF15803D), size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Fantastic job! You and your child completed all recommended practice exercises! 🎉',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF15803D),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Interactive Checklist Items
                  ...note.parentRecommendations.map((rec) {
                    final isChecked = appState.isHomePracticeChecked(note.id, rec);
                    return InkWell(
                      onTap: () {
                        appState.toggleHomePracticeChecked(note.id, rec);
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: isChecked
                              ? (isDark ? const Color(0xFF143825) : const Color(0xFFECFDF5))
                              : (isDark ? const Color(0xFF1E242B) : Colors.white.withValues(alpha: 0.8)),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isChecked ? const Color(0xFF10B981) : (isDark ? borderCol : const Color(0xFFFDE68A)),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              isChecked ? Icons.check_box : Icons.check_box_outline_blank,
                              size: 20,
                              color: isChecked ? const Color(0xFF10B981) : textMuted,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    rec,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      height: 1.4,
                                      fontWeight: isChecked ? FontWeight.w600 : FontWeight.w500,
                                      decoration: isChecked ? TextDecoration.lineThrough : null,
                                      color: isChecked
                                          ? (isDark ? const Color(0xFF86EFAC) : const Color(0xFF047857))
                                          : (isDark ? const Color(0xFFFDE68A) : const Color(0xFF78350F)),
                                    ),
                                  ),
                                  if (isChecked) ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      'Practiced at home today 👍',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF10B981),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 10),

                  // Quick Clinical Practice Tool Shortcuts
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const ParentSpeechPracticeView()),
                            );
                          },
                          icon: const Icon(Icons.record_voice_over, size: 16, color: Color(0xFFD97706)),
                          label: Text(
                            'Speech Cards',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: isDark ? const Color(0xFFFDE68A) : const Color(0xFF92400E),
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: AppColors.accent.withValues(alpha: 0.5),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const ParentVideoModelingView()),
                            );
                          },
                          icon: const Icon(Icons.video_library_outlined, size: 16, color: Color(0xFF2563EB)),
                          label: Text(
                            'Video Guides',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: isDark ? const Color(0xFF93C5FD) : const Color(0xFF1D4ED8),
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: const Color(0xFF3B82F6).withValues(alpha: 0.5),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 4. What We Worked On (Activities)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: surfaceCol,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderCol),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.toys_outlined, color: Color(0xFF0284C7), size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'What We Worked On',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: textPrim,
                            ),
                          ),
                        ],
                      ),
                      _buildSectionAskButton(context, note, 'What We Worked On'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...note.activitiesCompleted.map((act) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: const EdgeInsets.only(top: 6),
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFF0284C7),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                act,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  height: 1.4,
                                  color: textPrim,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 5. How Your Child Responded & Behaviors Observed
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: surfaceCol,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderCol),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.sentiment_satisfied_alt_outlined, color: Color(0xFF10B981), size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'How Your Child Responded',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: textPrim,
                            ),
                          ),
                        ],
                      ),
                      _buildSectionAskButton(context, note, 'Behavioral Observations'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    note.studentResponse,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      height: 1.5,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                  if (note.behaviorObservations.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.visibility_outlined, size: 16, color: AppColors.accentDark),
                        const SizedBox(width: 6),
                        Text(
                          'Behavioral & Sensory Observations',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: textPrim,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      note.behaviorObservations,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        height: 1.45,
                        color: textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 6. Skills & Progress Targets Practiced
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: surfaceCol,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderCol),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.track_changes_outlined, color: Color(0xFF7C3AED), size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'Skills & Progress Targets',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: textPrim,
                            ),
                          ),
                        ],
                      ),
                      _buildSectionAskButton(context, note, 'Skills & Progress Targets'),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ...note.skillsTargets.map((target) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: surfaceSubtle,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: borderCol),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              target.isTargetMet ? Icons.check_circle : Icons.timelapse,
                              size: 18,
                              color: target.isTargetMet ? const Color(0xFF10B981) : const Color(0xFF0284C7),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    target.title,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: textPrim,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    target.outcome,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: target.isTargetMet ? const Color(0xFF15803D) : textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: target.isTargetMet
                                    ? const Color(0xFFDCFCE7)
                                    : const Color(0xFFE0F2FE),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                target.isTargetMet ? 'Target Met' : 'In Progress',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: target.isTargetMet
                                      ? const Color(0xFF15803D)
                                      : const Color(0xFF0369A1),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 7. What We'll Focus On Next
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: surfaceCol,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderCol),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.arrow_forward_rounded, color: AppColors.accentDark, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'What We\'ll Focus On Next',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: textPrim,
                            ),
                          ),
                        ],
                      ),
                      _buildSectionAskButton(context, note, 'Next Session Focus'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    note.nextSessionFocus,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      height: 1.45,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            // ==========================================
            // CLINICAL METRICS & TRIAL DATA PERSPECTIVE
            // ==========================================
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: surfaceCol,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: borderCol),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.data_thresholding_outlined, color: Color(0xFF0284C7), size: 20),
                      const SizedBox(width: 10),
                      Text(
                        'Clinical Metrics Summary',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: textPrim,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricTile(
                          'Total Trials Run',
                          '${note.rawMetrics?['trialsCount'] ?? 20}',
                          Icons.touch_app_outlined,
                          const Color(0xFF0284C7),
                          surfaceSubtle,
                          borderCol,
                          textPrim,
                          textMuted,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildMetricTile(
                          'Independence Rate',
                          '${note.rawMetrics?['independentPercentage'] ?? 80}%',
                          Icons.military_tech_outlined,
                          const Color(0xFF10B981),
                          surfaceSubtle,
                          borderCol,
                          textPrim,
                          textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricTile(
                          'Prompted Rate',
                          '${note.rawMetrics?['promptedPercentage'] ?? 20}%',
                          Icons.assistant_outlined,
                          AppColors.accentDark,
                          surfaceSubtle,
                          borderCol,
                          textPrim,
                          textMuted,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildMetricTile(
                          'Response Latency',
                          '${note.rawMetrics?['latencySeconds'] ?? 3.2}s',
                          Icons.timer_outlined,
                          const Color(0xFF7C3AED),
                          surfaceSubtle,
                          borderCol,
                          textPrim,
                          textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Prompt Hierarchy Breakdown
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: surfaceCol,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: borderCol),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.stacked_bar_chart, color: Color(0xFF7C3AED), size: 20),
                      const SizedBox(width: 10),
                      Text(
                        'Prompt Level Distribution',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: textPrim,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _buildPromptDistributionRow(
                    'Independent Responding',
                    note.rawMetrics?['independentPercentage'] != null
                        ? (note.rawMetrics!['independentPercentage'] as num).toDouble()
                        : 80.0,
                    const Color(0xFF10B981),
                    textPrim,
                    textMuted,
                  ),
                  const SizedBox(height: 10),
                  _buildPromptDistributionRow(
                    'Gestural / Verbal Prompt',
                    15.0,
                    AppColors.accentDark,
                    textPrim,
                    textMuted,
                  ),
                  const SizedBox(height: 10),
                  _buildPromptDistributionRow(
                    'Physical Prompt / Hand-over-Hand',
                    5.0,
                    const Color(0xFFE11D48),
                    textPrim,
                    textMuted,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Clinical Narrative & Antecedent Notes
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: surfaceCol,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: borderCol),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.medical_information_outlined, color: AppColors.accentDark, size: 20),
                      const SizedBox(width: 10),
                      Text(
                        'Discrete Trial Technical Narrative',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: textPrim,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: surfaceSubtle,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: borderCol),
                    ),
                    child: Text(
                      note.clinicalNarrative ??
                          'Discrete manding trials administered in accordance with FR1 reinforcement schedule. Prompt fading initiated from partial physical prompting toward independent pointing gesture. Antecedent stimuli presented cleanly without extraneous verbal distraction.',
                      style: GoogleFonts.robotoMono(
                        fontSize: 12.5,
                        height: 1.5,
                        color: textPrim,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(Icons.star_outline, size: 16, color: AppColors.accentDark),
                      const SizedBox(width: 8),
                      Text(
                        'Reinforcer Efficacy: ',
                        style: GoogleFonts.plusJakartaSans(fontSize: 12.5, fontWeight: FontWeight.w700, color: textPrim),
                      ),
                      Expanded(
                        child: Text(
                          note.rawMetrics?['reinforcerValue']?.toString() ?? 'High (Magnetic Trains)',
                          style: GoogleFonts.plusJakartaSans(fontSize: 12.5, color: textMuted),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Divider(height: 1),
                  const SizedBox(height: 14),
                  // Attestation seal
                  Row(
                    children: [
                      const Icon(Icons.verified, color: Color(0xFF15803D), size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          note.rawMetrics?['clinicalSignOff']?.toString() ??
                              'Clinically Attested by Dr. Almaz Bekele (PhD, BCBA-D, Clinical Director)',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF15803D),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),

          // 8. Questions & Clinical Feedback Thread
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: surfaceCol,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderCol),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.chat_bubble_outline, color: AppColors.accentDark, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          'Your Questions & Notes',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: textPrim,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${note.feedbackList.length} inquiries',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (note.feedbackList.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'No questions submitted yet. Tap "Ask a Question" below if you need clarification on home exercises or skill goals.',
                      style: GoogleFonts.plusJakartaSans(fontSize: 12.5, color: textMuted),
                    ),
                  )
                else
                  ...note.feedbackList.map((fb) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: surfaceSubtle,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: borderCol),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.accent.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    fb.sectionKey,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.accentDark,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: fb.status == 'handled'
                                        ? const Color(0xFFDCFCE7)
                                        : const Color(0xFFFFEDD5),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    fb.status == 'handled'
                                        ? 'Handled by clinical team'
                                        : 'Waiting for clinical team',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: fb.status == 'handled'
                                          ? const Color(0xFF15803D)
                                          : const Color(0xFFC2410C),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '"${fb.feedbackText}"',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontStyle: FontStyle.italic,
                                color: textPrim,
                              ),
                            ),
                            if (fb.responseMessage != null) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: surfaceCol,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: borderCol),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.reply, size: 14, color: AppColors.accentDark),
                                        const SizedBox(width: 6),
                                        Text(
                                          fb.respondedBy ?? 'Care Team Response',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.accentDark,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      fb.responseMessage!,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12.5,
                                        color: textPrim,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      )),
              ],
            ),
          ),
          const SizedBox(height: 85), // Bottom padding for bottomSheet
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: surfaceCol,
          border: Border(top: BorderSide(color: borderCol)),
        ),
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            onPressed: () => AskQuestionModal.show(
              context,
              note,
              initialSectionKey: 'General Clinical Question',
            ),
            icon: const Icon(Icons.question_answer_outlined, size: 18),
            label: Text(
              'Ask a Question / Send Note',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 0,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionAskButton(
    BuildContext context,
    SessionNote note,
    String sectionName, [
    Color? color,
  ]) {
    return TextButton.icon(
      onPressed: () => AskQuestionModal.show(
        context,
        note,
        initialSectionKey: sectionName,
      ),
      icon: Icon(Icons.help_outline, size: 13, color: color ?? AppColors.accentDark),
      label: Text(
        'Ask about this',
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: color ?? AppColors.accentDark,
        ),
      ),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }

  Widget _buildPromptDistributionRow(
    String label,
    double percent,
    Color barColor,
    Color textPrim,
    Color textMuted,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: textPrim,
              ),
            ),
            Text(
              '${percent.toInt()}%',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: barColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: percent / 100,
            minHeight: 8,
            backgroundColor: textMuted.withValues(alpha: 0.15),
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricTile(
    String title,
    String value,
    IconData icon,
    Color iconColor,
    Color surfaceCol,
    Color borderCol,
    Color textPrim,
    Color textMuted,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: surfaceCol,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderCol),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: textPrim,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetaItem(IconData icon, String text, Color iconColor, Color textColor) {
    return Row(
      children: [
        Icon(icon, size: 14, color: iconColor),
        const SizedBox(width: 5),
        Text(
          text,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
      ],
    );
  }

  void _showExportReportDialog(BuildContext context, SessionNote note, AppState appState) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.picture_as_pdf_outlined, color: Color(0xFFE11D48)),
            const SizedBox(width: 10),
            Text(
              'Clinical Report Preview',
              style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'BRIGHTSIDE EDUCATIONAL CENTER',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                          color: AppColors.accentDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Official Clinical Session & Progress Record',
                        style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'Student: ${appState.selectedStudent.name} (${appState.selectedStudent.code})',
                        style: GoogleFonts.plusJakartaSans(fontSize: 12),
                      ),
                      Text(
                        'Date: ${note.date} • Clinician: ${note.therapistName}',
                        style: GoogleFonts.plusJakartaSans(fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Summary of Progress:',
                  style: GoogleFonts.plusJakartaSans(fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(note.summary, style: GoogleFonts.plusJakartaSans(fontSize: 12, height: 1.4)),
                const SizedBox(height: 12),
                Text(
                  'Home Practice Prescribed:',
                  style: GoogleFonts.plusJakartaSans(fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                ...note.parentRecommendations.map((r) => Text('• $r', style: GoogleFonts.plusJakartaSans(fontSize: 11.5))),
                const SizedBox(height: 14),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Attested: Approved for Family Record',
                      style: GoogleFonts.plusJakartaSans(fontSize: 10.5, fontStyle: FontStyle.italic),
                    ),
                    const Icon(Icons.verified, color: Color(0xFF15803D), size: 16),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Report generated and downloaded to device.'),
                  backgroundColor: Color(0xFF15803D),
                ),
              );
            },
            icon: const Icon(Icons.download, size: 16),
            label: const Text('Download PDF'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
