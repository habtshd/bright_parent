import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';

class TherapistReportsView extends StatefulWidget {
  const TherapistReportsView({super.key});

  @override
  State<TherapistReportsView> createState() => _TherapistReportsViewState();
}

class _TherapistReportsViewState extends State<TherapistReportsView> {
  bool _isClinicalMode = true; // Dual-View mode: true = Clinical, false = Family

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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Session Notes & Reports',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textPrim),
            ),
            Text(
              'Dual-View: Clinical & Family Perspectives',
              style: TextStyle(fontSize: 11, color: textMuted),
            ),
          ],
        ),
        actions: [
          // Rapid note shortcut
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: AppColors.accentDark),
            tooltip: 'Draft Rapid Note',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Rapid Note Builder dialog ready in Phase 9.')),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Dual-View Mode Switcher Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: surfaceCol,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderCol),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _isClinicalMode = true),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: _isClinicalMode ? AppColors.accent : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.science_outlined,
                              size: 16,
                              color: _isClinicalMode ? Colors.black : textMuted,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              appState.t('clinical_view'),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: _isClinicalMode ? Colors.black : textPrim,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _isClinicalMode = false),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: !_isClinicalMode ? AppColors.accent : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.favorite_outline,
                              size: 16,
                              color: !_isClinicalMode ? Colors.black : textMuted,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              appState.t('family_view'),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: !_isClinicalMode ? Colors.black : textPrim,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),

          // Notes List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: appState.sessionNotes.length,
              itemBuilder: (context, index) {
                final note = appState.sessionNotes[index];
                final matchingStudent = appState.students.firstWhere(
                  (s) => s.id == note.studentId,
                  orElse: () => appState.selectedStudent,
                );

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: surfaceCol,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderCol),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                matchingStudent.name,
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrim),
                              ),
                              Text(
                                '${note.discipline} · ${note.date}',
                                style: TextStyle(fontSize: 11, color: textMuted),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.green.withAlpha(20),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              note.status.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // DUAL-VIEW CONTENT
                      if (_isClinicalMode) ...[
                        // Clinical Perspective View
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: borderCol.withAlpha(80)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.analytics_outlined, size: 14, color: AppColors.accentDark),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Clinical Manding Trials & Prompt Fading',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: textPrim,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                note.clinicalNarrative ??
                                    'Client engaged in structured manding trials (FR1 schedule). 8/10 trials met mastery threshold (80%).',
                                style: TextStyle(fontSize: 12, height: 1.4, color: textPrim),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Targets Checklist
                        Text(
                          'Discrete Trial Skill Targets',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: textMuted),
                        ),
                        const SizedBox(height: 6),
                        ...note.skillsTargets.map((st) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              children: [
                                Icon(
                                  st.isTargetMet ? Icons.check_circle : Icons.radio_button_unchecked,
                                  size: 14,
                                  color: st.isTargetMet ? Colors.green : Colors.grey,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    '${st.title}: ${st.outcome}',
                                    style: TextStyle(fontSize: 11, color: textPrim),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ] else ...[
                        // Family Perspective View
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withAlpha(15),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.accent.withAlpha(50)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.child_care, size: 16, color: AppColors.accentDark),
                                  SizedBox(width: 6),
                                  Text(
                                    'Session Story for Family',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.accentDark,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                note.summary,
                                style: TextStyle(fontSize: 12, height: 1.4, color: textPrim),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Practice at home
                        Text(
                          '⭐️ What You Can Practice At Home',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: textPrim),
                        ),
                        const SizedBox(height: 4),
                        ...note.parentRecommendations.map((rec) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('• ', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.accentDark)),
                                Expanded(
                                  child: Text(rec, style: TextStyle(fontSize: 11, color: textPrim)),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],

                      // Feedback counter
                      if (note.feedbackList.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.forum_outlined, size: 14, color: AppColors.accentDark),
                              const SizedBox(width: 6),
                              Text(
                                '${note.feedbackList.length} Parent Question / Note attached',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: textPrim),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
