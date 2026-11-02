import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../providers/app_state.dart';
import 'parent/parent_home_view.dart';
import 'parent/student_profile_view.dart';
import 'parent/session_notes_view.dart';
import 'schedule/schedule_view.dart';
import 'settings/settings_view.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    ParentHomeView(),
    StudentProfileView(),
    SessionNotesView(),
    ScheduleView(),
    SettingsView(),
  ];

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final navBg = isDark ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
    final borderCol = isDark ? const Color(0xFF222222) : AppColors.lightBorder;

    final navItems = [
      {'label': appState.translate('Home', 'መነሻ'), 'icon': Icons.home_filled, 'unselectedIcon': Icons.home_outlined},
      {'label': appState.translate('Child', 'ልጅ'), 'icon': Icons.favorite_rounded, 'unselectedIcon': Icons.favorite_outline_rounded},
      {'label': appState.translate('Reports', 'ሪፖርቶች'), 'icon': Icons.description_rounded, 'unselectedIcon': Icons.description_outlined},
      {'label': appState.translate('Schedule', 'መርሐግብር'), 'icon': Icons.calendar_today_rounded, 'unselectedIcon': Icons.calendar_today_outlined},
      {'label': appState.translate('More', 'ተጨማሪ'), 'icon': Icons.more_horiz_rounded, 'unselectedIcon': Icons.more_horiz_rounded},
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.only(
          left: 10,
          right: 10,
          top: 10,
          bottom: math.max(MediaQuery.of(context).padding.bottom, 22.0),
        ),
        decoration: BoxDecoration(
          color: navBg,
          border: Border(top: BorderSide(color: borderCol, width: 1.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.6 : 0.08),
              blurRadius: 24,
              offset: const Offset(0, -4),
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
                borderRadius: BorderRadius.circular(18),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: EdgeInsets.symmetric(
                    horizontal: isActive ? 14 : 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: isActive ? AppColors.accent : Colors.transparent,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: isActive
                        ? [
                            BoxShadow(
                              color: AppColors.accent.withValues(alpha: 0.28),
                              blurRadius: 12,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        (isActive ? item['icon'] : item['unselectedIcon']) as IconData,
                        size: 20,
                        color: isActive ? Colors.black : (isDark ? const Color(0xFF888888) : const Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item['label'] as String,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10.5,
                          fontWeight: isActive ? FontWeight.w800 : FontWeight.w500,
                          color: isActive ? Colors.black : (isDark ? const Color(0xFF888888) : const Color(0xFF64748B)),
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
