import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../../widgets/mini_app_glass_card.dart';
import '../parent/session_note_detail_view.dart';

class ScheduleView extends StatefulWidget {
  const ScheduleView({super.key});

  @override
  State<ScheduleView> createState() => _ScheduleViewState();
}

class _ScheduleViewState extends State<ScheduleView> {
  late DateTime _currentMonth;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _currentMonth = DateTime(now.year, now.month, 1);
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  String _toDateKey(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  String _formatDateLabel(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgCol = isDark ? AppColors.darkBg : AppColors.lightBg;
    final accentCol = isDark ? AppColors.brandYellow : AppColors.lightAccent;
    final isAmharic = appState.language == AppLanguage.amharic;

    final selectedChild = appState.selectedStudent;
    final childFirstName = appState.hasChild
        ? selectedChild.name.trim().split(RegExp(r'\s+')).first
        : (isAmharic ? 'ልጅዎ' : 'Your Child');

    final childSessions = appState.sessions.where((s) {
      if (!appState.hasChild) return true;
      return s.studentId.isEmpty || s.studentId == selectedChild.id;
    }).toList();

    final Map<String, List<TherapySession>> sessionsByDate = {};
    for (final s in childSessions) {
      if (s.scheduledAt == null) continue;
      final key = _toDateKey(s.scheduledAt!);
      sessionsByDate.putIfAbsent(key, () => []).add(s);
    }

    final selectedKey = _toDateKey(_selectedDate);
    final daySessions = sessionsByDate[selectedKey] ?? const <TherapySession>[];

    final upcomingSession = _findUpcomingSession(childSessions);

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
                // Header + Multi-Child Selector
                _ScheduleHeader(
                  childFirstName: childFirstName,
                  selectedChild: selectedChild,
                  students: appState.students,
                  isAmharic: isAmharic,
                  canPop: Navigator.canPop(context),
                  onBack: () => Navigator.pop(context),
                  onSelectChild: (student) => appState.selectStudent(student),
                ),
                const SizedBox(height: 18),

                if (appState.isLoading && childSessions.isEmpty)
                  const _ScheduleSkeleton()
                else ...[
                  // 1. Next / Upcoming Session Banner
                  _ParentUpcomingBanner(
                    session: upcomingSession,
                    isAmharic: isAmharic,
                    formatDate: _formatDateLabel,
                    onSelectSession: (sess) {
                      if (sess.scheduledAt != null) {
                        setState(() {
                          _currentMonth = DateTime(
                            sess.scheduledAt!.year,
                            sess.scheduledAt!.month,
                            1,
                          );
                          _selectedDate = DateTime(
                            sess.scheduledAt!.year,
                            sess.scheduledAt!.month,
                            sess.scheduledAt!.day,
                          );
                        });
                      }
                      _openSessionDetailModal(context, appState, sess);
                    },
                  ),
                  const SizedBox(height: 18),

                  // 2. Monthly Calendar with Session Indicators
                  _ScheduleCalendar(
                    currentMonth: _currentMonth,
                    selectedDate: _selectedDate,
                    sessionsByDate: sessionsByDate,
                    isAmharic: isAmharic,
                    onChangeMonth: (m) => setState(() => _currentMonth = m),
                    onSelectDate: (d) => setState(() => _selectedDate = d),
                  ),
                  const SizedBox(height: 18),

                  // 3. Selected Day Agenda
                  _DayAgenda(
                    selectedDate: _selectedDate,
                    sessions: daySessions,
                    isAmharic: isAmharic,
                    onSelectSession: (sess) =>
                        _openSessionDetailModal(context, appState, sess),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  TherapySession? _findUpcomingSession(List<TherapySession> sessions) {
    if (sessions.isEmpty) return null;
    final now = DateTime.now();
    final upcoming = sessions.where((s) {
      final st = s.status.toLowerCase();
      if (st == 'cancelled' || st == 'completed') return false;
      if (s.scheduledAt == null) return true;
      return s.scheduledAt!.isAfter(now.subtract(const Duration(hours: 2)));
    }).toList();

    if (upcoming.isNotEmpty) {
      upcoming.sort((a, b) {
        if (a.scheduledAt == null || b.scheduledAt == null) return 0;
        return a.scheduledAt!.compareTo(b.scheduledAt!);
      });
      return upcoming.first;
    }

    // Fallback to most recent session if all are historical
    final sorted = [...sessions]..sort((a, b) {
        if (a.scheduledAt == null || b.scheduledAt == null) return 0;
        return b.scheduledAt!.compareTo(a.scheduledAt!);
      });
    return sorted.first;
  }

  void _openSessionDetailModal(
    BuildContext context,
    AppState appState,
    TherapySession session,
  ) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.78),
      builder: (ctx) => _SessionDetailDialog(
        session: session,
        isAmharic: appState.language == AppLanguage.amharic,
        formatDate: _formatDateLabel,
        onConfirmAttendance: () async {
          final res = await appState.confirmSession(session.id, 'CONFIRMED');
          if (ctx.mounted) {
            Navigator.pop(ctx);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  res.isSuccess
                      ? 'Attendance confirmed for ${session.therapyType}.'
                      : (res.errorMessage ?? 'Could not confirm attendance.'),
                ),
              ),
            );
          }
        },
        onViewReport: session.hasReport && session.reportId != null
            ? () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        SessionNoteDetailView(noteId: session.reportId!),
                  ),
                );
              }
            : null,
      ),
    );
  }
}

