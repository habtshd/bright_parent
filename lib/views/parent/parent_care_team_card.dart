import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../models/models.dart';

class ParentCareTeamCard extends StatelessWidget {
  final Student student;

  const ParentCareTeamCard({
    super.key,
    required this.student,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final surfaceSubtle = isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    final reg = student.registrationInfo;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surfaceCol,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderCol, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.03),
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
                      color: const Color(0xFF3B82F6).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.people_outline, color: Color(0xFF3B82F6), size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Multidisciplinary Care Team',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: textPrim,
                        ),
                      ),
                      Text(
                        'Dedicated clinical specialists',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Active Support',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 14),

          // Primary Lead Clinician
          _buildSpecialistTile(
            title: 'Lead Speech & Language Clinician',
            name: reg.leadTherapist,
            room: reg.room,
            icon: Icons.record_voice_over_outlined,
            iconColor: AppColors.accentDark,
            surfaceSubtle: surfaceSubtle,
            borderCol: borderCol,
            textPrim: textPrim,
            textMuted: textMuted,
          ),
          const SizedBox(height: 10),

          // Supervising Director
          _buildSpecialistTile(
            title: 'Supervising Clinical Director',
            name: reg.supervisingDirector,
            room: 'Clinical Leadership Suite',
            icon: Icons.psychology_outlined,
            iconColor: const Color(0xFF8B5CF6),
            surfaceSubtle: surfaceSubtle,
            borderCol: borderCol,
            textPrim: textPrim,
            textMuted: textMuted,
          ),
          const SizedBox(height: 10),

          // Occupational / Sensory Specialist
          _buildSpecialistTile(
            title: 'Occupational & Sensory Gym Specialist',
            name: 'Marcus Vance, OTR/L',
            room: 'Sensory Gym B',
            icon: Icons.fitness_center_outlined,
            iconColor: const Color(0xFF10B981),
            surfaceSubtle: surfaceSubtle,
            borderCol: borderCol,
            textPrim: textPrim,
            textMuted: textMuted,
          ),

          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: surfaceSubtle,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(Icons.schedule, size: 14, color: textMuted),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Frequency: ${reg.weeklyFrequency}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: textPrim,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecialistTile({
    required String title,
    required String name,
    required String room,
    required IconData icon,
    required Color iconColor,
    required Color surfaceSubtle,
    required Color borderCol,
    required Color textPrim,
    required Color textMuted,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: surfaceSubtle,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderCol.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  name,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: textPrim,
                  ),
                ),
                Text(
                  room,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10.5,
                    color: textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

