import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../../widgets/common_widgets.dart';
import 'session_note_detail_view.dart';

/// Discipline filter identifiers — constants to avoid magic strings.
const String _kFilterAll = 'All';
const String _kFilterSpeech = 'Speech';
const String _kFilterABA = 'ABA';
const String _kFilterOT = 'OT';

class _FilterItem {
  final String id;
  final String label;
  final IconData icon;

  const _FilterItem({
    required this.id,
    required this.label,
    required this.icon,
  });
}

const List<_FilterItem> _noteFilters = [
  _FilterItem(id: _kFilterAll, label: 'All', icon: Icons.list_alt_rounded),
  _FilterItem(id: _kFilterSpeech, label: 'Speech', icon: Icons.record_voice_over_outlined),
  _FilterItem(id: _kFilterABA, label: 'ABA', icon: Icons.psychology_alt_outlined),
  _FilterItem(id: _kFilterOT, label: 'OT', icon: Icons.accessibility_new_outlined),
];

class SessionNotesView extends StatefulWidget {
  const SessionNotesView({super.key});

  @override
  State<SessionNotesView> createState() => _SessionNotesViewState();
}

class _SessionNotesViewState extends State<SessionNotesView> {
  String _searchQuery = '';
  String _activeFilter = _kFilterAll;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matchesDiscipline(SessionNote note) {
    if (_activeFilter == _kFilterAll) return true;
    final d = note.discipline.toLowerCase();
    return switch (_activeFilter) {
      _kFilterSpeech => d.contains('speech'),
      _kFilterABA => d.contains('aba') || d.contains('behavioral'),
      _kFilterOT => d.contains('occupational') || d.contains(' ot'),
      _ => true,
    };
  }

  bool _matchesSearch(SessionNote note) {
    if (_searchQuery.isEmpty) return true;
    final q = _searchQuery.toLowerCase();
    return note.summary.toLowerCase().contains(q) ||
        note.therapistName.toLowerCase().contains(q) ||
        note.discipline.toLowerCase().contains(q) ||
        note.parentRecommendations.any((r) => r.toLowerCase().contains(q));
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _searchQuery = '');
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final surfaceSubtle =
        isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrim =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textMuted =
        isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    if (!appState.hasChild) {
      return _EmptyConnectionState(
        textPrim: textPrim,
        textMuted: textMuted,
        onRefresh: appState.loadParentData,
      );
    }

    final allNotes = appState.approvedNotesForSelectedChild;
    final filtered = allNotes
        .where((n) => _matchesDiscipline(n) && _matchesSearch(n))
        .toList();

