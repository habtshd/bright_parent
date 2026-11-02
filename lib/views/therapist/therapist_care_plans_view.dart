import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';

class TherapistCarePlansView extends StatelessWidget {
  const TherapistCarePlansView({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    final goals = appState.goalsForSelectedStudent;
    final currentAward = appState.latestBadgeForSelectedStudent;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Care Plans & Progress Badges',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textPrim),
            ),
            Text(
              'Active Student: ${appState.selectedStudent.name}',
              style: TextStyle(fontSize: 11, color: textMuted),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Student Selection Strip
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: surfaceCol,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderCol),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: appState.selectedStudent.avatar.badgeColor.withAlpha(40),
                    child: Text(
                      appState.selectedStudent.avatar.code,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: appState.selectedStudent.avatar.badgeColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appState.selectedStudent.name,
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textPrim),
                        ),
                        Text(
                          '${appState.selectedStudent.programName}',
                          style: TextStyle(fontSize: 10, color: textMuted),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<Student>(
                    icon: const Icon(Icons.arrow_drop_down_circle_outlined, size: 20, color: AppColors.accentDark),
                    tooltip: 'Change active student',
                    onSelected: (student) => appState.selectStudent(student),
                    itemBuilder: (context) {
                      return appState.students.map((s) {
                        return PopupMenuItem(
                          value: s,
                          child: Text(s.name, style: const TextStyle(fontSize: 13)),
                        );
                      }).toList();
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Weekly Badge Award Section
            Text(
              'Weekly Progress Badge Award',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrim),
            ),
            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.accent.withAlpha(20),
                    surfaceCol,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.accent.withAlpha(80)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withAlpha(40),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.military_tech, color: AppColors.accentDark, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              currentAward != null
                                  ? 'Active Award: ${currentAward.badgeName}'
                                  : 'No Badge Awarded for Current Week',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: textPrim,
                              ),
                            ),
                            Text(
                              currentAward != null ? currentAward.weekStartDate : 'Oct 12 – Oct 18, 2026 Cycle',
                              style: TextStyle(fontSize: 11, color: textMuted),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () => _showAwardBadgeDialog(context, appState),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: Text(
                          currentAward != null ? 'Edit Award' : 'Award Badge',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  if (currentAward != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: surfaceCol,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: borderCol),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentAward.badgeDescription,
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: textPrim),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.format_quote, size: 14, color: AppColors.accentDark),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  '"${currentAward.therapistNote}"',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontStyle: FontStyle.italic,
                                    color: textMuted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Active Care Plan Objectives
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Care Plan Objectives (${goals.length})',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrim),
                ),
                Text(
                  'Cycle 3 Goals',
                  style: TextStyle(fontSize: 11, color: textMuted),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (goals.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text('No active care plan goals found for this child.', style: TextStyle(color: textMuted)),
                ),
              )
            else
              ...goals.map((goal) {
                return _buildGoalCard(context, goal, surfaceCol, borderCol, textPrim, textMuted, appState);
              }),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalCard(
    BuildContext context,
    CarePlanGoal goal,
    Color surfaceCol,
    Color borderCol,
    Color textPrim,
    Color textMuted,
    AppState appState,
  ) {
    final progressFraction = (goal.currentScore / 100.0).clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceCol,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderCol),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.accent.withAlpha(25),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  goal.domain.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.accentDark,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: goal.state.color.withAlpha(25),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  goal.state.label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: goal.state.color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            goal.title,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrim),
          ),
          const SizedBox(height: 4),
          Text(
            goal.description,
            style: TextStyle(fontSize: 11, color: textMuted, height: 1.3),
          ),
          const SizedBox(height: 12),
          // Progress bar
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progressFraction,
                    backgroundColor: Colors.grey.withAlpha(30),
                    valueColor: AlwaysStoppedAnimation<Color>(goal.state.color),
                    minHeight: 6,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${goal.currentScore.toInt()}%',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textPrim),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Target Criteria: ${goal.targetCriteria}',
            style: TextStyle(fontSize: 10, fontStyle: FontStyle.italic, color: textMuted),
          ),
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 8),
          // Status Quick Selector
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Update State:', style: TextStyle(fontSize: 10, color: textMuted)),
              Row(
                children: GoalProgressState.values.map((state) {
                  final isCurrent = goal.state == state;
                  return Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: InkWell(
                      onTap: () {
                        appState.updateGoalProgress(goal.id, state, goal.currentScore);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: isCurrent ? state.color : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: state.color.withAlpha(100)),
                        ),
                        child: Text(
                          state.label.split(' ').first,
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: isCurrent ? Colors.white : state.color,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAwardBadgeDialog(BuildContext context, AppState appState) {
    String selectedBadgeKey = appState.badgeDefinitions.first.key;
    final noteController = TextEditingController(
      text: 'Great effort and spontaneous verbal requests during today’s session!',
    );

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Award Weekly Progress Badge', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              content: SizedBox(
                width: 360,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Select Badge Category:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ...appState.badgeDefinitions.map((b) {
                      final isSelected = b.key == selectedBadgeKey;
                      return RadioListTile<String>(
                        value: b.key,
                        groupValue: selectedBadgeKey,
                        onChanged: (val) {
                          if (val != null) setDialogState(() => selectedBadgeKey = val);
                        },
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(b.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                        subtitle: Text(b.description, style: const TextStyle(fontSize: 11)),
                      );
                    }),
                    const SizedBox(height: 12),
                    const Text('Encouraging Therapist Quote to Family:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: noteController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        hintText: 'Add an encouraging note for the parents...',
                        hintStyle: const TextStyle(fontSize: 11),
                      ),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final badgeDef = appState.badgeDefinitions.firstWhere((b) => b.key == selectedBadgeKey);
                    final newAward = StudentBadgeAward(
                      id: 'award_${DateTime.now().millisecondsSinceEpoch}',
                      studentId: appState.selectedStudent.id,
                      badgeKey: badgeDef.key,
                      badgeName: badgeDef.name,
                      badgeDescription: badgeDef.description,
                      therapistNote: noteController.text.trim(),
                      awardedDate: 'Today',
                      weekStartDate: 'Oct 12, 2026',
                      weekEndDate: 'Oct 18, 2026',
                      therapistName: 'Dr. Sarah Mitchell',
                      isCelebrated: true,
                    );
                    appState.awardWeeklyBadge(newAward);
                    Navigator.pop(dialogContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Awarded ${badgeDef.name} to ${appState.selectedStudent.name}!')),
                    );
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: Colors.black),
                  child: const Text('Confirm Award', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
