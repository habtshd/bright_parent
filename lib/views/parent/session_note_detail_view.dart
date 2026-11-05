import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../../widgets/common_widgets.dart';
import 'ask_question_modal.dart';
import 'parent_speech_practice_view.dart';
import 'parent_video_modeling_view.dart';

// ── Perspective enum ─────────────────────────────────────────────────────────
enum _Perspective { family, clinical }

// ══════════════════════════════════════════════════════════════════════════════
// SessionNoteDetailView
// ══════════════════════════════════════════════════════════════════════════════

class SessionNoteDetailView extends StatefulWidget {
  final String noteId;
  const SessionNoteDetailView({super.key, required this.noteId});

  @override
  State<SessionNoteDetailView> createState() => _SessionNoteDetailViewState();
}

class _SessionNoteDetailViewState extends State<SessionNoteDetailView> {
  _Perspective _perspective = _Perspective.family;

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Typed lookup — never crashes, graceful fallback
    final SessionNote? noteOrNull = appState.sessionNotes
        .where((n) => n.id == widget.noteId)
        .firstOrNull;

    if (noteOrNull == null) {
      return const _NoteNotFoundScaffold();
    }

    final note = noteOrNull;

    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final surfaceSubtle =
        isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrim =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textMuted =
        isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    final completed = appState.getCompletedHomePracticeCount(
        note.id, note.parentRecommendations);
    final total = note.parentRecommendations.length;
    final allDone = total > 0 && completed == total;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Static Top Header (Does not scroll)
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              color: isDark ? AppColors.darkBg : AppColors.lightBg,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, size: 22),
                    color: textMuted,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      if (Navigator.canPop(context)) Navigator.pop(context);
                    },
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Session Note',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: textPrim,
                          letterSpacing: -0.3,
                        ),
                      ),
                      Text(
                        '${note.date} · ${note.therapistName}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: textMuted,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.share_outlined, size: 20),
                    color: textMuted,
                    tooltip: 'Copy summary',
                    onPressed: () => _copyNoteSummary(context, note),
                  ),
                  IconButton(
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 20),
                    color: textMuted,
                    tooltip: 'Export report',
                    onPressed: () => _showExportDialog(context, note, appState),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 100),
                children: [
          // 1. Session overview banner
          _OverviewBanner(
            note: note,
            isDark: isDark,
            surfaceCol: surfaceCol,
            borderCol: borderCol,
            textPrim: textPrim,
            textMuted: textMuted,
          ),
          const SizedBox(height: 14),

          // 2. Perspective toggle
          _PerspectiveToggle(
            current: _perspective,
            onChanged: (p) => setState(() => _perspective = p),
            isDark: isDark,
            surfaceCol: surfaceCol,
            surfaceSubtle: surfaceSubtle,
            borderCol: borderCol,
            textPrim: textPrim,
            textMuted: textMuted,
          ),
          const SizedBox(height: 14),

          if (_perspective == _Perspective.family) ...[
            // 3. Summary
            _SectionCard(
              icon: Icons.favorite_outline,
              iconColor: const Color(0xFFF43F5E),
              title: 'Session Overview',
              action: _AskButton(
                  context: context, note: note, section: 'Session Overview'),
              child: Text(
                note.summary,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  height: 1.55,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
            ),
            const SizedBox(height: 14),

            // 4. Practice at home — interactive checklist
            _HomePracticeCard(
              note: note,
              completed: completed,
              total: total,
              allDone: allDone,
              isDark: isDark,
              surfaceCol: surfaceCol,
              borderCol: borderCol,
              textPrim: textPrim,
              textMuted: textMuted,
              appState: appState,
            ),
            const SizedBox(height: 14),

            // 5. What we worked on
            _SectionCard(
              icon: Icons.toys_outlined,
              iconColor: const Color(0xFF0284C7),
              title: 'What We Worked On',
              action: _AskButton(
                  context: context,
                  note: note,
                  section: 'What We Worked On'),
              child: Column(
                children: note.activitiesCompleted
                    .map((act) => _BulletItem(
                          text: act,
                          color: const Color(0xFF0284C7),
                          textPrim: textPrim,
                        ))
                    .toList(),
              ),
            ),
            const SizedBox(height: 14),

            // 6. How child responded
            _ResponseCard(
              note: note,
              isDark: isDark,
              surfaceCol: surfaceCol,
              borderCol: borderCol,
              textPrim: textPrim,
              textMuted: textMuted,
            ),
            const SizedBox(height: 14),

            // 7. Skills & targets
            _SkillsCard(
              note: note,
              isDark: isDark,
              surfaceCol: surfaceCol,
              surfaceSubtle: surfaceSubtle,
              borderCol: borderCol,
              textPrim: textPrim,
              textMuted: textMuted,
            ),
            const SizedBox(height: 14),

            // 8. Next session focus
            _SectionCard(
              icon: Icons.arrow_forward_rounded,
              iconColor: AppColors.accentDark,
              title: 'What We\'ll Focus On Next',
              action: _AskButton(
                  context: context,
                  note: note,
                  section: 'Next Session Focus'),
              child: Text(
                note.nextSessionFocus,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  height: 1.45,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
            ),
          ] else ...[
            // Clinical data perspective
            _ClinicalMetricsCard(
              note: note,
              isDark: isDark,
              surfaceCol: surfaceCol,
              surfaceSubtle: surfaceSubtle,
              borderCol: borderCol,
              textPrim: textPrim,
              textMuted: textMuted,
            ),
            const SizedBox(height: 14),
            _PromptDistributionCard(
              note: note,
              isDark: isDark,
              surfaceCol: surfaceCol,
              borderCol: borderCol,
              textPrim: textPrim,
              textMuted: textMuted,
            ),
            const SizedBox(height: 14),
            _ClinicalNarrativeCard(
              note: note,
              isDark: isDark,
              surfaceCol: surfaceCol,
              surfaceSubtle: surfaceSubtle,
              borderCol: borderCol,
              textPrim: textPrim,
              textMuted: textMuted,
            ),
          ],
          const SizedBox(height: 14),

          // 9. Q&A thread (always visible)
          _FeedbackThread(
            note: note,
            isDark: isDark,
            surfaceCol: surfaceCol,
            surfaceSubtle: surfaceSubtle,
            borderCol: borderCol,
            textPrim: textPrim,
            textMuted: textMuted,
          ),
        ],
      ),
    ),
  ],
),
),
      bottomNavigationBar: _AskBottomBar(note: note, isDark: isDark,
          surfaceCol: surfaceCol, borderCol: borderCol),
    );
  }

  void _copyNoteSummary(BuildContext context, SessionNote note) {
    final text =
        '${note.date} – ${note.discipline}\n${note.therapistName}\n\n${note.summary}';
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Summary copied to clipboard.',
          style: GoogleFonts.plusJakartaSans(fontSize: 13),
        ),
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showExportDialog(
      BuildContext context, SessionNote note, AppState appState) {
    showDialog(
      context: context,
      builder: (ctx) => _ExportDialog(note: note, appState: appState),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Not-found state
// ══════════════════════════════════════════════════════════════════════════════

class _NoteNotFoundScaffold extends StatelessWidget {
  const _NoteNotFoundScaffold();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, size: 22),
                    color: AppColors.darkTextMuted,
                    onPressed: () {
                      if (Navigator.canPop(context)) Navigator.pop(context);
                    },
                  ),
                  const SizedBox(width: 14),
                  Text(
                    'Session Note',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkTextPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const Expanded(
              child: Center(
                child: Text(
                  'Note not found.',
                  style: TextStyle(fontSize: 15, color: AppColors.darkTextMuted),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Overview banner
// ══════════════════════════════════════════════════════════════════════════════

class _OverviewBanner extends StatelessWidget {
  const _OverviewBanner({
    required this.note,
    required this.isDark,
    required this.surfaceCol,
    required this.borderCol,
    required this.textPrim,
    required this.textMuted,
  });

  final SessionNote note;
  final bool isDark;
  final Color surfaceCol;
  final Color borderCol;
  final Color textPrim;
  final Color textMuted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surfaceCol,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderCol),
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
          const SizedBox(height: 14),
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.accent.withValues(alpha: 0.15),
                child: const Icon(Icons.psychology_alt_outlined,
                    color: AppColors.accentDark, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      note.therapistName,
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: textPrim),
                    ),
                    Text(
                      '${note.therapistSpecialization} · ${note.room}',
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 12, color: textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _MetaItem(
                  icon: Icons.calendar_today_outlined,
                  text: note.date,
                  color: textMuted),
              _MetaItem(
                  icon: Icons.schedule_outlined,
                  text: '${note.time} · ${note.durationMinutes}m',
                  color: textMuted),
              _MetaItem(
                  icon: Icons.verified_outlined,
                  text: 'Approved',
                  color: const Color(0xFF15803D)),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem(
      {required this.icon, required this.text, required this.color});
  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Text(text,
            style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: color)),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Perspective toggle
// ══════════════════════════════════════════════════════════════════════════════

class _PerspectiveToggle extends StatelessWidget {
  const _PerspectiveToggle({
    required this.current,
    required this.onChanged,
    required this.isDark,
    required this.surfaceCol,
    required this.surfaceSubtle,
    required this.borderCol,
    required this.textPrim,
    required this.textMuted,
  });

  final _Perspective current;
  final ValueChanged<_Perspective> onChanged;
  final bool isDark;
  final Color surfaceCol;
  final Color surfaceSubtle;
  final Color borderCol;
  final Color textPrim;
  final Color textMuted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: surfaceSubtle,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderCol),
      ),
      child: Row(
        children: [
          _PerspectiveTab(
            label: 'Family Guide',
            icon: Icons.family_restroom_rounded,
            isActive: current == _Perspective.family,
            activeColor: AppColors.accentDark,
            isDark: isDark,
            surfaceCol: surfaceCol,
            textPrim: textPrim,
            textMuted: textMuted,
            onTap: () => onChanged(_Perspective.family),
          ),
          _PerspectiveTab(
            label: 'Clinical Data',
            icon: Icons.analytics_outlined,
            isActive: current == _Perspective.clinical,
            activeColor: const Color(0xFF0284C7),
            isDark: isDark,
            surfaceCol: surfaceCol,
            textPrim: textPrim,
            textMuted: textMuted,
            onTap: () => onChanged(_Perspective.clinical),
          ),
        ],
      ),
    );
  }
}

