import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import 'parent/parent_home_view.dart';
import 'parent/session_notes_view.dart';
import 'parent/student_progress_view.dart';
import 'parent/student_profile_view.dart';
import 'schedule/schedule_view.dart';
import 'therapist/therapist_home_view.dart';
import 'therapist/therapist_students_view.dart';
import 'therapist/therapist_reports_view.dart';
import 'therapist/therapist_care_plans_view.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _parentPages = const [
    ParentHomeView(),
    SessionNotesView(),
    StudentProgressView(),
    StudentProfileView(),
    ScheduleView(),
  ];

  final List<Widget> _therapistPages = const [
    TherapistHomeView(),
    TherapistStudentsView(),
    TherapistReportsView(),
    TherapistCarePlansView(),
    ScheduleView(),
  ];

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    final isTherapist = appState.currentRole == UserRole.therapist;
    final activePages = isTherapist ? _therapistPages : _parentPages;

    // Guard index within range when switching roles
    if (_currentIndex >= activePages.length) {
      _currentIndex = 0;
    }

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: activePages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: surfaceCol,
          border: Border(top: BorderSide(color: borderCol, width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          type: BottomNavigationBarType.fixed,
          backgroundColor: surfaceCol,
          selectedItemColor: AppColors.accentDark,
          unselectedItemColor: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          items: isTherapist
              ? [
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.dashboard_outlined),
                    activeIcon: const Icon(Icons.dashboard),
                    label: appState.t('nav_agenda'),
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.folder_shared_outlined),
                    activeIcon: const Icon(Icons.folder_shared),
                    label: appState.t('nav_students'),
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.receipt_long_outlined),
                    activeIcon: const Icon(Icons.receipt_long),
                    label: appState.t('nav_rapid_notes'),
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.military_tech_outlined),
                    activeIcon: const Icon(Icons.military_tech),
                    label: appState.t('nav_care_plans'),
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.calendar_today_outlined),
                    activeIcon: const Icon(Icons.calendar_today),
                    label: appState.t('nav_schedule'),
                  ),
                ]
              : [
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.home_outlined),
                    activeIcon: const Icon(Icons.home),
                    label: appState.t('nav_home'),
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.description_outlined),
                    activeIcon: const Icon(Icons.description),
                    label: appState.t('nav_notes'),
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.insights_outlined),
                    activeIcon: const Icon(Icons.insights),
                    label: appState.t('nav_progress'),
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.badge_outlined),
                    activeIcon: const Icon(Icons.badge),
                    label: appState.t('nav_student'),
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.calendar_today_outlined),
                    activeIcon: const Icon(Icons.calendar_today),
                    label: appState.t('nav_schedule'),
                  ),
                ],
        ),
      ),
    );
  }
}
