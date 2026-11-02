import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import 'session_note_detail_view.dart';
import 'parent_billing_view.dart';

class ParentNotificationsModal extends StatefulWidget {
  const ParentNotificationsModal({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const ParentNotificationsModal(),
    );
  }

  @override
  State<ParentNotificationsModal> createState() => _ParentNotificationsModalState();
}

class _ParentNotificationsModalState extends State<ParentNotificationsModal> {
  String _selectedCategory = 'All';
  final List<String> _categories = ['All', 'Notes', 'Schedule', 'Awards', 'Billing'];

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final surfaceSubtle = isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    final notifications = appState.notifications.where((n) {
      if (_selectedCategory == 'All') return true;
      if (_selectedCategory == 'Notes') return n.category == 'note';
      if (_selectedCategory == 'Schedule') return n.category == 'schedule';
      if (_selectedCategory == 'Awards') return n.category == 'award';
      if (_selectedCategory == 'Billing') return n.category == 'billing';
      return true;
    }).toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.78,
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
      decoration: BoxDecoration(
        color: surfaceCol,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        border: Border.all(color: borderCol, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: borderCol,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.notifications_active_outlined, color: AppColors.accentDark, size: 22),
                  const SizedBox(width: 10),
                  Text(
                    'Notifications & Alerts',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: textPrim,
                    ),
                  ),
                ],
              ),
              if (appState.unreadNotificationCount > 0)
                TextButton(
                  onPressed: () => appState.markAllNotificationsAsRead(),
                  child: Text(
                    'Mark all as read',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.accentDark,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Category Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.map((cat) {
                final isSelected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) setState(() => _selectedCategory = cat);
                    },
                    selectedColor: AppColors.accent.withValues(alpha: 0.18),
                    side: BorderSide(
                      color: isSelected ? AppColors.accentDark : borderCol,
                      width: 1.1,
                    ),
                    labelStyle: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? AppColors.accentDark : textMuted,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 12),

          // Notification List
          Expanded(
            child: notifications.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.notifications_none, size: 48, color: textMuted.withValues(alpha: 0.5)),
                        const SizedBox(height: 12),
                        Text(
                          'No notifications in this category',
                          style: GoogleFonts.plusJakartaSans(fontSize: 13.5, color: textMuted),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    itemCount: notifications.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final notif = notifications[index];
                      final iconData = _getIconForCategory(notif.category);
                      final iconColor = _getColorForCategory(notif.category);

                      return InkWell(
                        onTap: () {
                          appState.markNotificationAsRead(notif.id);
                          Navigator.pop(context);
                          _navigateForNotification(context, notif, appState);
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: notif.isRead
                                ? surfaceSubtle
                                : (isDark ? const Color(0xFF261E10) : const Color(0xFFFFFBEB)),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: notif.isRead
                                  ? borderCol
                                  : AppColors.accent.withValues(alpha: 0.4),
                              width: notif.isRead ? 1 : 1.2,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: iconColor.withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(iconData, color: iconColor, size: 18),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            notif.title,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 13.5,
                                              fontWeight: notif.isRead ? FontWeight.w600 : FontWeight.w800,
                                              color: textPrim,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          notif.timeAgo,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11,
                                            color: textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      notif.message,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        height: 1.35,
                                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (!notif.isRead) ...[
                                const SizedBox(width: 8),
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: AppColors.accentDark,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  IconData _getIconForCategory(String category) {
    switch (category) {
      case 'note':
        return Icons.article_outlined;
      case 'schedule':
        return Icons.calendar_today_outlined;
      case 'award':
        return Icons.military_tech_outlined;
      case 'billing':
        return Icons.receipt_long_outlined;
      case 'message':
      default:
        return Icons.chat_bubble_outline;
    }
  }

  Color _getColorForCategory(String category) {
    switch (category) {
      case 'note':
        return AppColors.accentDark;
      case 'schedule':
        return const Color(0xFF0284C7);
      case 'award':
        return const Color(0xFFF59E0B);
      case 'billing':
        return const Color(0xFF10B981);
      case 'message':
      default:
        return const Color(0xFF7C3AED);
    }
  }

  void _navigateForNotification(BuildContext context, ParentNotificationItem notif, AppState appState) {
    if (notif.category == 'billing') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ParentBillingView()),
      );
    } else if (notif.category == 'note' || notif.targetId == 'sn_1') {
      final noteId = notif.targetId ?? 'sn_1';
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => SessionNoteDetailView(noteId: noteId)),
      );
    }
  }
}