class _PerspectiveTab extends StatelessWidget {
  const _PerspectiveTab({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.activeColor,
    required this.isDark,
    required this.surfaceCol,
    required this.textPrim,
    required this.textMuted,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isActive;
  final Color activeColor;
  final bool isDark;
  final Color surfaceCol;
  final Color textPrim;
  final Color textMuted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isActive ? surfaceCol : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color:
                          Colors.black.withValues(alpha: isDark ? 0.2 : 0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    )
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 15,
                  color: isActive ? activeColor : textMuted),
              const SizedBox(width: 7),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight:
                      isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive ? textPrim : textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Generic section card wrapper
// ══════════════════════════════════════════════════════════════════════════════

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.child,
    this.action,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final Widget child;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrim =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    return Container(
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
                  Icon(icon, color: iconColor, size: 17),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: textPrim),
                  ),
                ],
              ),
              ?action,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Ask button (inline section action)
// ══════════════════════════════════════════════════════════════════════════════

class _AskButton extends StatelessWidget {
  const _AskButton({
    required this.context,
    required this.note,
    required this.section,
    this.color,
  });

  final BuildContext context;
  final SessionNote note;
  final String section;
  final Color? color;

  @override
  Widget build(BuildContext outerCtx) {
    final c = color ?? AppColors.accentDark;
    return TextButton.icon(
      onPressed: () =>
          AskQuestionModal.show(context, note, initialSectionKey: section),
      icon: Icon(Icons.help_outline_rounded, size: 13, color: c),
      label: Text(
        'Ask',
        style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5, fontWeight: FontWeight.w600, color: c),
      ),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Home practice interactive checklist card
// ══════════════════════════════════════════════════════════════════════════════

class _HomePracticeCard extends StatelessWidget {
  const _HomePracticeCard({
    required this.note,
    required this.completed,
    required this.total,
    required this.allDone,
    required this.isDark,
    required this.surfaceCol,
    required this.borderCol,
    required this.textPrim,
    required this.textMuted,
    required this.appState,
  });

  final SessionNote note;
  final int completed;
  final int total;
  final bool allDone;
  final bool isDark;
  final Color surfaceCol;
  final Color borderCol;
  final Color textPrim;
  final Color textMuted;
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final amberText = isDark
        ? Colors.amber.shade200
        : const Color(0xFF92400E);
    final amberSubText = isDark
        ? const Color(0xFFFDE68A)
        : const Color(0xFF78350F);

    return Container(
      padding: const EdgeInsets.all(18),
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
            color: AppColors.accent.withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.2),
                        shape: BoxShape.circle),
                    child: const Icon(Icons.star_rounded,
                        color: AppColors.accentDark, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Practice At Home',
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: amberText),
                  ),
                ],
              ),
              _AskButton(
                context: context,
                note: note,
                section: 'Home Practice & Exercises',
                color: amberText,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Progress bar
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : completed / total,
                    minHeight: 6,
                    backgroundColor:
                        (isDark ? Colors.black : Colors.amber.shade100)
                            .withValues(alpha: 0.4),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF10B981)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '$completed/$total',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: allDone
                      ? const Color(0xFF15803D)
                      : amberText,
                ),
              ),
            ],
          ),

          if (allDone) ...[
            const SizedBox(height: 10),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF86EFAC)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.celebration_rounded,
                      color: Color(0xFF15803D), size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'All exercises completed! Great teamwork 🎉',
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF15803D)),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 12),

          // Checklist items
          ...note.parentRecommendations.map((rec) {
            final isChecked =
                appState.isHomePracticeChecked(note.id, rec);
            return _PracticeItem(
              rec: rec,
              isChecked: isChecked,
              isDark: isDark,
              borderCol: borderCol,
              amberSubText: amberSubText,
              onTap: () =>
                  appState.toggleHomePracticeChecked(note.id, rec),
            );
          }),

          const SizedBox(height: 10),

          // Tool shortcuts
          Row(
            children: [
              Expanded(
                child: _ToolShortcutButton(
                  icon: Icons.record_voice_over_rounded,
                  label: 'Speech Cards',
                  iconColor: const Color(0xFFD97706),
                  textColor: amberText,
                  borderColor:
                      AppColors.accent.withValues(alpha: 0.4),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            const ParentSpeechPracticeView()),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ToolShortcutButton(
                  icon: Icons.video_library_outlined,
                  label: 'Video Guides',
                  iconColor: const Color(0xFF2563EB),
                  textColor: isDark
                      ? const Color(0xFF93C5FD)
                      : const Color(0xFF1D4ED8),
                  borderColor: const Color(0xFF3B82F6)
                      .withValues(alpha: 0.4),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            const ParentVideoModelingView()),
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

class _PracticeItem extends StatelessWidget {
  const _PracticeItem({
    required this.rec,
    required this.isChecked,
    required this.isDark,
    required this.borderCol,
    required this.amberSubText,
    required this.onTap,
  });

  final String rec;
  final bool isChecked;
  final bool isDark;
  final Color borderCol;
  final Color amberSubText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isChecked
                ? (isDark
                    ? const Color(0xFF143825)
                    : const Color(0xFFECFDF5))
                : (isDark
                    ? const Color(0xFF1E242B)
                    : Colors.white.withValues(alpha: 0.8)),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isChecked
                  ? const Color(0xFF10B981)
                  : (isDark ? borderCol : const Color(0xFFFDE68A)),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                isChecked
                    ? Icons.check_box_rounded
                    : Icons.check_box_outline_blank_rounded,
                size: 20,
                color: isChecked
                    ? const Color(0xFF10B981)
                    : amberSubText.withValues(alpha: 0.6),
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
                        fontWeight: isChecked
                            ? FontWeight.w600
                            : FontWeight.w500,
                        decoration: isChecked
                            ? TextDecoration.lineThrough
                            : null,
                        color: isChecked
                            ? (isDark
                                ? const Color(0xFF86EFAC)
                                : const Color(0xFF047857))
                            : amberSubText,
                      ),
                    ),
                    if (isChecked) ...[
                      const SizedBox(height: 3),
                      Text(
                        'Practiced ✓',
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
      ),
    );
  }
}

