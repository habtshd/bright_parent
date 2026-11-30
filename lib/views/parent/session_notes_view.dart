import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../../widgets/mini_app_glass_card.dart';
import 'session_note_detail_view.dart';

class SessionNotesView extends StatefulWidget {
  const SessionNotesView({super.key});

  @override
  State<SessionNotesView> createState() => _SessionNotesViewState();
}

class _SessionNotesViewState extends State<SessionNotesView> {
  String _activeChildFilter = 'all';
  String _selectedDiscipline = 'all';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgCol = isDark ? AppColors.darkBg : AppColors.lightBg;
    final accentCol = isDark ? AppColors.brandYellow : AppColors.lightAccent;
    final isAmharic = appState.language == AppLanguage.amharic;

    final students = appState.students;
    final allNotes = appState.allApprovedNotes;

    // Filter by selected child tab
    final childScopedNotes = _activeChildFilter == 'all'
        ? allNotes
        : allNotes.where((n) => n.studentId == _activeChildFilter).toList();

    // Available disciplines
    final disciplines = <String>{};
    for (final n in childScopedNotes) {
      if (n.discipline.trim().isNotEmpty) {
        disciplines.add(n.discipline.trim());
      }
    }
    final disciplineList = disciplines.toList();
    if (_selectedDiscipline != 'all' &&
        !disciplineList.contains(_selectedDiscipline)) {
      _selectedDiscipline = 'all';
    }

    // Apply search + discipline filter
    final q = _searchQuery.trim().toLowerCase();
    final filteredNotes = childScopedNotes.where((n) {
      final studentName = _studentNameFor(students, n.studentId).toLowerCase();
      final matchesSearch = q.isEmpty ||
          n.summary.toLowerCase().contains(q) ||
          n.discipline.toLowerCase().contains(q) ||
          n.therapistName.toLowerCase().contains(q) ||
          studentName.contains(q) ||
          n.date.toLowerCase().contains(q) ||
          n.parentRecommendations.any((r) => r.toLowerCase().contains(q));

      final matchesDiscipline = _selectedDiscipline == 'all' ||
          n.discipline.toLowerCase() == _selectedDiscipline.toLowerCase();

      return matchesSearch && matchesDiscipline;
    }).toList();

    final activeChildName = _resolveActiveChildName(students, isAmharic);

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
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                // Header
                _ReportsHeader(
                  activeChildName: activeChildName,
                  isAmharic: isAmharic,
                  canPop: Navigator.canPop(context),
                  onBack: () => Navigator.pop(context),
                ),
                const SizedBox(height: 16),

                // Multi-Child Selector Chips
                if (students.length > 1) ...[
                  _ChildFilterStrip(
                    students: students,
                    activeChildId: _activeChildFilter,
                    isAmharic: isAmharic,
                    onSelect: (id) => setState(() => _activeChildFilter = id),
                  ),
                  const SizedBox(height: 14),
                ],

                // Search & Discipline Filters
                if (childScopedNotes.isNotEmpty || _searchQuery.isNotEmpty) ...[
                  _SearchField(
                    controller: _searchController,
                    searchQuery: _searchQuery,
                    isAmharic: isAmharic,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    onClear: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                  ),
                  if (disciplineList.length > 1) ...[
                    const SizedBox(height: 10),
                    _DisciplineFilterStrip(
                      disciplines: disciplineList,
                      selected: _selectedDiscipline,
                      isAmharic: isAmharic,
                      onSelect: (d) => setState(() => _selectedDiscipline = d),
                    ),
                  ],
                  const SizedBox(height: 16),
                ],

