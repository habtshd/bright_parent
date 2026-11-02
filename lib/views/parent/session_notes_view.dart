import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_state.dart';
import '../../widgets/common_widgets.dart';
import 'session_note_detail_view.dart';
import 'ask_question_modal.dart';

class SessionNotesView extends StatefulWidget {
  const SessionNotesView({super.key});

  @override
  State<SessionNotesView> createState() => _SessionNotesViewState();
}

class _SessionNotesViewState extends State<SessionNotesView> {
  String _searchQuery = '';
  String _selectedDiscipline = 'All';

  final List<String> _disciplines = [
    'All',
    'Speech Therapy',
    'Behavioral Therapy (ABA)',
    'Occupational Therapy',
  ];

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final surfaceSubtle = isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    if (!appState.hasChild) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            appState.t('session_notes'),
            style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w800),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
                  ),
                  child: const Icon(Icons.description_outlined, color: AppColors.accent, size: 36),
                ),
                const SizedBox(height: 18),
                Text(
                  appState.translate('No Reports Available', 'ምንም ሪፖርቶች የሉም'),
                  style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.w800, color: textPrim),
                ),
                const SizedBox(height: 8),
                Text(
                  appState.translate(
                    'Published clinical progress reports will appear here.',
                    'የተዘጋጁ የቴራፒ እድገት ሪፖርቶች እዚህ ይታያሉ።',
                  ),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(fontSize: 13, color: textMuted),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => appState.loadParentData(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.black,
                  ),
                  child: Text(
                    appState.translate('Refresh Connection', 'እንደገና አድስ'),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final child = appState.selectedStudent;

    // Filter notes for the selected child that are parent visible
    final notes = appState.approvedNotesForSelectedChild.where((note) {
      final matchesSearch = _searchQuery.isEmpty ||
          note.summary.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          note.therapistName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          note.discipline.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          note.parentRecommendations.any((r) => r.toLowerCase().contains(_searchQuery.toLowerCase()));

      final matchesDiscipline = _selectedDiscipline == 'All' ||
          note.discipline.toLowerCase().contains(_selectedDiscipline.toLowerCase().replaceAll('therapy', '').trim());

      return matchesSearch && matchesDiscipline;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              appState.t('session_notes'),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '${child.name} • Clinical & Home Practice Notes',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: textMuted,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Search & Filter Header
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
            decoration: BoxDecoration(
              color: surfaceCol,
              border: Border(bottom: BorderSide(color: borderCol)),
            ),
            child: Column(
              children: [
                // Search Input
                TextField(
                  onChanged: (val) => setState(() => _searchQuery = val),
                  style: GoogleFonts.plusJakartaSans(color: textPrim, fontSize: 13.5),
                  decoration: InputDecoration(
                    hintText: 'Search skills, exercises, therapist...',
                    hintStyle: GoogleFonts.plusJakartaSans(color: textMuted, fontSize: 13),
                    prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.accentDark),
                    filled: true,
                    fillColor: surfaceSubtle,
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: borderCol),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: borderCol),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.accentDark, width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  ),
                ),
                const SizedBox(height: 12),

                // Discipline Pills
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _disciplines.map((disc) {
                      final isSelected = _selectedDiscipline == disc;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(disc),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) setState(() => _selectedDiscipline = disc);
                          },
                          selectedColor: AppColors.accent,
                          side: BorderSide(
                            color: isSelected ? AppColors.accent : borderCol,
                            width: 1.1,
                          ),
                          labelStyle: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                            color: isSelected ? Colors.black : textMuted,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Notes List
          Expanded(
            child: notes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.notes_outlined, size: 48, color: textMuted.withValues(alpha: 0.5)),
                        const SizedBox(height: 12),
                        Text(
                          'No session notes found matching filters',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: textMuted,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    itemCount: notes.length,
                    itemBuilder: (context, index) {
                      final note = notes[index];
                      final completedCount = appState.getCompletedHomePracticeCount(
                        note.id,
                        note.parentRecommendations,
                      );
                      return Container(
                        margin: const EdgeInsets.only(bottom: 18),
                        decoration: BoxDecoration(
                          color: surfaceCol,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: borderCol, width: 1.1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SessionNoteDetailView(noteId: note.id),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(22),
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Header: Discipline + Overall Progress
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    DisciplineBadge(discipline: note.discipline),
                                    OverallProgressBadge(progress: note.overallProgress, compact: true),
                                  ],
                                ),
                                const SizedBox(height: 14),

                                // Date & Therapist Info
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 20,
                                      backgroundColor: AppColors.accent.withValues(alpha: 0.15),
                                      child: const Icon(Icons.psychology, color: AppColors.accentDark, size: 22),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            note.therapistName,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w700,
                                              color: textPrim,
                                            ),
                                          ),
                                          Text(
                                            '${note.date} • ${note.time} (${note.durationMinutes}m)',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11.5,
                                              color: textMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(Icons.chevron_right, color: AppColors.accentDark),
                                  ],
                                ),
                                const SizedBox(height: 12),

                                // Summary Excerpt
                                Text(
                                  note.summary,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    height: 1.45,
                                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                  ),
                                ),
                                const SizedBox(height: 14),

                                // Home Practice Highlight Card ⭐️
                                if (note.parentRecommendations.isNotEmpty) ...[
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? const Color(0xFF261E10)
                                          : const Color(0xFFFFFBEB),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: AppColors.accent.withValues(alpha: 0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                const Icon(Icons.star_rounded, size: 18, color: AppColors.accentDark),
                                                const SizedBox(width: 8),
                                                Text(
                                                  'Home Practice Highlight ⭐️',
                                                  style: GoogleFonts.plusJakartaSans(
                                                    fontSize: 11.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.accentDark,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            if (completedCount > 0)
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFF10B981).withValues(alpha: 0.15),
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  '$completedCount/${note.parentRecommendations.length} Practiced',
                                                  style: GoogleFonts.plusJakartaSans(
                                                    fontSize: 10.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: const Color(0xFF047857),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          note.parentRecommendations.first,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12,
                                            height: 1.35,
                                            color: isDark ? const Color(0xFFFDE68A) : const Color(0xFF92400E),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],

                                // Bottom Footer
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${note.skillsTargets.length} Skills Practiced',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: textMuted,
                                      ),
                                    ),
                                    TextButton.icon(
                                      onPressed: () => AskQuestionModal.show(context, note),
                                      icon: const Icon(Icons.chat_bubble_outline, size: 14),
                                      label: const Text('Ask Question'),
                                      style: TextButton.styleFrom(
                                        foregroundColor: AppColors.accentDark,
                                        visualDensity: VisualDensity.compact,
                                        textStyle: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
