import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../providers/app_state.dart';
import 'parent/parent_home_view.dart';
import 'parent/parent_messages_view.dart';
import 'parent/parent_more_hub_view.dart';
import 'parent/session_notes_view.dart';
import 'schedule/schedule_view.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      ParentHomeView(
        onNavigateToTab: (index) => setState(() => _currentIndex = index),
      ),
      const ScheduleView(),
      const SessionNotesView(),
      const ParentMessagesView(),
      const ParentMoreHubView(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final navBg = isDark ? AppColors.darkNav : AppColors.lightNav;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final inactiveCol = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    final activeCol = isDark ? AppColors.accent : AppColors.lightAccent;

    final navItems = [
      {
        'label': appState.translate('Home', 'መነሻ'),
        'icon': Icons.home_outlined,
        'activeIcon': Icons.home_outlined,
      },
      {
        'label': appState.translate('Schedule', 'መርሐግብር'),
        'icon': Icons.calendar_today_outlined,
        'activeIcon': Icons.calendar_today_outlined,
      },
      {
        'label': appState.translate('Session Notes', 'ማስታወሻ'),
        'icon': Icons.description_outlined,
        'activeIcon': Icons.description_rounded,
      },
      {
        'label': appState.translate('Messages', 'መልእክቶች'),
        'icon': Icons.chat_bubble_outline_rounded,
        'activeIcon': Icons.chat_bubble_outline_rounded,
      },
      {
        'label': appState.translate('More', 'ተጨማሪ'),
        'icon': Icons.grid_view_outlined,
        'activeIcon': Icons.grid_view_outlined,
      },
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: navBg,
          border: Border(top: BorderSide(color: borderCol, width: 1.2)),
        ),
        padding: EdgeInsets.only(
          bottom: math.max(MediaQuery.of(context).padding.bottom, 12.0),
        ),
        child: SafeArea(
          top: false,
          bottom: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(navItems.length, (index) {
              final item = navItems[index];
              final isActive = _currentIndex == index;

              return Expanded(
                child: InkWell(
                  onTap: () {
                    setState(() => _currentIndex = index);
                  },
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Active Indicator Line at the top of the tab
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 28,
                        height: 2.5,
                        decoration: BoxDecoration(
                          color: isActive ? activeCol : Colors.transparent,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Tab Icon
                      Icon(
                        (isActive ? item['activeIcon'] : item['icon']) as IconData,
                        size: 22,
                        color: isActive ? activeCol : inactiveCol,
                      ),
                      const SizedBox(height: 4),

                      // Tab Label
                      Text(
                        item['label'] as String,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10.5,
                          fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                          color: isActive ? activeCol : inactiveCol,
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