    // Summary counts for header stats
    final improved = allNotes.where((n) => n.overallProgress == 'improved').length;
    final practiceTotal = allNotes.fold<int>(
        0, (sum, n) => sum + n.parentRecommendations.length);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: Column(
        children: [
          // Header
          _NotesHeader(
            childName: appState.selectedStudent.name,
            totalCount: allNotes.length,
            improved: improved,
            practiceTotal: practiceTotal,
            searchController: _searchController,
            searchQuery: _searchQuery,
            activeFilter: _activeFilter,
            onSearchChanged: (v) => setState(() => _searchQuery = v),
            onSearchClear: _clearSearch,
            onFilterChanged: (f) => setState(() => _activeFilter = f),
            isDark: isDark,
            surfaceCol: surfaceCol,
            surfaceSubtle: surfaceSubtle,
            borderCol: borderCol,
            textPrim: textPrim,
            textMuted: textMuted,
          ),

          // List
          Expanded(
            child: filtered.isEmpty
                ? _EmptyFilterState(
                    hasSearch: _searchQuery.isNotEmpty,
                    onClear: () {
                      _clearSearch();
                      setState(() => _activeFilter = _kFilterAll);
                    },
                    textMuted: textMuted,
                    textPrim: textPrim,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(18, 10, 18, 32),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) => _NoteCard(
                      note: filtered[index],
                      isDark: isDark,
                      surfaceCol: surfaceCol,
                      surfaceSubtle: surfaceSubtle,
                      borderCol: borderCol,
                      textPrim: textPrim,
                      textMuted: textMuted,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              SessionNoteDetailView(noteId: filtered[index].id),
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Header: stats bar + search + filter chips
// ══════════════════════════════════════════════════════════════════════════════

class _NotesHeader extends StatelessWidget {
  const _NotesHeader({
    required this.childName,
    required this.totalCount,
    required this.improved,
    required this.practiceTotal,
    required this.searchController,
    required this.searchQuery,
    required this.activeFilter,
    required this.onSearchChanged,
    required this.onSearchClear,
    required this.onFilterChanged,
    required this.isDark,
    required this.surfaceCol,
    required this.surfaceSubtle,
    required this.borderCol,
    required this.textPrim,
    required this.textMuted,
  });

  final String childName;
  final int totalCount;
  final int improved;
  final int practiceTotal;
  final TextEditingController searchController;
  final String searchQuery;
  final String activeFilter;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchClear;
  final ValueChanged<String> onFilterChanged;
  final bool isDark;
  final Color surfaceCol;
  final Color surfaceSubtle;
  final Color borderCol;
  final Color textPrim;
  final Color textMuted;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: surfaceCol,
        border: Border(bottom: BorderSide(color: borderCol)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title row
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Session Notes',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: textPrim,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        childName,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Stats strip
          if (totalCount > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Row(
                children: [
                  _StatPill(
                    label: '$totalCount',
                    sublabel: 'Reports',
                    color: AppColors.accent,
                    isDark: isDark,
                  ),
                  const SizedBox(width: 8),
                  _StatPill(
                    label: '$improved',
                    sublabel: 'Improved',
                    color: const Color(0xFF10B981),
                    isDark: isDark,
                  ),
                  const SizedBox(width: 8),
                  _StatPill(
                    label: '$practiceTotal',
                    sublabel: 'Exercises',
                    color: const Color(0xFF7C3AED),
                    isDark: isDark,
                  ),
                ],
              ),
            ),

          const SizedBox(height: 14),

          // Search input
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: searchController,
              onChanged: onSearchChanged,
              style: GoogleFonts.plusJakartaSans(
                  color: textPrim, fontSize: 13.5),
              decoration: InputDecoration(
                hintText: 'Search notes, therapist, skills…',
                hintStyle: GoogleFonts.plusJakartaSans(
                    color: textMuted, fontSize: 13),
                prefixIcon: const Icon(Icons.search_rounded,
                    size: 20, color: AppColors.accentDark),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.close_rounded,
                            size: 18, color: textMuted),
                        onPressed: onSearchClear,
                        padding: EdgeInsets.zero,
                      )
                    : null,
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
                  borderSide:
                      const BorderSide(color: AppColors.accentDark, width: 1.5),
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 11),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Discipline filter chips
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _noteFilters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final f = _noteFilters[i];
                final isActive = activeFilter == f.id;
                return _FilterChip(
                  label: f.label,
                  icon: f.icon,
                  isActive: isActive,
                  borderCol: borderCol,
                  textMuted: textMuted,
                  onTap: () => onFilterChanged(f.id),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Compact stat pill
// ══════════════════════════════════════════════════════════════════════════════

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.sublabel,
    required this.color,
    required this.isDark,
  });

  final String label;
  final String sublabel;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.15 : 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            sublabel,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Filter chip button
// ══════════════════════════════════════════════════════════════════════════════

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.borderCol,
    required this.textMuted,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isActive;
  final Color borderCol;
  final Color textMuted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isActive ? AppColors.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? AppColors.accent : borderCol,
            width: isActive ? 0 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isActive ? Colors.black : textMuted,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight:
                    isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? Colors.black : textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Individual note card
// ══════════════════════════════════════════════════════════════════════════════

class _NoteCard extends StatelessWidget {
  const _NoteCard({
    required this.note,
    required this.isDark,
    required this.surfaceCol,
    required this.surfaceSubtle,
    required this.borderCol,
    required this.textPrim,
    required this.textMuted,
    required this.onTap,
  });

  final SessionNote note;
  final bool isDark;
  final Color surfaceCol;
  final Color surfaceSubtle;
  final Color borderCol;
  final Color textPrim;
  final Color textMuted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasPractice = note.parentRecommendations.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: surfaceCol,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderCol, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: _disciplineColor(note.discipline),
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          DisciplineBadge(discipline: note.discipline),
                          OverallProgressBadge(
                              progress: note.overallProgress,
                              compact: true),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: AppColors.accent
                                .withValues(alpha: 0.15),
                            child: const Icon(Icons.psychology_alt_outlined,
                                color: AppColors.accentDark, size: 20),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  note.therapistName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: textPrim,
                                  ),
                                ),
                                Text(
                                  '${note.date} · ${note.durationMinutes} min',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    color: textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded,
                              color: AppColors.accentDark, size: 22),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        note.summary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          height: 1.45,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _MiniPill(
                            label: '${note.skillsTargets.length} skills',
                            color: surfaceSubtle,
                            borderColor: borderCol,
                            textColor: textMuted,
                          ),
                          if (hasPractice) ...[
                            const SizedBox(width: 6),
                            _MiniPill(
                              label:
                                  '${note.parentRecommendations.length} practice',
                              color: AppColors.accent
                                  .withValues(alpha: 0.12),
                              borderColor: Colors.transparent,
                              textColor: AppColors.accentDark,
                              bold: true,
                            ),
                          ],
                          const Spacer(),
                          Text(
                            'View →',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppColors.accent,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _disciplineColor(String discipline) {
    final d = discipline.toLowerCase();
    if (d.contains('speech')) return const Color(0xFF0284C7);
    if (d.contains('aba') || d.contains('behavioral')) {
      return const Color(0xFF7C3AED);
    }
    if (d.contains('occupational')) return const Color(0xFF10B981);
    return AppColors.accent;
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Mini pill label
// ══════════════════════════════════════════════════════════════════════════════

class _MiniPill extends StatelessWidget {
  const _MiniPill({
    required this.label,
    required this.color,
    required this.borderColor,
    required this.textColor,
    this.bold = false,
  });

  final String label;
  final Color color;
  final Color borderColor;
  final Color textColor;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Empty states
// ══════════════════════════════════════════════════════════════════════════════

class _EmptyConnectionState extends StatelessWidget {
  const _EmptyConnectionState({
    required this.textPrim,
    required this.textMuted,
    required this.onRefresh,
  });

  final Color textPrim;
  final Color textMuted;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Session Notes',
          style: GoogleFonts.plusJakartaSans(
              fontSize: 18, fontWeight: FontWeight.w800),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.description_outlined,
                    color: AppColors.accent, size: 36),
              ),
              const SizedBox(height: 20),
              Text(
                'No Reports Available',
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: textPrim),
              ),
              const SizedBox(height: 8),
              Text(
                'Published clinical notes will appear here.',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 13, color: textMuted),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onRefresh,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Refresh'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.black,
                  textStyle: const TextStyle(fontWeight: FontWeight.w800),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyFilterState extends StatelessWidget {
  const _EmptyFilterState({
    required this.hasSearch,
    required this.onClear,
    required this.textMuted,
    required this.textPrim,
  });

  final bool hasSearch;
  final VoidCallback onClear;
  final Color textMuted;
  final Color textPrim;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded,
                size: 44, color: textMuted.withValues(alpha: 0.5)),
            const SizedBox(height: 14),
            Text(
              'No matching notes',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: textPrim,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasSearch
                  ? 'Try different keywords or clear the filter.'
                  : 'No notes in this category yet.',
              textAlign: TextAlign.center,
              style:
                  GoogleFonts.plusJakartaSans(fontSize: 13, color: textMuted),
            ),
            if (hasSearch) ...[
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded, size: 16),
                label: const Text('Clear filters'),
                style: TextButton.styleFrom(
                    foregroundColor: AppColors.accentDark),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