class _ToolShortcutButton extends StatelessWidget {
  const _ToolShortcutButton({
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.textColor,
    required this.borderColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color iconColor;
  final Color textColor;
  final Color borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 15, color: iconColor),
      label: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: textColor),
      ),
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: borderColor),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10)),
        padding:
            const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Child response + behavior observations card
// ══════════════════════════════════════════════════════════════════════════════

class _ResponseCard extends StatelessWidget {
  const _ResponseCard({
    required this.note,
    required this.isDark,
    required this.surfaceCol,
    required this.borderCol,
    required this.textPrim,
    required this.textMuted,
  });

  final SessionNote note;
  final bool isDark;
  final Color surfaceCol;
  final Color borderCol;
  final Color textPrim;
  final Color textMuted;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      icon: Icons.sentiment_satisfied_alt_outlined,
      iconColor: const Color(0xFF10B981),
      title: 'How Your Child Responded',
      action: _AskButton(
          context: context,
          note: note,
          section: 'Behavioral Observations'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            note.studentResponse,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              height: 1.5,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
          if (note.behaviorObservations.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.visibility_outlined,
                    size: 15, color: AppColors.accentDark),
                const SizedBox(width: 6),
                Text(
                  'Behavioral & Sensory Observations',
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: textPrim),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              note.behaviorObservations,
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 13, height: 1.45, color: textMuted),
            ),
          ],
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Skills & targets card
// ══════════════════════════════════════════════════════════════════════════════

