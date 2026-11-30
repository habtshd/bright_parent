import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../providers/app_state.dart';
import 'parent/child_journey_view.dart';
import 'parent/parent_home_view.dart';
import 'parent/parent_messages_view.dart';
import 'parent/parent_more_hub_view.dart';
import 'parent/session_notes_view.dart';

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
      const ChildJourneyView(),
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
    final borderCol = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : AppColors.lightBorder;
    final inactiveCol = isDark ? AppColors.darkTextSecondary : AppColors.lightTextMuted;
    final pillColor = isDark ? AppColors.brandYellow : AppColors.lightAccent;
    final pillInk = Colors.black;

    final navItems = [
      {
        'label': appState.translate('Home', 'መነሻ'),
        'icon': Icons.home_outlined,
        'activeIcon': Icons.home_rounded,
      },
      {
        'label': appState.translate('Child', 'ልጅ'),
        'icon': Icons.favorite_border_rounded,
        'activeIcon': Icons.favorite_rounded,
      },
      {
        'label': appState.translate('Reports', 'ሪፖርቶች'),
        'icon': Icons.description_outlined,
        'activeIcon': Icons.description_rounded,
      },
      {
        'label': appState.translate('Messages', 'መልእክቶች'),
        'icon': Icons.chat_bubble_outline_rounded,
        'activeIcon': Icons.chat_bubble_rounded,
      },
      {
        'label': appState.translate('More', 'ተጨማሪ'),
        'icon': Icons.more_horiz_rounded,
        'activeIcon': Icons.more_horiz_rounded,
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
          border: Border(top: BorderSide(color: borderCol, width: 1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.55 : 0.08),
              blurRadius: 24,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        padding: EdgeInsets.fromLTRB(
          10,
          8,
          10,
          math.max(MediaQuery.of(context).padding.bottom, 10.0),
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
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: InkWell(
                    onTap: () {
                      setState(() => _currentIndex = index);
                    },
                    borderRadius: BorderRadius.circular(16),
                    splashColor: pillColor.withValues(alpha: 0.15),
                    highlightColor: Colors.transparent,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                      decoration: BoxDecoration(
                        color: isActive ? pillColor : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: isActive
                            ? [
                                BoxShadow(
                                  color: pillColor.withValues(alpha: 0.28),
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
                            (isActive ? item['activeIcon'] : item['icon']) as IconData,
                            size: 19,
                            color: isActive ? pillInk : inactiveCol,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item['label'] as String,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10.5,
                              fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                              color: isActive ? pillInk : inactiveCol,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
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
