import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../parent/session_note_detail_view.dart';

class ScheduleView extends StatefulWidget {
  const ScheduleView({super.key});

  @override
  State<ScheduleView> createState() => _ScheduleViewState();
}

class _ScheduleViewState extends State<ScheduleView> {
  String _selectedDay = 'All Week';
  final List<String> _days = ['All Week', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
  bool _filterCurrentChildOnly = true;

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final surfaceSubtle = isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    if (!appState.hasChild) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            'Weekly Schedule',
            style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w800),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
                  ),
                  child: const Icon(Icons.calendar_today_rounded, color: AppColors.accent, size: 36),
                ),
                const SizedBox(height: 18),
                Text(
                  appState.translate('No Schedule Found', 'ምንም ቀጠሮ አልተገኘም'),
                  style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.w800, color: textPrim),
                ),
                const SizedBox(height: 8),
                Text(
                  appState.translate(
                    'Upcoming clinical therapy sessions will appear here.',
                    'ቀጣይ የቴራፒ ቀጠሮዎች እዚህ ይታያሉ።',
                  ),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(fontSize: 13, color: textMuted),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => appState.loadParentData(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.black,
                  ),
                  child: Text(
                    appState.translate('Refresh', 'አድስ'),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final currentChild = appState.selectedStudent;

    final filteredSessions = appState.sessions.where((s) {
      final matchesChild = !_filterCurrentChildOnly || s.studentId == currentChild.id;
      final matchesDay = _selectedDay == 'All Week' || s.dayOfWeek.toLowerCase() == _selectedDay.toLowerCase();
      return matchesChild && matchesDay;
    }).toList();

    // Check if any postponed session exists for alert banner
    final postponedSessions = appState.sessions.where((s) =>
        s.studentId == currentChild.id &&
        (s.status == 'postponed' || s.status == 'cancelled')).toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Weekly Schedule',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '${currentChild.name} • Clinical Appointments',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: textMuted,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'Clinic Hours & Policy',
            onPressed: () => _showClinicPolicyDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Postponement / Alert Banner (if any)
          if (postponedSessions.isNotEmpty) ...[
            Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF332005) : const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.accent.withValues(alpha: 0.5),
                  width: 1.2,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.notification_important_outlined, color: AppColors.accentDark, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Schedule Update: Session Rescheduled',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accentDark,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          postponedSessions.first.postponementReason ??
                              'One of your sessions was postponed. Please check updated slot details below.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            height: 1.35,
                            color: isDark ? const Color(0xFFFDE68A) : const Color(0xFF92400E),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Filter bar: Day Selector & Sibling Toggle
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: BoxDecoration(
              color: surfaceCol,
              border: Border(bottom: BorderSide(color: borderCol, width: 1)),
            ),
            child: Column(
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _days.map((day) {
                      final isSelected = day == _selectedDay;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            day,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected ? Colors.black : textMuted,
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: AppColors.accent,
                          backgroundColor: surfaceSubtle,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: isSelected ? AppColors.accent : borderCol,
                            ),
                          ),
                          showCheckmark: false,
                          onSelected: (selected) {
                            if (selected) setState(() => _selectedDay = day);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${filteredSessions.length} session${filteredSessions.length == 1 ? '' : 's'} listed',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: textMuted,
                      ),
                    ),
                    InkWell(
                      onTap: () => setState(() => _filterCurrentChildOnly = !_filterCurrentChildOnly),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        child: Row(
                          children: [
                            Icon(
                              _filterCurrentChildOnly ? Icons.check_box : Icons.check_box_outline_blank,
                              size: 16,
                              color: AppColors.accentDark,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Only ${currentChild.name}',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: textPrim,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Sessions List
          Expanded(
            child: filteredSessions.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.event_busy_outlined, size: 48, color: textMuted.withValues(alpha: 0.5)),
                        const SizedBox(height: 12),
                        Text(
                          'No therapy sessions for $_selectedDay',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: textMuted,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(18),
                    itemCount: filteredSessions.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final session = filteredSessions[index];
                      final isPostponed = session.status == 'postponed';
                      final isCompleted = session.isCompleted || session.status == 'completed';

                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: surfaceCol,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isPostponed
                                ? const Color(0xFFF59E0B)
                                : isCompleted
                                    ? borderCol
                                    : AppColors.accent.withValues(alpha: 0.4),
                            width: isPostponed ? 1.4 : 1.1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header Row: Day & Status Badge
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: AppColors.accent.withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        session.dayOfWeek,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.accentDark,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      session.studentName,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                                _buildStatusBadge(session.status),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Session Info Row
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Time Column Box
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: (isCompleted ? textMuted : AppColors.accent).withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    children: [
                                      const Icon(Icons.schedule, size: 16, color: AppColors.accentDark),
                                      const SizedBox(height: 4),
                                      Text(
                                        session.time.split(' - ')[0],
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: textPrim,
                                        ),
                                      ),
                                      Text(
                                        session.time.contains(' - ') ? session.time.split(' - ')[1] : '',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 9.5,
                                          color: textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 14),

                                // Details Column
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        session.therapyType,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700,
                                          color: textPrim,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(Icons.person_outline, size: 14, color: AppColors.accentDark),
                                          const SizedBox(width: 4),
                                          Text(
                                            session.therapistName,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 12,
                                              color: textPrim,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Icon(Icons.room_outlined, size: 14, color: textMuted),
                                          const SizedBox(width: 4),
                                          Text(
                                            session.room,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11.5,
                                              color: textMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            // Postponement Reason Alert (if postponed)
                            if (isPostponed && session.postponementReason != null) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF261E10) : const Color(0xFFFFFBEB),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.info_outline, size: 16, color: AppColors.accentDark),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        session.postponementReason!,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11.5,
                                          color: isDark ? const Color(0xFFFDE68A) : const Color(0xFF92400E),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            const SizedBox(height: 14),
                            const Divider(height: 1),
                            const SizedBox(height: 10),

                            // Action footer
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                if (session.preparationStatus == 'prepared')
                                  Row(
                                    children: [
                                      const Icon(Icons.checklist_rtl_rounded, size: 15, color: Color(0xFF15803D)),
                                      const SizedBox(width: 5),
                                      Text(
                                        'Therapist Prepared',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF15803D),
                                        ),
                                      ),
                                    ],
                                  )
                                else
                                  const SizedBox.shrink(),
                                Row(
                                  children: [
                                    if (isCompleted || session.hasReport)
                                      ElevatedButton.icon(
                                        onPressed: () {
                                          final matchedNote = appState.sessionNotes.firstWhere(
                                            (n) => n.sessionId == session.id || n.studentId == session.studentId,
                                            orElse: () => appState.sessionNotes.first,
                                          );
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => SessionNoteDetailView(noteId: matchedNote.id),
                                            ),
                                          );
                                        },
                                        icon: const Icon(Icons.notes_outlined, size: 14),
                                        label: const Text('Read Note'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.accent,
                                          foregroundColor: Colors.white,
                                          visualDensity: VisualDensity.compact,
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                          textStyle: GoogleFonts.plusJakartaSans(fontSize: 11.5, fontWeight: FontWeight.w700),
                                        ),
                                      )
                                    else
                                      OutlinedButton.icon(
                                        onPressed: () => _showParentActionModal(context, session),
                                        icon: const Icon(Icons.edit_calendar_outlined, size: 14),
                                        label: const Text('Notify / Options'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: AppColors.accentDark,
                                          side: BorderSide(color: borderCol),
                                          visualDensity: VisualDensity.compact,
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                          textStyle: GoogleFonts.plusJakartaSans(fontSize: 11.5, fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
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

  Widget _buildStatusBadge(String status) {
    Color bg;
    Color fg;
    String label;

    switch (status.toLowerCase()) {
      case 'completed':
        bg = const Color(0xFFDCFCE7);
        fg = const Color(0xFF15803D);
        label = 'Completed';
        break;
      case 'in_progress':
        bg = const Color(0xFFDBEAFE);
        fg = const Color(0xFF1E40AF);
        label = 'In Progress';
        break;
      case 'postponed':
        bg = const Color(0xFFFEF3C7);
        fg = const Color(0xFFB45309);
        label = 'Postponed';
        break;
      case 'cancelled':
        bg = const Color(0xFFFFE4E6);
        fg = const Color(0xFFBE123C);
        label = 'Cancelled';
        break;
      default:
        bg = const Color(0xFFECFDF5);
        fg = const Color(0xFF047857);
        label = 'Scheduled';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }

  void _showParentActionModal(BuildContext context, TherapySession session) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkSurface
              : AppColors.lightSurface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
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
            Text(
              'Session Options & Notice',
              style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              '${session.therapyType} • ${session.dayOfWeek} ${session.time}',
              style: GoogleFonts.plusJakartaSans(fontSize: 12.5, color: Colors.grey),
            ),
            const SizedBox(height: 18),
            ListTile(
              leading: const Icon(Icons.timer_outlined, color: AppColors.accentDark),
              title: Text('Notify Late Arrival (10-15 mins)', style: GoogleFonts.plusJakartaSans(fontSize: 13.5, fontWeight: FontWeight.w600)),
              subtitle: Text('Alerts therapist that you are in transit', style: GoogleFonts.plusJakartaSans(fontSize: 11.5)),
              onTap: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Notice sent to therapist: Running 10-15 minutes late.'),
                    backgroundColor: Color(0xFF15803D),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.event_repeat_outlined, color: Color(0xFF0284C7)),
              title: Text('Request Reschedule', style: GoogleFonts.plusJakartaSans(fontSize: 13.5, fontWeight: FontWeight.w600)),
              subtitle: Text('Message the care coordinator to find alternative time slot', style: GoogleFonts.plusJakartaSans(fontSize: 11.5)),
              onTap: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Reschedule request sent to clinic front desk.')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.map_outlined, color: Color(0xFF7C3AED)),
              title: Text('Room Location & Center Guide', style: GoogleFonts.plusJakartaSans(fontSize: 13.5, fontWeight: FontWeight.w600)),
              subtitle: Text('Located in ${session.room}', style: GoogleFonts.plusJakartaSans(fontSize: 11.5)),
              onTap: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Directions to ${session.room} opened in campus directory.')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showClinicPolicyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Center Schedule Guidelines',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '• Arrival: Please arrive 5 minutes prior to session start.\n'
              '• Late Arrivals: Therapists hold sessions for up to 15 minutes.\n'
              '• Postponements: If the center postpones due to clinical training, make-up sessions are prioritized within 7 days.\n'
              '• Cancellations: Please give 24-hour advance notice whenever feasible.',
              style: GoogleFonts.plusJakartaSans(fontSize: 12.5, height: 1.5),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
}
