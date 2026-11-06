import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_state.dart';
import '../parent/parent_notifications_modal.dart';

class ScheduleView extends StatefulWidget {
  const ScheduleView({super.key});

  @override
  State<ScheduleView> createState() => _ScheduleViewState();
}

class _ScheduleViewState extends State<ScheduleView> {
  int _selectedPerspectiveIndex = 0; // 0: Clinical, 1: Parents
  late int _selectedDayIndex;
  late final List<Map<String, dynamic>> _weekDays;

  final List<String> _perspectives = const ['Clinical', 'Parents'];

  @override
  void initState() {
    super.initState();
    _initWeekDays();
  }

  void _initWeekDays() {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    final initials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

    _weekDays = List.generate(7, (i) {
      final date = monday.add(Duration(days: i));
      final isToday = date.year == now.year && date.month == now.month && date.day == now.day;
      final monthName = months[date.month - 1];
      return {
        'day': initials[i],
        'dayName': days[i],
        'date': date.day,
        'full': '${days[i]}, $monthName ${date.day}',
        'isToday': isToday,
      };
    });

    _selectedDayIndex = now.weekday - 1;
    if (_selectedDayIndex < 0 || _selectedDayIndex >= 7) _selectedDayIndex = 0;
  }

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
    final therapistName = child.therapistName.isNotEmpty ? child.therapistName : 'Sara';
    final childFirstName = child.name.isNotEmpty ? child.name.split(' ').first.toLowerCase() : 'habtemariam';

    final selectedDay = _weekDays[_selectedDayIndex];
    final isToday = selectedDay['isToday'] as bool;

    return Scaffold(
      backgroundColor: bgCol,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Static Top Header: [Back Arrow] Schedule ... [Action Icon]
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
                      Icons.calendar_today_rounded,
                      size: 22,
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: 14),
                  ],
                  Text(
                    'Schedule',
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
                  // 2. Perspective Toggle: Clinical | Parents
            Row(
              children: List.generate(_perspectives.length, (index) {
                final isSelected = _selectedPerspectiveIndex == index;
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: InkWell(
                    onTap: () => setState(() => _selectedPerspectiveIndex = index),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFF151928) : surfaceCol,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? AppColors.accent : borderCol,
                          width: 1.2,
                        ),
                      ),
                      child: Text(
                        _perspectives[index],
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? AppColors.accent : textMuted,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 20),

            // 3. Weekly Strip Header: [<] 2 Nov – 8 Nov   Today [>]
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left_rounded, size: 22),
                  color: textMuted,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () {
                    setState(() {
                      if (_selectedDayIndex > 0) _selectedDayIndex--;
                    });
                  },
                ),
                const SizedBox(width: 12),
                Text(
                  '2 Nov – 8 Nov',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: textPrim,
                  ),
                ),
                const Spacer(),
                InkWell(
                  onTap: () {
                    setState(() => _selectedDayIndex = 3); // Jump to Thursday 5 (Today)
                  },
                  child: Text(
                    'Today',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.accent,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.chevron_right_rounded, size: 22),
                  color: textMuted,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () {
                    setState(() {
                      if (_selectedDayIndex < _weekDays.length - 1) _selectedDayIndex++;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 7-Day Day Selector Strip (M, T, W, T, F, S, S)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(_weekDays.length, (index) {
                final dayInfo = _weekDays[index];
                final isSelected = _selectedDayIndex == index;

                return InkWell(
                  onTap: () => setState(() => _selectedDayIndex = index),
                  borderRadius: BorderRadius.circular(18),
                  child: Column(
                    children: [
                      Text(
                        dayInfo['day'] as String,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? AppColors.accent : textMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected ? AppColors.accent : Colors.transparent,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${dayInfo['date']}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14.5,
                            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                            color: isSelected ? AppColors.accentInk : textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
            const SizedBox(height: 28),

            // 4. Day Heading: "Thursday, Nov 5"  [Today]
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedDay['full'] as String,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: textPrim,
                  ),
                ),
                if (isToday)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF221F18),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF6B5825), width: 1.2),
                    ),
                    child: Text(
                      'Today',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accent,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 28),

            // 5. Real Sessions / Empty State for Selected Day
            Builder(
              builder: (context) {
                final dayName = (selectedDay['dayName'] as String? ?? '').toLowerCase();
                final daySessions = appState.sessions.where((s) {
                  final sDay = s.dayOfWeek.toLowerCase();
                  return sDay == dayName || (dayName.length >= 3 && sDay.startsWith(dayName.substring(0, 3)));
                }).toList();

                if (daySessions.isNotEmpty) {
                  return Column(
                    children: daySessions.map((session) {
                      final isConfirmed = session.status.toLowerCase() == 'confirmed';
                      final isCompleted = session.status.toLowerCase() == 'completed';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: surfaceCol,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: borderCol, width: 1.2),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Left accent indicator
                                Container(
                                  width: 4,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: isCompleted
                                        ? const Color(0xFF10B981)
                                        : isConfirmed
                                            ? AppColors.accent
                                            : const Color(0xFF38BDF8),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const SizedBox(width: 14),

                                // Time Column
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      session.time,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.accent,
                                      ),
                                    ),
                                    Text(
                                      session.room,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 16),

                                // Details
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        session.therapyType,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: textPrim,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        'With ${session.therapistName}',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12.5,
                                          color: textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),

                            // Confirmation Button or Status Pill
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (isConfirmed || isCompleted)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF122822),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3)),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.check_circle_rounded, size: 13, color: Color(0xFF10B981)),
                                        const SizedBox(width: 5),
                                        Text(
                                          isCompleted ? 'Completed' : 'Confirmed by you',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF10B981),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                else
                                  ElevatedButton(
                                    onPressed: () async {
                                      final res = await appState.confirmSession(session.id, 'confirmed');
                                      if (context.mounted && res.isSuccess) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Session attendance confirmed with clinic.'),
                                            duration: Duration(seconds: 2),
                                          ),
                                        );
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.accent,
                                      foregroundColor: AppColors.accentInk,
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.check_rounded, size: 15),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Confirm attendance',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  );
                }

                // Empty State: No sessions today
                return Column(
                  children: [
                    Center(
                      child: Column(
                        children: [
                          Container(
                            width: 76,
                            height: 76,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF242220),
                              border: Border.all(
                                color: const Color(0xFF6B5825),
                                width: 1.4,
                              ),
                            ),
                            child: const Icon(
                              Icons.calendar_today_outlined,
                              size: 34,
                              color: AppColors.accent,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'No sessions today',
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
                              'Sessions booked by $therapistName appear here when scheduled.',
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
                  ],
                );
              },
            ),
          ],
        ),
      ),
    ],
  ),
),
);
  }
}