                // Content States
                if (appState.isLoading && allNotes.isEmpty)
                  const _ReportsSkeleton()
                else if (childScopedNotes.isEmpty)
                  _EmptyReportsCard(
                    activeChildName: activeChildName,
                    isAmharic: isAmharic,
                    onRefresh: () => appState.loadParentData(),
                  )
                else if (filteredNotes.isEmpty)
                  _NoMatchingReportsCard(
                    searchQuery: _searchQuery,
                    isAmharic: isAmharic,
                    onClear: () {
                      _searchController.clear();
                      setState(() {
                        _searchQuery = '';
                        _selectedDiscipline = 'all';
                      });
                    },
                  )
                else
                  Column(
                    children: filteredNotes.map((note) {
                      final studentName =
                          _studentNameFor(students, note.studentId);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _ReportSummaryCard(
                          note: note,
                          studentName: studentName,
                          isAmharic: isAmharic,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    SessionNoteDetailView(noteId: note.id),
                              ),
                            );
                          },
                        ),
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _studentNameFor(List<Student> students, String studentId) {
    final match = students.where((s) => s.id == studentId).firstOrNull;
    if (match != null && match.name.isNotEmpty) return match.name;
    if (students.isNotEmpty && students.first.name.isNotEmpty) {
      return students.first.name;
    }
    return 'Your Child';
  }

  String _resolveActiveChildName(List<Student> students, bool isAmharic) {
    if (_activeChildFilter == 'all') {
      if (students.length == 1) {
        return students.first.name.trim().split(RegExp(r'\s+')).first;
      }
      return isAmharic ? 'ሁሉም ልጆች' : 'All Children';
    }
    final match = students.where((s) => s.id == _activeChildFilter).firstOrNull;
    if (match != null) {
      return match.name.trim().split(RegExp(r'\s+')).first;
    }
    return isAmharic ? 'ልጅዎ' : 'Your Child';
  }
}

class _ReportsHeader extends StatelessWidget {
  final String activeChildName;
  final bool isAmharic;
  final bool canPop;
  final VoidCallback onBack;

