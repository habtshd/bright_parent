import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../models/models.dart';

class ParentBadgeCelebrationWidget extends StatelessWidget {
  final StudentBadgeAward award;

  const ParentBadgeCelebrationWidget({
    super.key,
    required this.award,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [
                  const Color(0xFF2E2412),
                  surfaceCol,
                ]
              : [
                  const Color(0xFFFEF3C7),
                  surfaceCol,
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.6), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: isDark ? 0.2 : 0.1),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.25),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.accent, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withValues(alpha: 0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(Icons.military_tech, color: AppColors.accentDark, size: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.accentDark,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'WEEKLY AWARD CELEBRATION',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          award.weekStartDate,
                          style: GoogleFonts.plusJakartaSans(fontSize: 10, color: textMuted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      award.badgeName,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: textPrim,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      award.badgeDescription,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        height: 1.35,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (award.therapistNote.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: surfaceCol,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.format_quote, size: 16, color: AppColors.accentDark),
                      const SizedBox(width: 6),
                      Text(
                        'Note from ${award.therapistName}:',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accentDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '"${award.therapistNote}"',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontStyle: FontStyle.italic,
                      height: 1.4,
                      color: textPrim,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                onPressed: () => _showAwardTrophyCabinet(context),
                icon: const Icon(Icons.emoji_events_outlined, size: 16),
                label: const Text('View Trophy Cabinet'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.accentDark,
                  textStyle: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.share_outlined, size: 18),
                tooltip: 'Share Achievement',
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Award "${award.badgeName}" ready to share with family! 🎉'),
                      backgroundColor: const Color(0xFF15803D),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAwardTrophyCabinet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
        final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
        final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

        final badges = [
          {
            'name': 'Star Communicator Badge',
            'date': 'Week of Oct 13, 2026',
            'desc': 'Demonstrated 8+ independent spontaneous manding requests without verbal prompts.',
            'therapist': 'Dr. Sarah Mitchell (Speech)',
            'icon': Icons.star_rounded,
            'color': const Color(0xFFF59E0B),
          },
          {
            'name': 'Sensory Regulation Hero',
            'date': 'Week of Oct 06, 2026',
            'desc': 'Successfully utilized deep pressure weighted blanket during emotional transition.',
            'therapist': 'Marcus Vance (OT)',
            'icon': Icons.spa_rounded,
            'color': const Color(0xFF10B981),
          },
          {
            'name': 'Focus Master Award',
            'date': 'Week of Sep 29, 2026',
            'desc': 'Maintained 14 consecutive minutes on tabletop visual sorting challenges.',
            'therapist': 'Rachel Green (ABA)',
            'icon': Icons.psychology,
            'color': const Color(0xFF0284C7),
          },
          {
            'name': 'Peer Sharing Champion',
            'date': 'Week of Sep 22, 2026',
            'desc': 'Shared preferred wooden train tracks cooperatively with therapy peer.',
            'therapist': 'Dr. Sarah Mitchell (Speech)',
            'icon': Icons.handshake,
            'color': const Color(0xFF7C3AED),
          },
        ];

        return Container(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    const Icon(Icons.emoji_events, color: AppColors.accentDark, size: 24),
                    const SizedBox(width: 10),
                    Text(
                      'Trophy Cabinet & Badges',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: textPrim,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Milestones & clinical recognitions celebrated by your care team:',
                  style: GoogleFonts.plusJakartaSans(fontSize: 12, color: textMuted),
                ),
                const SizedBox(height: 18),
                ...badges.map((b) => Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: (b['color'] as Color).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: (b['color'] as Color).withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: (b['color'] as Color).withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(b['icon'] as IconData, color: b['color'] as Color, size: 22),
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
                                        b['name'] as String,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: textPrim,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      b['date'] as String,
                                      style: GoogleFonts.plusJakartaSans(fontSize: 10, color: textMuted),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  b['desc'] as String,
                                  style: GoogleFonts.plusJakartaSans(fontSize: 12, height: 1.35, color: textPrim),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Awarded by: ${b['therapist']}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: b['color'] as Color,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        );
      },
    );
  }
}