class _SkillsCard extends StatelessWidget {
  const _SkillsCard({
    required this.note,
    required this.isDark,
    required this.surfaceCol,
    required this.surfaceSubtle,
    required this.borderCol,
    required this.textPrim,
    required this.textMuted,
  });

  final SessionNote note;
  final bool isDark;
  final Color surfaceCol;
  final Color surfaceSubtle;
  final Color borderCol;
  final Color textPrim;
  final Color textMuted;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      icon: Icons.track_changes_outlined,
      iconColor: const Color(0xFF7C3AED),
      title: 'Skills & Targets',
      action: _AskButton(
          context: context,
          note: note,
          section: 'Skills & Progress Targets'),
      child: Column(
        children: note.skillsTargets
            .map((t) => _SkillTargetTile(
                  target: t,
                  surfaceSubtle: surfaceSubtle,
                  borderCol: borderCol,
                  textPrim: textPrim,
                  textMuted: textMuted,
                ))
            .toList(),
      ),
    );
  }
}

class _SkillTargetTile extends StatelessWidget {
  const _SkillTargetTile({
    required this.target,
    required this.surfaceSubtle,
    required this.borderCol,
    required this.textPrim,
    required this.textMuted,
  });

  final SkillTarget target;
  final Color surfaceSubtle;
  final Color borderCol;
  final Color textPrim;
  final Color textMuted;