class _ScheduleHeader extends StatelessWidget {
  final String childFirstName;
  final Student selectedChild;
  final List<Student> students;
  final bool isAmharic;
  final bool canPop;
  final VoidCallback onBack;
  final ValueChanged<Student> onSelectChild;

  const _ScheduleHeader({
    required this.childFirstName,
    required this.selectedChild,
    required this.students,
    required this.isAmharic,
    required this.canPop,
    required this.onBack,
    required this.onSelectChild,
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
                  Text(
                    isAmharic ? 'የወላጅ ፖርታል' : 'PARENT PORTAL',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                      color: accentCol,
                    ),
                  ),
                  Text(
                    isAmharic ? 'የልጄ መርሐግብር' : "My Child's Schedule",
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
            if (students.length > 1)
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
                    value: selectedChild.id,
                    isDense: true,
                    dropdownColor:
                        isDark ? AppColors.darkSurface2 : AppColors.lightSurface,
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
                    onChanged: (id) {
                      if (id == null) return;
                      final match = students.firstWhere(
                        (s) => s.id == id,
                        orElse: () => selectedChild,
                      );
                      onSelectChild(match);
                    },
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          isAmharic
              ? 'ለ$childFirstName የተያዙ የቴራፒ ቀጠሮዎችን እና ሰዓቶችን ይመልከቱ።'
              : 'View scheduled therapy appointments and session times for $childFirstName.',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12.5,
            color: textSec,
          ),
        ),
      ],
    );
  }
}

class _ParentUpcomingBanner extends StatelessWidget {
  final TherapySession? session;
  final bool isAmharic;
  final String Function(DateTime) formatDate;
  final ValueChanged<TherapySession> onSelectSession;

