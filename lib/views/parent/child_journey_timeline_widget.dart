import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../models/models.dart';

class ChildJourneyEvent {
  final String id;
  final String date;
  final String title;
  final String description;
  final String category; // 'ENROLLMENT', 'ASSESSMENT', 'MILESTONE', 'AWARD', 'CARE_PLAN'
  final IconData icon;
  final Color color;
  final String? author;

  const ChildJourneyEvent({
    required this.id,
    required this.date,
    required this.title,
    required this.description,
    required this.category,
    required this.icon,
    required this.color,
    this.author,
  });
}

class ChildJourneyTimelineWidget extends StatefulWidget {
  final Student student;
  final StudentBadgeAward? activeAward;

  const ChildJourneyTimelineWidget({
    super.key,
    required this.student,
    this.activeAward,
  });

  @override
  State<ChildJourneyTimelineWidget> createState() => _ChildJourneyTimelineWidgetState();
}

class _ChildJourneyTimelineWidgetState extends State<ChildJourneyTimelineWidget> {
  bool _isExpanded = false;

  List<ChildJourneyEvent> _getEventsForStudent(Student student) {
    if (student.id == 'std_1') {
      return [
        const ChildJourneyEvent(
          id: 'ev_1',
          date: 'Sep 15, 2024',
          title: 'Center Enrollment & Registration',
          description: 'Official intake completed. Enrolled in Behavioral & Sensory Integration Program.',
          category: 'ENROLLMENT',
          icon: Icons.how_to_reg,
          color: Color(0xFF3B82F6),
        ),
        const ChildJourneyEvent(
          id: 'ev_2',
          date: 'Sep 22, 2024',
          title: 'Comprehensive Diagnostic Baseline',
          description: 'Multidisciplinary speech evaluation & sensory processing assessment conducted.',
          category: 'ASSESSMENT',
          icon: Icons.assignment_turned_in_outlined,
          color: Color(0xFF8B5CF6),
          author: 'Dr. Sarah Mitchell & Marcus Vance',
        ),
        const ChildJourneyEvent(
          id: 'ev_3',
          date: 'Oct 01, 2026',
          title: 'Care Plan Cycle 3 Formed',
          description: 'Focused on spontaneous verbal manding, visual schedules, and scissor dexterity.',
          category: 'CARE_PLAN',
          icon: Icons.playlist_add_check,
          color: Color(0xFF0284C7),
          author: 'Dr. Alan Richardson, BCBA-D',
        ),
        const ChildJourneyEvent(
          id: 'ev_4',
          date: 'Oct 08, 2026',
          title: 'Developmental Milestone Breakthrough 🌟',
          description: 'Independently vocalized 2-3 word requests ("more bubbles", "go outside") across 4 clinical trials.',
          category: 'MILESTONE',
          icon: Icons.military_tech,
          color: Color(0xFF10B981),
          author: 'Dr. Sarah Mitchell, CCC-SLP',
        ),
        const ChildJourneyEvent(
          id: 'ev_5',
          date: 'Oct 14, 2026',
          title: 'Weekly Award: Star Communicator 🎖️',
          description: 'Awarded for spontaneous verbal phrases without prompting. Quote: "Liam blew us away today with his spontaneous words!"',
          category: 'AWARD',
          icon: Icons.stars,
          color: AppColors.accentDark,
          author: 'Dr. Sarah Mitchell',
        ),
        const ChildJourneyEvent(
          id: 'ev_6',
          date: 'Target: Nov 15, 2026',
          title: 'Upcoming Milestone: Transition Regulation',
          description: 'Transitioning between tabletop activities and sensory gym within 60 seconds using sand timer.',
          category: 'CARE_PLAN',
          icon: Icons.flag_outlined,
          color: Color(0xFFF59E0B),
        ),
      ];
    } else {
      return [
        const ChildJourneyEvent(
          id: 'ev_m1',
          date: 'Oct 01, 2024',
          title: 'Center Enrollment',
          description: 'Enrolled in Occupational & Fine Motor Skill Program.',
          category: 'ENROLLMENT',
          icon: Icons.how_to_reg,
          color: Color(0xFF3B82F6),
        ),
        const ChildJourneyEvent(
          id: 'ev_m2',
          date: 'Oct 02, 2026',
          title: 'Milestone: Dynamic Tripod Pincer Grasp 🌟',
          description: 'Functional 3-finger tripod grip achieved with jumbo markers without thumb wrap.',
          category: 'MILESTONE',
          icon: Icons.military_tech,
          color: Color(0xFF10B981),
          author: 'Marcus Vance, OTR/L',
        ),
        const ChildJourneyEvent(
          id: 'ev_m3',
          date: 'Target: Nov 10, 2026',
          title: 'Upcoming Milestone: Two-Footed Jump',
          description: 'Landing with balanced bent knees on crash mat from 6-inch step safely.',
          category: 'CARE_PLAN',
          icon: Icons.flag_outlined,
          color: Color(0xFFF59E0B),
        ),
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    final events = _getEventsForStudent(widget.student);
    final displayedEvents = _isExpanded ? events : events.reversed.take(3).toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surfaceCol,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderCol, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.timeline, color: AppColors.accentDark, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Child Journey Timeline',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: textPrim,
                        ),
                      ),
                      Text(
                        'Developmental milestones & history',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _isExpanded = !_isExpanded;
                  });
                },
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  visualDensity: VisualDensity.compact,
                ),
                child: Text(
                  _isExpanded ? 'Collapse' : 'View All (${events.length})',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accentDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),

          // Timeline items
          ...List.generate(displayedEvents.length, (index) {
            final ev = displayedEvents[index];
            final isLast = index == displayedEvents.length - 1;

            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Timeline Node & Vertical Connector Line
                  Column(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: ev.color.withValues(alpha: 0.18),
                          shape: BoxShape.circle,
                          border: Border.all(color: ev.color, width: 1.5),
                        ),
                        child: Icon(ev.icon, size: 16, color: ev.color),
                      ),
                      if (!isLast)
                        Expanded(
                          child: Container(
                            width: 2,
                            color: borderCol,
                            margin: const EdgeInsets.symmetric(vertical: 4),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  // Content
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                ev.date,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.accentDark,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: ev.color.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  ev.category,
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    color: ev.color,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            ev.title,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: textPrim,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            ev.description,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              height: 1.35,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                          ),
                          if (ev.author != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Filed by: ${ev.author}',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontStyle: FontStyle.italic,
                                color: textMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