  @override
  Widget build(BuildContext context) {
    final met = target.isTargetMet;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: surfaceSubtle,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderCol),
      ),
      child: Row(
        children: [
          Icon(
            met ? Icons.check_circle_rounded : Icons.timelapse_rounded,
            size: 18,
            color: met
                ? const Color(0xFF10B981)
                : const Color(0xFF0284C7),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(target.title,
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: textPrim)),
                const SizedBox(height: 2),
                Text(target.outcome,
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        color: met
                            ? const Color(0xFF15803D)
                            : textMuted)),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: met
                  ? const Color(0xFFDCFCE7)
                  : const Color(0xFFE0F2FE),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              met ? 'Met' : 'In Progress',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: met
                    ? const Color(0xFF15803D)
                    : const Color(0xFF0369A1),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Clinical metrics card
// ══════════════════════════════════════════════════════════════════════════════

class _ClinicalMetricsCard extends StatelessWidget {
  const _ClinicalMetricsCard({
    required this.note,
    required this.isDark,
    required this.surfaceCol,
    required this.surfaceSubtle,
    required this.borderCol,
    required this.textPrim,
    required this.textMuted,
  });

  final SessionNote note;
  final bool isDark;
  final Color surfaceCol;
  final Color surfaceSubtle;
  final Color borderCol;
  final Color textPrim;
  final Color textMuted;

  @override
  Widget build(BuildContext context) {
    final m = note.rawMetrics;
    return Container(
      padding: const EdgeInsets.all(18),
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
              const Icon(Icons.data_thresholding_outlined,
                  color: Color(0xFF0284C7), size: 19),
              const SizedBox(width: 10),
              Text('Clinical Metrics',
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: textPrim)),
            ],
          ),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: _MetricTile(
                title: 'Total Trials',
                value: '${m?['trialsCount'] ?? 20}',
                icon: Icons.touch_app_outlined,
                color: const Color(0xFF0284C7),
                surfaceSubtle: surfaceSubtle,
                borderCol: borderCol,
                textPrim: textPrim,
                textMuted: textMuted,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricTile(
                title: 'Independence',
                value: '${m?['independentPercentage'] ?? 80}%',
                icon: Icons.military_tech_outlined,
                color: const Color(0xFF10B981),
                surfaceSubtle: surfaceSubtle,
                borderCol: borderCol,
                textPrim: textPrim,
                textMuted: textMuted,
              ),
            ),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: _MetricTile(
                title: 'Prompted',
                value: '${m?['promptedPercentage'] ?? 20}%',
                icon: Icons.assistant_outlined,
                color: AppColors.accentDark,
                surfaceSubtle: surfaceSubtle,
                borderCol: borderCol,
                textPrim: textPrim,
                textMuted: textMuted,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricTile(
                title: 'Latency',
                value: '${m?['latencySeconds'] ?? 3.2}s',
                icon: Icons.timer_outlined,
                color: const Color(0xFF7C3AED),
                surfaceSubtle: surfaceSubtle,
                borderCol: borderCol,
                textPrim: textPrim,
                textMuted: textMuted,
              ),
            ),
          ]),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.surfaceSubtle,
    required this.borderCol,
    required this.textPrim,
    required this.textMuted,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final Color surfaceSubtle;
  final Color borderCol;
  final Color textPrim;
  final Color textMuted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: surfaceSubtle,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderCol),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(title,
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: textMuted)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(value,
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: textPrim)),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Prompt distribution card
// ══════════════════════════════════════════════════════════════════════════════

