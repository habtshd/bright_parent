import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../../widgets/common_widgets.dart';
import '../avatar_picker_dialog.dart';
import '../welcome/parent_slideshow_view.dart';

class ParentHomeView extends StatelessWidget {
  const ParentHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final surfaceSubtle = isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    final child = appState.selectedStudent;
    final breakdown = child.therapyBreakdown;

    // Distinct Colors for the 4 Therapy Categories
    const colorSpeech = AppColors.accent; // 🟡 Warm Amber
    const colorBehavioral = Color(0xFF0284C7); // 🔵 Sky Blue
    const colorAcademic = Color(0xFF7C3AED); // 🟣 Indigo / Purple
    const colorMaintenance = Color(0xFF10B981); // 🟢 Emerald Green

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            GestureDetector(
              onTap: () => AvatarPickerDialog.show(context, child),
              child: AvatarBadge(avatar: child.avatar, size: 40),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    child.name,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${child.therapistName} • ${child.programName}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: textMuted,
                      fontWeight: FontWeight.w400,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          // Language Switcher Badge Button
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: OutlinedButton(
              onPressed: () {
                final nextLang = appState.language == AppLanguage.english
                    ? AppLanguage.amharic
                    : AppLanguage.english;
                appState.setLanguage(nextLang);
              },
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                side: BorderSide(color: borderCol, width: 1),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                appState.language == AppLanguage.english ? 'አማ' : 'EN',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.accentDark,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              color: textMuted,
            ),
            tooltip: 'Toggle Theme',
            onPressed: () => appState.toggleTheme(),
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'About Brightside',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ParentSlideshowView()),
              );
            },
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          // ==========================================
          // SECTION 1: 4-CATEGORY THERAPY CHARTS
          // ==========================================
          CleanSectionHeader(
            title: appState.t('therapy_breakdown'),
            subtitle: appState.t('therapy_breakdown_sub'),
          ),
          const SizedBox(height: 12),

          // Grouped Color-Coded Bar Chart Card
          Container(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
            decoration: BoxDecoration(
              color: surfaceCol,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: borderCol, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Chart Title & Max Indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Score by Therapy Domain',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: textMuted,
                      ),
                    ),
                    Text(
                      'Scale: 0 - 100',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Bar Chart Visualizing the 4 Domains in Color
                SizedBox(
                  height: 170,
                  child: BarChart(
                    BarChartData(
                      maxY: 100,
                      barTouchData: BarTouchData(enabled: true),
                      titlesData: FlTitlesData(
                        show: true,
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: 25,
                            reservedSize: 28,
                            getTitlesWidget: (val, meta) => Text(
                              '${val.toInt()}',
                              style: GoogleFonts.plusJakartaSans(fontSize: 10, color: textMuted),
                            ),
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (val, meta) {
                              switch (val.toInt()) {
                                case 0:
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text('Speech', style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w700, color: colorSpeech)),
                                  );
                                case 1:
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text('Behavioral', style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w700, color: colorBehavioral)),
                                  );
                                case 2:
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text('Academic', style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w700, color: colorAcademic)),
                                  );
                                case 3:
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text('Maintenance', style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w700, color: colorMaintenance)),
                                  );
                                default:
                                  return const SizedBox.shrink();
                              }
                            },
                          ),
                        ),
                      ),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: 25,
                        getDrawingHorizontalLine: (val) => FlLine(color: borderCol, strokeWidth: 1),
                      ),
                      borderData: FlBorderData(show: false),
                      barGroups: [
                        BarChartGroupData(
                          x: 0,
                          barRods: [
                            BarChartRodData(
                              toY: breakdown.speech,
                              color: colorSpeech,
                              width: 32,
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                            ),
                          ],
                        ),
                        BarChartGroupData(
                          x: 1,
                          barRods: [
                            BarChartRodData(
                              toY: breakdown.behavioral,
                              color: colorBehavioral,
                              width: 32,
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                            ),
                          ],
                        ),
                        BarChartGroupData(
                          x: 2,
                          barRods: [
                            BarChartRodData(
                              toY: breakdown.academic,
                              color: colorAcademic,
                              width: 32,
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                            ),
                          ],
                        ),
                        BarChartGroupData(
                          x: 3,
                          barRods: [
                            BarChartRodData(
                              toY: breakdown.maintenance,
                              color: colorMaintenance,
                              width: 32,
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),
                Divider(color: borderCol, height: 1),
                const SizedBox(height: 14),

                // 4 Color Pill Breakdown Cards
                Row(
                  children: [
                    Expanded(
                      child: _CategoryPill(
                        label: 'Speech',
                        score: '${breakdown.speech.toInt()}%',
                        color: colorSpeech,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _CategoryPill(
                        label: 'Behavioral',
                        score: '${breakdown.behavioral.toInt()}%',
                        color: colorBehavioral,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _CategoryPill(
                        label: 'Academic',
                        score: '${breakdown.academic.toInt()}%',
                        color: colorAcademic,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _CategoryPill(
                        label: 'Maint.',
                        score: '${breakdown.maintenance.toInt()}%',
                        color: colorMaintenance,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // ==========================================
          // SECTION 2: CHILD MILESTONES
          // ==========================================
          CleanSectionHeader(
            title: appState.t('milestones'),
            subtitle: appState.t('milestones_sub'),
          ),
          const SizedBox(height: 12),

          ...child.milestones.map((milestone) {
            final isDone = milestone.isCompleted;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: surfaceCol,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isDone
                      ? AppColors.success.withValues(alpha: 0.4)
                      : borderCol,
                  width: 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: isDone
                          ? AppColors.success.withValues(alpha: 0.15)
                          : surfaceSubtle,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isDone ? Icons.check : Icons.hourglass_top,
                      size: 16,
                      color: isDone ? AppColors.success : textMuted,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                milestone.title,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: textPrim,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: isDone
                                    ? AppColors.success.withValues(alpha: 0.15)
                                    : AppColors.accent.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                isDone ? appState.t('completed') : appState.t('in_progress'),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: isDone ? AppColors.success : AppColors.accentDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          milestone.description,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: textMuted,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          milestone.date,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isDone ? AppColors.success : textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 28),

          // ==========================================
          // SECTION 3: THERAPIST NOTES & COMMENTS
          // ==========================================
          CleanSectionHeader(
            title: appState.t('notes'),
            subtitle: appState.t('notes_sub'),
          ),
          const SizedBox(height: 12),

          if (child.notes.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: surfaceCol,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: borderCol, width: 1),
              ),
              child: Center(
                child: Text(
                  'No comments logged yet.',
                  style: GoogleFonts.plusJakartaSans(fontSize: 13, color: textMuted),
                ),
              ),
            )
          else
            ...child.notes.map((note) {
              Color tagColor = colorSpeech;
              if (note.category.toLowerCase().contains('behavioral')) {
                tagColor = colorBehavioral;
              } else if (note.category.toLowerCase().contains('academic')) {
                tagColor = colorAcademic;
              } else if (note.category.toLowerCase().contains('maint')) {
                tagColor = colorMaintenance;
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: surfaceCol,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderCol, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 12,
                              backgroundColor: tagColor.withValues(alpha: 0.2),
                              child: Text(
                                note.author[0],
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: tagColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              note.author,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: textPrim,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: tagColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            note.category,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: tagColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      note.content,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: textPrim,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      note.date,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  final String label;
  final String score;
  final Color color;

  const _CategoryPill({
    required this.label,
    required this.score,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Column(
        children: [
          Text(
            score,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
