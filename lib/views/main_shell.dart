import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../providers/app_state.dart';
import 'parent/parent_billing_view.dart';
import 'parent/parent_home_view.dart';
import 'parent/parent_messages_view.dart';
import 'parent/student_profile_view.dart';
import 'schedule/schedule_view.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    ParentHomeView(),
    ScheduleView(),
    ParentMessagesView(),
    StudentProfileView(),
    ParentBillingView(),
  ];

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final navBg = isDark ? AppColors.darkBg : const Color(0xFFFFFFFF);
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final inactiveCol = isDark ? AppColors.darkTextMuted : const Color(0xFF64748B);

    final navItems = [
      {
        'label': appState.translate('Home', 'መነሻ'),
        'icon': Icons.home_rounded,
        'unselectedIcon': Icons.home_outlined,
      },
      {
        'label': appState.translate('Schedule', 'መርሐግብር'),
        'icon': Icons.calendar_today_rounded,
        'unselectedIcon': Icons.calendar_today_outlined,
      },
      {
        'label': appState.translate('Messages', 'መልእክቶች'),
        'icon': Icons.chat_bubble_rounded,
        'unselectedIcon': Icons.chat_bubble_outline_rounded,
      },
      {
        'label': appState.translate('My child', 'ልጄ'),
        'icon': Icons.person_rounded,
        'unselectedIcon': Icons.person_outline_rounded,
      },
      {
        'label': appState.translate('More', 'ተጨማሪ'),
        'icon': Icons.menu_rounded,
        'unselectedIcon': Icons.menu_rounded,
      },
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.only(
          left: 12,
          right: 12,
          top: 10,
          bottom: math.max(MediaQuery.of(context).padding.bottom, 16.0),
        ),
        decoration: BoxDecoration(
          color: navBg,
          border: Border(top: BorderSide(color: borderCol, width: 1.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.5 : 0.08),
              blurRadius: 18,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          bottom: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(navItems.length, (index) {
              final item = navItems[index];
              final isActive = _currentIndex == index;

              return InkWell(
                onTap: () {
                  setState(() => _currentIndex = index);
                },
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        (isActive ? item['icon'] : item['unselectedIcon']) as IconData,
                        size: 22,
                        color: isActive ? AppColors.accent : inactiveCol,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item['label'] as String,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                          color: isActive ? AppColors.accent : inactiveCol,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