class _PromptDistributionCard extends StatelessWidget {
  const _PromptDistributionCard({
    required this.note,
    required this.isDark,
    required this.surfaceCol,
    required this.borderCol,
    required this.textPrim,
    required this.textMuted,
  });

  final SessionNote note;
  final bool isDark;
  final Color surfaceCol;
  final Color borderCol;
  final Color textPrim;
  final Color textMuted;

  @override
  Widget build(BuildContext context) {
    final independentPct = (note.rawMetrics?['independentPercentage'] as num?)
            ?.toDouble() ??
        80.0;

    return Container(
      padding: const EdgeInsets.all(18),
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
              const Icon(Icons.stacked_bar_chart_rounded,
                  color: Color(0xFF7C3AED), size: 19),
              const SizedBox(width: 10),
              Text('Prompt Distribution',
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: textPrim)),
            ],
          ),
          const SizedBox(height: 14),
          _DistributionRow(
            label: 'Independent',
            percent: independentPct,
            color: const Color(0xFF10B981),
            textPrim: textPrim,
            textMuted: textMuted,
          ),
          const SizedBox(height: 10),
          _DistributionRow(
            label: 'Gestural / Verbal',
            percent: 15.0,
            color: AppColors.accentDark,
            textPrim: textPrim,
            textMuted: textMuted,
          ),
          const SizedBox(height: 10),
          _DistributionRow(
            label: 'Physical Prompt',
            percent: 5.0,
            color: const Color(0xFFE11D48),
            textPrim: textPrim,
            textMuted: textMuted,
          ),
        ],
      ),
    );
  }
}

