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
  int _selectedDayIndex = 3; // 0: Mon 2, 1: Tue 3, 2: Wed 4, 3: Thu 5 (Today), 4: Fri 6, 5: Sat 7, 6: Sun 8

  final List<String> _perspectives = const ['Clinical', 'Parents'];

  final List<Map<String, dynamic>> _weekDays = const [
    {'day': 'M', 'date': 2, 'full': 'Monday, Nov 2', 'isToday': false},
    {'day': 'T', 'date': 3, 'full': 'Tuesday, Nov 3', 'isToday': false},
    {'day': 'W', 'date': 4, 'full': 'Wednesday, Nov 4', 'isToday': false},
    {'day': 'T', 'date': 5, 'full': 'Thursday, Nov 5', 'isToday': true},
    {'day': 'F', 'date': 6, 'full': 'Friday, Nov 6', 'isToday': false},
    {'day': 'S', 'date': 7, 'full': 'Saturday, Nov 7', 'isToday': false},
    {'day': 'S', 'date': 8, 'full': 'Sunday, Nov 8', 'isToday': false},
  ];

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
            const SizedBox(height: 32),

            // 5. Empty State: No sessions today (Matching screenshot exactly)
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
            const SizedBox(height: 32),

            // 6. Preview Card: "What a booked session looks like"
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
                  Text(
                    'What a booked session looks like',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: textPrim,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Inset Session Box
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: surfaceSubtle,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF1E243A)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left Accent Bar
                        Container(
                          width: 3.5,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 14),

                        // Time Column
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '10:00',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.accent,
                              ),
                            ),
                            Text(
                              'AM',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: textMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 16),

                        // Session Details Column
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ABA therapy session',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: textPrim,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '60 min · $therapistName · $childFirstName',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  color: textMuted,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF122822),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'Confirmed',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF10B981),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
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
}