  const _ParentUpcomingBanner({
    required this.session,
    required this.isAmharic,
    required this.formatDate,
    required this.onSelectSession,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final accentCol = isDark ? AppColors.brandYellow : AppColors.lightAccent;
    final emerald = isDark ? AppColors.success : AppColors.lightSuccess;

    if (session == null) {
      return MiniAppGlassCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(Icons.calendar_today_outlined,
                size: 24, color: accentCol.withValues(alpha: 0.7)),
            const SizedBox(height: 8),
            Text(
              isAmharic ? 'ቀጣይ ክፍለ ጊዜ የለም' : 'No upcoming sessions.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: textPrim,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              isAmharic
                  ? 'አዲስ የቴራፒ ቀጠሮ ሲያዝ እዚህ ይታያል።'
                  : 'Upcoming therapy sessions will appear here when scheduled.',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(fontSize: 11.5, color: textSec),
            ),
          ],
        ),
      );
    }

    final sess = session!;
    String relativeDay = sess.dayOfWeek;
    if (sess.scheduledAt != null) {
      final now = DateTime.now();
      final d = sess.scheduledAt!;
      if (d.year == now.year && d.month == now.month && d.day == now.day) {
        relativeDay = isAmharic ? 'ዛሬ' : 'Today';
      } else {
        final tomorrow = now.add(const Duration(days: 1));
        if (d.year == tomorrow.year &&
            d.month == tomorrow.month &&
            d.day == tomorrow.day) {
          relativeDay = isAmharic ? 'ነገ' : 'Tomorrow';
        } else {
          relativeDay = formatDate(d);
        }
      }
    }

    return MiniAppGlassCard(
      variant: GlassCardVariant.glow,
      padding: const EdgeInsets.all(18),
      onTap: () => onSelectSession(sess),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.access_time_rounded,
                      size: 14,
                      color: isDark
                          ? AppColors.brandYellow
                          : AppColors.lightAccentInk),
                  const SizedBox(width: 6),
                  Text(
                    isAmharic ? 'ቀጣይ ክፍለ ጊዜ' : 'NEXT SESSION',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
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
                  color: AppColors.brandYellow,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$relativeDay · ${sess.time}',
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sess.therapyType,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: textPrim,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(Icons.how_to_reg_outlined,
                            size: 14, color: accentCol),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            sess.therapistName,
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
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.location_on_outlined,
                          size: 13, color: accentCol),
                      const SizedBox(width: 3),
                      Text(
                        sess.room,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: textSec,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    sess.status.toUpperCase(),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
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
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isAmharic
                    ? 'የክፍለ ጊዜ ዝርዝሮች'
                    : 'Read-only Session Details',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  color: textSec,
                ),
              ),
              Row(
                children: [
                  Text(
                    isAmharic ? 'ዝርዝር ይመልከቱ' : 'View Details',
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

class _ScheduleCalendar extends StatelessWidget {
  final DateTime currentMonth;
  final DateTime selectedDate;
  final Map<String, List<TherapySession>> sessionsByDate;
  final bool isAmharic;
  final ValueChanged<DateTime> onChangeMonth;
  final ValueChanged<DateTime> onSelectDate;

  const _ScheduleCalendar({
    required this.currentMonth,
    required this.selectedDate,
    required this.sessionsByDate,
    required this.isAmharic,
    required this.onChangeMonth,
    required this.onSelectDate,
  });

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  String _key(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final accentCol = isDark ? AppColors.brandYellow : AppColors.lightAccent;

    final year = currentMonth.year;
    final month = currentMonth.month;
    final firstOfMonth = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final leadingDays = firstOfMonth.weekday - 1; // Mon=0..Sun=6
    final prevMonthDays = DateTime(year, month, 0).day;

    final cells = <({int day, DateTime date, bool inMonth})>[];
    for (int i = leadingDays - 1; i >= 0; i--) {
      final d = prevMonthDays - i;
      cells.add((day: d, date: DateTime(year, month - 1, d), inMonth: false));
    }
    for (int d = 1; d <= daysInMonth; d++) {
      cells.add((day: d, date: DateTime(year, month, d), inMonth: true));
    }
    final rem = 7 - (cells.length % 7);
    if (rem < 7) {
      for (int i = 1; i <= rem; i++) {
        cells.add((day: i, date: DateTime(year, month + 1, i), inMonth: false));
      }
    }

    final todayKey = _key(DateTime.now());
    final selectedKey = _key(selectedDate);

    return MiniAppGlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Month Navigation Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    '${_months[month - 1]} $year',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: textPrim,
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () {
                      final now = DateTime.now();
                      onChangeMonth(DateTime(now.year, now.month, 1));
                      onSelectDate(DateTime(now.year, now.month, now.day));
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.06)
                            : AppColors.lightSurface2,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.10)
                              : AppColors.lightBorder,
                        ),
                      ),
                      child: Text(
                        isAmharic ? 'ዛሬ' : 'TODAY',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: textPrim,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  _NavIconBtn(
                    icon: Icons.chevron_left_rounded,
                    onTap: () => onChangeMonth(DateTime(year, month - 1, 1)),
                  ),
                  const SizedBox(width: 6),
                  _NavIconBtn(
                    icon: Icons.chevron_right_rounded,
                    onTap: () => onChangeMonth(DateTime(year, month + 1, 1)),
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
          const SizedBox(height: 10),

          // Weekday Header
          Row(
            children: _weekdays.map((w) {
              return Expanded(
                child: Center(
                  child: Text(
                    w.toUpperCase(),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: textSec,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),

          // Calendar Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: cells.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              childAspectRatio: 1.0,
            ),
            itemBuilder: (context, index) {
              final cell = cells[index];
              final cKey = _key(cell.date);
              final isSelected = cKey == selectedKey;
              final isToday = cKey == todayKey;
              final count = sessionsByDate[cKey]?.length ?? 0;

              return InkWell(
                onTap: () => onSelectDate(cell.date),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.brandYellow
                        : isToday
                            ? (isDark
                                ? Colors.white.withValues(alpha: 0.10)
                                : AppColors.lightSurface2)
                            : (cell.inMonth
                                ? (isDark
                                    ? Colors.white.withValues(alpha: 0.04)
                                    : AppColors.lightBg)
                                : Colors.transparent),
                    borderRadius: BorderRadius.circular(14),
                    border: isToday && !isSelected
                        ? Border.all(color: accentCol.withValues(alpha: 0.6))
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${cell.day}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight:
                              isSelected || isToday ? FontWeight.w800 : FontWeight.w600,
                          color: isSelected
                              ? Colors.black
                              : (cell.inMonth
                                  ? textPrim
                                  : textSec.withValues(alpha: 0.4)),
                        ),
                      ),
                      if (count > 0) ...[
                        const SizedBox(height: 2),
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected ? Colors.black : accentCol,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _NavIconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _NavIconBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : AppColors.lightSurface2,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.10)
                : AppColors.lightBorder,
          ),
        ),
        child: Icon(
          icon,
          size: 18,
          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
        ),
      ),
    );
  }
}

class _DayAgenda extends StatelessWidget {
  final DateTime selectedDate;
  final List<TherapySession> sessions;
  final bool isAmharic;
  final ValueChanged<TherapySession> onSelectSession;

  const _DayAgenda({
    required this.selectedDate,
    required this.sessions,
    required this.isAmharic,
    required this.onSelectSession,
  });

  String _dateTitle(DateTime d) {
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final formatted =
        '${weekdays[d.weekday - 1]}, ${months[d.month - 1]} ${d.day}';
    final now = DateTime.now();
    final isToday = d.year == now.year && d.month == now.month && d.day == now.day;
    return isToday ? 'Today – $formatted' : formatted;
  }

  Color _statusColor(String status, bool isDark) {
    final s = status.toLowerCase();
    if (s == 'completed') return isDark ? AppColors.success : AppColors.lightSuccess;
    if (s == 'cancelled') return AppColors.error;
    if (s == 'rescheduled' || s == 'postponed') return AppColors.warning;
    return AppColors.info;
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
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.calendar_today_outlined,
                        size: 15, color: accentCol),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        _dateTitle(selectedDate),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: textPrim,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${sessions.length} ${sessions.length == 1 ? 'Session' : 'Sessions'}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: textSec,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (sessions.isEmpty)
          MiniAppGlassCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Icon(Icons.access_time_rounded,
                    size: 26, color: textSec.withValues(alpha: 0.7)),
                const SizedBox(height: 8),
                Text(
                  isAmharic
                      ? 'በዚህ ቀን የታቀደ ክፍለ ጊዜ የለም።'
                      : 'No sessions scheduled for this day.',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: textPrim,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isAmharic
                      ? 'ከላይ ካለው የቀን መቁጠሪያ ሌላ ቀን ይምረጡ።'
                      : 'Select another date on the calendar above to view schedule details.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(fontSize: 11.5, color: textSec),
                ),
              ],
            ),
          )
        else
          Column(
            children: sessions.map((sess) {
              final stColor = _statusColor(sess.status, isDark);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: MiniAppGlassCard(
                  padding: const EdgeInsets.all(16),
                  onTap: () => onSelectSession(sess),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.access_time_rounded,
                                  size: 14, color: accentCol),
                              const SizedBox(width: 6),
                              Text(
                                sess.time,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: isDark
                                      ? AppColors.brandYellow
                                      : AppColors.lightAccentInk,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: stColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: stColor.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Text(
                              sess.status.toUpperCase(),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                color: stColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  sess.therapyType,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: textPrim,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Student: ${sess.studentName}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    color: textSec,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : AppColors.lightSurface2,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.10)
                                    : AppColors.lightBorder,
                              ),
                            ),
                            child: Icon(Icons.arrow_forward_rounded,
                                size: 16, color: textSec),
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
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Icon(Icons.how_to_reg_outlined,
                                    size: 14, color: accentCol),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    sess.therapistName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      color: textSec,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              Icon(Icons.location_on_outlined,
                                  size: 13, color: textSec),
                              const SizedBox(width: 4),
                              Text(
                                sess.room,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  color: textSec,
                                ),
                              ),
                            ],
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