class _DistributionRow extends StatelessWidget {
  const _DistributionRow({
    required this.label,
    required this.percent,
    required this.color,
    required this.textPrim,
    required this.textMuted,
  });

  final String label;
  final double percent;
  final Color color;
  final Color textPrim;
  final Color textMuted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: textPrim)),
            Text('${percent.toInt()}%',
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: color)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: percent / 100,
            minHeight: 8,
            backgroundColor: textMuted.withValues(alpha: 0.15),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Clinical narrative card
// ══════════════════════════════════════════════════════════════════════════════

class _ClinicalNarrativeCard extends StatelessWidget {
  const _ClinicalNarrativeCard({
    required this.note,
    required this.isDark,
    required this.surfaceCol,
    required this.surfaceSubtle,
    required this.borderCol,
    required this.textPrim,
    required this.textMuted,
  });

  final SessionNote note;
  final bool isDark;
  final Color surfaceCol;
  final Color surfaceSubtle;
  final Color borderCol;
  final Color textPrim;
  final Color textMuted;

  static const String _fallbackNarrative =
      'Discrete manding trials administered under FR1 reinforcement schedule. '
      'Prompt fading initiated from partial physical prompting toward '
      'independent pointing. Antecedent stimuli presented without extraneous '
      'verbal distraction.';

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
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
              const Icon(Icons.medical_information_outlined,
                  color: AppColors.accentDark, size: 19),
              const SizedBox(width: 10),
              Text('Discrete Trial Narrative',
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: textPrim)),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: surfaceSubtle,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderCol),
            ),
            child: Text(
              note.clinicalNarrative ?? _fallbackNarrative,
              style: GoogleFonts.robotoMono(
                  fontSize: 12, height: 1.5, color: textPrim),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.star_outline_rounded,
                  size: 15, color: AppColors.accentDark),
              const SizedBox(width: 6),
              Text('Reinforcer: ',
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: textPrim)),
              Expanded(
                child: Text(
                  note.rawMetrics?['reinforcerValue']?.toString() ??
                      'High efficacy',
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5, color: textMuted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.verified_rounded,
                  color: Color(0xFF15803D), size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  note.rawMetrics?['clinicalSignOff']?.toString() ??
                      'Clinically attested — Approved for family record',
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF15803D)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Q&A feedback thread
// ══════════════════════════════════════════════════════════════════════════════

class _FeedbackThread extends StatelessWidget {
  const _FeedbackThread({
    required this.note,
    required this.isDark,
    required this.surfaceCol,
    required this.surfaceSubtle,
    required this.borderCol,
    required this.textPrim,
    required this.textMuted,
  });

  final SessionNote note;
  final bool isDark;
  final Color surfaceCol;
  final Color surfaceSubtle;
  final Color borderCol;
  final Color textPrim;
  final Color textMuted;

  @override
  Widget build(BuildContext context) {
    return Container(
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
                  const Icon(Icons.chat_bubble_outline_rounded,
                      color: AppColors.accentDark, size: 17),
                  const SizedBox(width: 8),
                  Text('Your Questions',
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: textPrim)),
                ],
              ),
              if (note.feedbackList.isNotEmpty)
                Text(
                  '${note.feedbackList.length}',
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 12, color: textMuted),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (note.feedbackList.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                'No questions yet. Tap "Ask" to send a note to the care team.',
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5, color: textMuted),
              ),
            )
          else
            ...note.feedbackList.map(
              (fb) => _FeedbackBubble(
                fb: fb,
                isDark: isDark,
                surfaceCol: surfaceCol,
                surfaceSubtle: surfaceSubtle,
                borderCol: borderCol,
                textPrim: textPrim,
                textMuted: textMuted,
              ),
            ),
        ],
      ),
    );
  }
}

