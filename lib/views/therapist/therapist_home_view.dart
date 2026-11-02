import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';

class TherapistHomeView extends StatelessWidget {
  const TherapistHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.accent.withAlpha(30),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.medical_services, color: AppColors.accentDark, size: 20),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appState.t('therapist_portal'),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textPrim,
                  ),
                ),
                Text(
                  'Dr. Sarah Mitchell, Ph.D., CCC-SLP',
                  style: TextStyle(fontSize: 11, color: textMuted),
                ),
              ],
            ),
          ],
        ),
        actions: [
          // 1-Tap Role Switcher Pill
          TextButton.icon(
            onPressed: () => appState.toggleRole(),
            style: TextButton.styleFrom(
              backgroundColor: AppColors.accent.withAlpha(25),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            icon: const Icon(Icons.swap_horiz, size: 16, color: AppColors.accentDark),
            label: Text(
              appState.t('parent_portal'),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.accentDark),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode, size: 20),
            onPressed: () => appState.toggleTheme(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Workload Metric Cards
            Text(
              appState.t('therapist_workload'),
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrim),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _buildWorkloadStatCard(
                  title: appState.t('today_sessions'),
                  count: appState.todaySessionsCount.toString(),
                  icon: Icons.calendar_today,
                  iconColor: const Color(0xFF3B82F6),
                  surfaceCol: surfaceCol,
                  borderCol: borderCol,
                  textPrim: textPrim,
                  textMuted: textMuted,
                ),
                const SizedBox(width: 8),
                _buildWorkloadStatCard(
                  title: appState.t('completed_sessions'),
                  count: appState.completedSessionsCount.toString(),
                  icon: Icons.check_circle_outline,
                  iconColor: const Color(0xFF10B981),
                  surfaceCol: surfaceCol,
                  borderCol: borderCol,
                  textPrim: textPrim,
                  textMuted: textMuted,
                ),
                const SizedBox(width: 8),
                _buildWorkloadStatCard(
                  title: appState.t('pending_reports'),
                  count: appState.pendingReportsCount.toString(),
                  icon: Icons.pending_actions,
                  iconColor: const Color(0xFFF59E0B),
                  surfaceCol: surfaceCol,
                  borderCol: borderCol,
                  textPrim: textPrim,
                  textMuted: textMuted,
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Quick Actions Speed Dial
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: surfaceCol,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderCol),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Quick Clinical Actions',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textPrim),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildQuickAction(
                        icon: Icons.checklist_rtl,
                        label: appState.t('start_prep'),
                        color: const Color(0xFF3B82F6),
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Session Preparation Checklist active in Sessions tab.')),
                          );
                        },
                      ),
                      _buildQuickAction(
                        icon: Icons.edit_note,
                        label: appState.t('rapid_builder'),
                        color: const Color(0xFF10B981),
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Rapid Note Builder opened.')),
                          );
                        },
                      ),
                      _buildQuickAction(
                        icon: Icons.military_tech_outlined,
                        label: appState.t('award_badge'),
                        color: AppColors.accentDark,
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Weekly Progress Badge decision widget opened.')),
                          );
                        },
                      ),
                      _buildQuickAction(
                        icon: Icons.event_busy_outlined,
                        label: appState.t('postpone_cancel'),
                        color: const Color(0xFFEF4444),
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Session Postpone/Cancel dialog ready.')),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Pending Reports Strip
            if (appState.pendingReportsCount > 0) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.accent.withAlpha(20),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.accent.withAlpha(70)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: AppColors.accentDark, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'You have ${appState.pendingReportsCount} session awaiting clinical documentation.',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.accentDark),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.accentDark,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Draft Now',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Today's Agenda
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Today’s Session Agenda',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrim),
                ),
                Text(
                  '${appState.sessions.length} Scheduled',
                  style: TextStyle(fontSize: 12, color: textMuted),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Session List Cards
            ...appState.sessions.map((session) {
              return _buildTherapistSessionCard(
                context: context,
                session: session,
                surfaceCol: surfaceCol,
                borderCol: borderCol,
                textPrim: textPrim,
                textMuted: textMuted,
                appState: appState,
              );
            }),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkloadStatCard({
    required String title,
    required String count,
    required IconData icon,
    required Color iconColor,
    required Color surfaceCol,
    required Color borderCol,
    required Color textPrim,
    required Color textMuted,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: surfaceCol,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderCol),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(count, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textPrim)),
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: iconColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: iconColor, size: 16),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: textMuted)),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withAlpha(25),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTherapistSessionCard({
    required BuildContext context,
    required TherapySession session,
    required Color surfaceCol,
    required Color borderCol,
    required Color textPrim,
    required Color textMuted,
    required AppState appState,
  }) {
    final isDone = session.isCompleted || session.status == 'completed';
    final isPrepared = session.preparationStatus == 'prepared';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surfaceCol,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDone ? Colors.green.withAlpha(60) : borderCol,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: isDone ? Colors.green.withAlpha(30) : AppColors.accent.withAlpha(30),
                child: Text(
                  session.studentName.substring(0, 1),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isDone ? Colors.green : AppColors.accentDark,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.studentName,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrim),
                    ),
                    Text(
                      '${session.therapyType} · ${session.studentCode}',
                      style: TextStyle(fontSize: 11, color: textMuted),
                    ),
                  ],
                ),
              ),
              // Status Pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isDone ? Colors.green.withAlpha(20) : AppColors.accent.withAlpha(25),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isDone ? 'Completed' : session.status.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isDone ? Colors.green : AppColors.accentDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.access_time, size: 14, color: textMuted),
              const SizedBox(width: 4),
              Text(session.time, style: TextStyle(fontSize: 11, color: textMuted)),
              const SizedBox(width: 14),
              Icon(Icons.room_outlined, size: 14, color: textMuted),
              const SizedBox(width: 4),
              Text(session.room, style: TextStyle(fontSize: 11, color: textMuted)),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 10),
          // Action Buttons Bar
          Row(
            children: [
              // Prep Status Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isPrepared ? Colors.blue.withAlpha(25) : Colors.grey.withAlpha(25),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    Icon(
                      isPrepared ? Icons.check_circle : Icons.radio_button_unchecked,
                      size: 12,
                      color: isPrepared ? Colors.blue : Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isPrepared ? 'Prep Ready' : 'Prep Draft',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: isPrepared ? Colors.blue : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              // Check In / Toggle Done
              TextButton(
                onPressed: () => appState.toggleSessionStatus(session.id),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  backgroundColor: isDone ? Colors.grey.withAlpha(25) : Colors.green.withAlpha(30),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text(
                  isDone ? 'Undo Complete' : 'Complete Session',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isDone ? textMuted : Colors.green,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