class _SessionDetailDialog extends StatelessWidget {
  final TherapySession session;
  final bool isAmharic;
  final String Function(DateTime) formatDate;
  final VoidCallback onConfirmAttendance;
  final VoidCallback? onViewReport;

  const _SessionDetailDialog({
    required this.session,
    required this.isAmharic,
    required this.formatDate,
    required this.onConfirmAttendance,
    this.onViewReport,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final accentCol = isDark ? AppColors.brandYellow : AppColors.lightAccent;
    final emerald = isDark ? AppColors.success : AppColors.lightSuccess;

    final statusLower = session.status.toLowerCase();
    final isCompleted = statusLower == 'completed';
    final isCancelled = statusLower == 'cancelled';
    final statusCol = isCompleted
        ? emerald
        : isCancelled
            ? AppColors.error
            : AppColors.info;

    final dateLabel = session.scheduledAt != null
        ? formatDate(session.scheduledAt!)
        : session.dayOfWeek;

    final tInitial = session.therapistName.trim().isNotEmpty
        ? session.therapistName.trim()[0].toUpperCase()
        : 'T';

    final needsConfirm =
        session.parentConfirmationStatus.toUpperCase() == 'PENDING' &&
            !isCompleted &&
            !isCancelled;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: MiniAppGlassCard(
          variant: GlassCardVariant.glow,
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isAmharic ? 'የክፍለ ጊዜ መረጃ' : 'SESSION INFORMATION',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                              color: isDark
                                  ? AppColors.brandYellow
                                  : AppColors.lightAccentInk,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            session.therapyType,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: textPrim,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close_rounded, color: textSec, size: 20),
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

                // Date & Time Grid
                Row(
                  children: [
                    Expanded(
                      child: MiniAppInsetBox(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'DATE',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: textSec,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.calendar_today_outlined,
                                    size: 14, color: accentCol),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    dateLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: textPrim,
                                    ),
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
                      child: MiniAppInsetBox(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'TIME',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: textSec,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.access_time_rounded,
                                    size: 14, color: AppColors.info),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    '${session.time} (${session.durationMinutes}m)',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: textPrim,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Attending Specialist Card
                MiniAppInsetBox(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: accentCol.withValues(alpha: 0.16),
                          border: Border.all(
                              color: accentCol.withValues(alpha: 0.5)),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          tInitial,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? AppColors.brandYellow
                                : AppColors.lightAccentInk,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ATTENDING SPECIALIST',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? AppColors.brandYellow
                                    : AppColors.lightAccentInk,
                              ),
                            ),
                            Text(
                              session.therapistName,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: textPrim,
                              ),
                            ),
                            Text(
                              session.therapistSpecialization,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                color: textSec,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Location & Status Grid
                Row(
                  children: [
                    Expanded(
                      child: MiniAppInsetBox(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'LOCATION',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: textSec,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.location_on_outlined,
                                    size: 14, color: accentCol),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    session.room,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: textPrim,
                                    ),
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
                      child: MiniAppInsetBox(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'STATUS',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: textSec,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.check_circle_outline_rounded,
                                    size: 14, color: statusCol),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    session.status,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: statusCol,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Report Preview or Pending Notice
                if (onViewReport != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: emerald.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: emerald.withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.description_outlined,
                                    size: 15, color: emerald),
                                const SizedBox(width: 6),
                                Text(
                                  'Verified Progress Report',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: emerald,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: emerald.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'APPROVED',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  color: emerald,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (session.reportSummary != null &&
                            session.reportSummary!.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            '"${session.reportSummary}"',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontStyle: FontStyle.italic,
                              color: textPrim.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: onViewReport,
                            icon: const Icon(Icons.arrow_forward_rounded,
                                size: 15),
                            label: const Text('View Full Report'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: emerald,
                              foregroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  MiniAppInsetBox(
                    padding: const EdgeInsets.all(12),
                    child: Center(
                      child: Text(
                        isAmharic
                            ? 'ሪፖርቱ ከክሊኒካል ግምገማ በኋላ ይታተማል።'
                            : 'Report will be published following clinical supervisor review.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          color: textSec,
                        ),
                      ),
                    ),
                  ),

                if (needsConfirm) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: onConfirmAttendance,
                      icon: const Icon(Icons.check_rounded, size: 17),
                      label: Text(
                        isAmharic ? 'መገኘትን አረጋግጥ' : 'Confirm Attendance',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandYellow,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(isAmharic ? 'ዝጋ' : 'Close'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScheduleSkeleton extends StatelessWidget {
  const _ScheduleSkeleton();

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
            borderRadius: BorderRadius.circular(24),
          ),
        );

    return Column(
      children: [
        block(130),
        const SizedBox(height: 18),
        block(290),
        const SizedBox(height: 18),
        block(160),
      ],
    );
  }
}