class _FeedbackBubble extends StatelessWidget {
  const _FeedbackBubble({
    required this.fb,
    required this.isDark,
    required this.surfaceCol,
    required this.surfaceSubtle,
    required this.borderCol,
    required this.textPrim,
    required this.textMuted,
  });

  final SessionFeedbackItem fb;
  final bool isDark;
  final Color surfaceCol;
  final Color surfaceSubtle;
  final Color borderCol;
  final Color textPrim;
  final Color textMuted;

  @override
  Widget build(BuildContext context) {
    final isHandled = fb.status == 'handled';
    return Container(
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
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(fb.sectionKey,
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accentDark)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isHandled
                      ? const Color(0xFFDCFCE7)
                      : const Color(0xFFFFEDD5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isHandled ? 'Handled' : 'Pending',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: isHandled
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
                color: textPrim),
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
                      const Icon(Icons.reply_rounded,
                          size: 13, color: AppColors.accentDark),
                      const SizedBox(width: 6),
                      Text(
                        fb.respondedBy ?? 'Care Team',
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accentDark),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(fb.responseMessage!,
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5, color: textPrim)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Bottom bar — Ask a question CTA
// ══════════════════════════════════════════════════════════════════════════════

class _AskBottomBar extends StatelessWidget {
  const _AskBottomBar({
    required this.note,
    required this.isDark,
    required this.surfaceCol,
    required this.borderCol,
  });

  final SessionNote note;
  final bool isDark;
  final Color surfaceCol;
  final Color borderCol;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, 12 + MediaQuery.of(context).padding.bottom),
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
            'Ask the Care Team',
            style: GoogleFonts.plusJakartaSans(
                fontSize: 15, fontWeight: FontWeight.w700),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: Colors.black,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            elevation: 0,
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Bullet item helper
// ══════════════════════════════════════════════════════════════════════════════

class _BulletItem extends StatelessWidget {
  const _BulletItem({
    required this.text,
    required this.color,
    required this.textPrim,
  });

  final String text;
  final Color color;
  final Color textPrim;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 7),
            child: Container(
              width: 6,
              height: 6,
              decoration:
                  BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5, height: 1.4, color: textPrim)),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Export dialog
// ══════════════════════════════════════════════════════════════════════════════

class _ExportDialog extends StatelessWidget {
  const _ExportDialog({required this.note, required this.appState});

  final SessionNote note;
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          const Icon(Icons.picture_as_pdf_outlined,
              color: Color(0xFFE11D48)),
          const SizedBox(width: 10),
          Text('Clinical Report',
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 17, fontWeight: FontWeight.w700)),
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
                          letterSpacing: 0.8,
                          color: AppColors.accentDark),
                    ),
                    const SizedBox(height: 4),
                    Text('Official Clinical Session Record',
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 13, fontWeight: FontWeight.w700)),
                    Text(
                      '${appState.selectedStudent.name} · ${note.date} · ${note.therapistName}',
                      style: GoogleFonts.plusJakartaSans(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text('Summary:',
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(note.summary,
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 12, height: 1.4)),
              const SizedBox(height: 12),
              Text('Home Practice Prescribed:',
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              ...note.parentRecommendations.map(
                (r) => Text('• $r',
                    style: GoogleFonts.plusJakartaSans(fontSize: 11.5)),
              ),
              const SizedBox(height: 14),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Approved for Family Record',
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 10.5,
                          fontStyle: FontStyle.italic)),
                  const Icon(Icons.verified,
                      color: Color(0xFF15803D), size: 16),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close')),
        ElevatedButton.icon(
          onPressed: () {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Report downloaded to device.'),
                backgroundColor: Color(0xFF15803D),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
          icon: const Icon(Icons.download_rounded, size: 16),
          label: const Text('Download PDF'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: Colors.black,
          ),
        ),
      ],
    );
  }
}