  const _ReportsHeader({
    required this.activeChildName,
    required this.isAmharic,
    required this.canPop,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final accentCol = isDark ? AppColors.brandYellow : AppColors.lightAccentInk;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (canPop) ...[
              InkWell(
                onTap: onBack,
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
                  child: Icon(Icons.arrow_back_rounded, size: 18, color: textPrim),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.favorite_rounded,
                          size: 12, color: Color(0xFFFB7185)),
                      const SizedBox(width: 6),
                      Text(
                        isAmharic
                            ? 'የቤተሰብ እድገት ፖርታል'
                            : 'FAMILY PROGRESS PORTAL',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                          color: accentCol,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isAmharic ? 'የልጅዎ ሪፖርቶች' : "Your Child's Reports",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 21,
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
              ? 'ለ$activeChildName የጸደቁ የቴራፒ ማጠቃለያዎች እና የቤት ውስጥ ልምምድ መመሪያዎች።'
              : 'Approved therapy summaries, milestone achievements, and personalized home recommendations for $activeChildName.',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12.5,
            color: textSec,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}

class _ChildFilterStrip extends StatelessWidget {
  final List<Student> students;
  final String activeChildId;
  final bool isAmharic;
  final ValueChanged<String> onSelect;

  const _ChildFilterStrip({
    required this.students,
    required this.activeChildId,
    required this.isAmharic,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterPill(
            label: isAmharic ? 'ሁሉም ልጆች' : 'All Children',
            icon: Icons.groups_outlined,
            isSelected: activeChildId == 'all',
            textPrim: textPrim,
            onTap: () => onSelect('all'),
          ),
          const SizedBox(width: 8),
          ...students.map((s) {
            final first = s.name.trim().split(RegExp(r'\s+')).first;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _FilterPill(
                label: first,
                initial: first.isNotEmpty ? first[0].toUpperCase() : 'C',
                isSelected: activeChildId == s.id,
                textPrim: textPrim,
                onTap: () => onSelect(s.id),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final String? initial;
  final bool isSelected;
  final Color textPrim;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    this.icon,
    this.initial,
    required this.isSelected,
    required this.textPrim,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.brandYellow
              : (isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : AppColors.lightSurface),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected
                ? AppColors.brandYellow
                : (isDark
                    ? Colors.white.withValues(alpha: 0.12)
                    : AppColors.lightBorder),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: isSelected ? Colors.black : textPrim.withValues(alpha: 0.8),
              ),
              const SizedBox(width: 6),
            ] else if (initial != null) ...[
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? Colors.black.withValues(alpha: 0.15)
                      : AppColors.brandYellow.withValues(alpha: 0.2),
                ),
                alignment: Alignment.center,
                child: Text(
                  initial!,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: isSelected
                        ? Colors.black
                        : (isDark
                            ? AppColors.brandYellow
                            : AppColors.lightAccentInk),
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: isSelected ? Colors.black : textPrim.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final String searchQuery;
  final bool isAmharic;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _SearchField({
    required this.controller,
    required this.searchQuery,
    required this.isAmharic,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: GoogleFonts.plusJakartaSans(fontSize: 12.5, color: textPrim),
      decoration: InputDecoration(
        hintText: isAmharic
            ? 'በቴራፒስት፣ በተግባር ወይም በቤት ምክር ይፈልጉ...'
            : 'Search by therapist, activity, or home tips...',
        hintStyle: GoogleFonts.plusJakartaSans(fontSize: 12, color: textSec),
        prefixIcon: Icon(Icons.search_rounded, size: 18, color: textSec),
        suffixIcon: searchQuery.isNotEmpty
            ? IconButton(
                icon: Icon(Icons.close_rounded, size: 17, color: textSec),
                onPressed: onClear,
              )
            : null,
        filled: true,
        fillColor: isDark
            ? Colors.white.withValues(alpha: 0.05)
            : AppColors.lightSurface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.10)
                : AppColors.lightBorder,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.10)
                : AppColors.lightBorder,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.brandYellow, width: 1.4),
        ),
      ),
    );
  }
}

class _DisciplineFilterStrip extends StatelessWidget {
  final List<String> disciplines;
  final String selected;
  final bool isAmharic;
  final ValueChanged<String> onSelect;

  const _DisciplineFilterStrip({
    required this.disciplines,
    required this.selected,
    required this.isAmharic,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final options = ['all', ...disciplines];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: options.map((opt) {
          final isSel = selected == opt;
          final label = opt == 'all'
              ? (isAmharic ? 'ሁሉም ዘርፎች' : 'All Disciplines')
              : opt;
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: InkWell(
              onTap: () => onSelect(opt),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isSel
                      ? (isDark
                          ? Colors.white.withValues(alpha: 0.18)
                          : AppColors.lightSurface2)
                      : (isDark
                          ? Colors.white.withValues(alpha: 0.04)
                          : AppColors.lightSurface),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSel
                        ? (isDark
                            ? Colors.white.withValues(alpha: 0.25)
                            : AppColors.lightAccent)
                        : (isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : AppColors.lightBorder),
                  ),
                ),
                child: Text(
                  label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isSel ? textPrim : textSec,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ReportSummaryCard extends StatelessWidget {
  final SessionNote note;
  final String studentName;
  final bool isAmharic;
  final VoidCallback onTap;

  const _ReportSummaryCard({
    required this.note,
    required this.studentName,
    required this.isAmharic,
    required this.onTap,
  });

  ({String label, Color color, IconData icon}) _progressBadge(bool isDark) {
    switch (note.overallProgress.toLowerCase()) {
      case 'improved':
        return (
          label: isAmharic ? 'ጥሩ እድገት' : 'Making good progress',
          color: isDark ? AppColors.success : AppColors.lightSuccess,
          icon: Icons.trending_up_rounded,
        );
      case 'needs_attention':
        return (
          label: isAmharic ? 'ተጨማሪ ድጋፍ' : 'Needs extra support',
          color: AppColors.warning,
          icon: Icons.monitor_heart_outlined,
        );
      case 'stable':
      default:
        return (
          label: isAmharic ? 'የተረጋጋ እድገት' : 'Progress is steady',
          color: AppColors.info,
          icon: Icons.auto_awesome_rounded,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final accentCol = isDark ? AppColors.brandYellow : AppColors.lightAccent;

    final badge = _progressBadge(isDark);
    final initials = studentName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();

    return MiniAppGlassCard(
      padding: const EdgeInsets.all(18),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Date & Progress Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.calendar_today_outlined, size: 13, color: accentCol),
                  const SizedBox(width: 6),
                  Text(
                    note.date,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: isDark
                          ? AppColors.brandYellow
                          : AppColors.lightAccentInk,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badge.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: badge.color.withValues(alpha: 0.32)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(badge.icon, size: 12, color: badge.color),
                    const SizedBox(width: 5),
                    Text(
                      badge.label,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: badge.color,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Child & Therapist Banner
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accentCol.withValues(alpha: 0.16),
                  border: Border.all(color: accentCol.withValues(alpha: 0.45)),
                ),
                alignment: Alignment.center,
                child: Text(
                  initials.isNotEmpty ? initials : 'C',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: isDark ? AppColors.brandYellow : AppColors.lightAccentInk,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      studentName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: textPrim,
                      ),
                    ),
                    Text(
                      note.discipline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: textSec,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.how_to_reg_outlined, size: 12, color: accentCol),
                    const SizedBox(width: 5),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 96),
                      child: Text(
                        note.therapistName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: textPrim.withValues(alpha: 0.85),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Summary Excerpt
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.28)
                  : AppColors.lightSurface2,
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
              border: Border(
                left: BorderSide(color: accentCol, width: 2.5),
              ),
            ),
            child: Text(
              '"${note.summary}"',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: textPrim.withValues(alpha: 0.9),
                height: 1.45,
              ),
            ),
          ),

          // Home Practice Highlight Callout
          if (note.parentRecommendations.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.warning.withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.home_outlined,
                      size: 15, color: AppColors.warning),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isAmharic
                              ? 'የቤት ልምምድ መመሪያ'
                              : 'HOME PRACTICE RECOMMENDATION',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            color: AppColors.warning,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          note.parentRecommendations.first,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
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
          const SizedBox(height: 12),
          Divider(
            height: 1,
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : AppColors.lightBorder,
          ),
          const SizedBox(height: 10),

          // Footer
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_awesome_rounded,
                      size: 13, color: accentCol.withValues(alpha: 0.7)),
                  const SizedBox(width: 5),
                  Text(
                    isAmharic ? 'የተረጋገጠ ማጠቃለያ' : 'Verified Clinical Summary',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: textSec,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Text(
                    isAmharic ? 'ሪፖርቱን ይመልከቱ' : 'View Report',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: isDark
                          ? AppColors.brandYellow
                          : AppColors.lightAccentInk,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 15,
                    color:
                        isDark ? AppColors.brandYellow : AppColors.lightAccentInk,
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

class _EmptyReportsCard extends StatelessWidget {
  final String activeChildName;
  final bool isAmharic;
  final VoidCallback onRefresh;

  const _EmptyReportsCard({
    required this.activeChildName,
    required this.isAmharic,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return MiniAppGlassCard(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.brandYellow.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.brandYellow.withValues(alpha: 0.28),
              ),
            ),
            child: Icon(
              Icons.description_outlined,
              size: 28,
              color: isDark ? AppColors.brandYellow : AppColors.lightAccentInk,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            isAmharic ? 'ገና ሪፖርት የለም' : 'No reports yet',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: textPrim,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isAmharic
                ? 'የ$activeChildName የተጠናቀቁ ክፍለ ጊዜዎች ሪፖርቶች ሲጸድቁ እዚህ ይታያሉ።'
                : "Reports from $activeChildName's completed sessions will appear here once they're reviewed and published by the clinical team.",
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: textSec,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: Text(isAmharic ? 'አድስ' : 'Refresh'),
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

class _NoMatchingReportsCard extends StatelessWidget {
  final String searchQuery;
  final bool isAmharic;
  final VoidCallback onClear;

  const _NoMatchingReportsCard({
    required this.searchQuery,
    required this.isAmharic,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return MiniAppGlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(Icons.search_off_rounded, size: 28, color: textSec),
          const SizedBox(height: 10),
          Text(
            isAmharic ? 'ተዛማጅ ሪፖርት አልተገኘም' : 'No Matching Reports',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: textPrim,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            searchQuery.isNotEmpty
                ? 'No session reports matched "$searchQuery".'
                : 'No session reports matched the selected filter.',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(fontSize: 12, color: textSec),
          ),
          const SizedBox(height: 14),
          OutlinedButton(
            onPressed: onClear,
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(isAmharic ? 'ማጣሪያ አጽዳ' : 'Clear Search Filter'),
          ),
        ],
      ),
    );
  }
}

class _ReportsSkeleton extends StatelessWidget {
  const _ReportsSkeleton();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final boxCol = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);

    Widget card() => Container(
          height: 170,
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: boxCol,
            borderRadius: BorderRadius.circular(24),
          ),
        );

    return Column(children: [card(), card(), card()]);
  }
}
