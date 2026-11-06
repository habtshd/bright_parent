import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/network/api_result.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_state.dart';
import '../../services/api_service.dart';

class ParentMessagesView extends StatefulWidget {
  const ParentMessagesView({super.key});

  @override
  State<ParentMessagesView> createState() => _ParentMessagesViewState();
}

class _ParentMessagesViewState extends State<ParentMessagesView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int _selectedFilterIndex = 0; // 0: All, 1: Sara, 2: Dr. Mitchell, 3: Reception
  final List<String> _filters = const ['All', 'Sara (Lead)', 'Dr. Mitchell', 'Reception'];

  final List<Map<String, dynamic>> _conversations = [
    {
      'id': 'conv_1',
      'name': 'Sara',
      'role': 'Lead Therapist · Pediatric ABA Care',
      'avatarColor': AppColors.accent,
      'initial': 'S',
      'lastMessage': 'Session observations updated. Let me know if you need home practice guidance.',
      'time': '10:30 AM',
      'unread': 0,
      'filterCategory': 'Sara (Lead)',
      'messages': [
        {
          'sender': 'Sara',
          'isMe': false,
          'text': 'Good morning! Habtemariam did well during the sensory activities today.',
          'time': '10:15 AM'
        },
        {
          'sender': 'Me',
          'isMe': true,
          'text': 'Thank you Sara! Did you notice any auditory sensitivity during the routine?',
          'time': '10:22 AM'
        },
        {
          'sender': 'Sara',
          'isMe': false,
          'text': 'Session observations updated. Let me know if you need home practice guidance.',
          'time': '10:30 AM'
        },
      ]
    },
    {
      'id': 'conv_2',
      'name': 'Dr. Sarah Mitchell',
      'role': 'Speech & Language Pathologist',
      'avatarColor': const Color(0xFF10B981),
      'initial': 'SM',
      'lastMessage': 'Weekly manding goal updated to spontaneous verbal prompts.',
      'time': 'Yesterday',
      'unread': 0,
      'filterCategory': 'Dr. Mitchell',
      'messages': [
        {
          'sender': 'Dr. Sarah Mitchell',
          'isMe': false,
          'text': 'Weekly manding goal updated to spontaneous verbal prompts.',
          'time': 'Yesterday'
        }
      ]
    },
    {
      'id': 'conv_3',
      'name': 'Brightside Front Desk',
      'role': 'Clinic Reception & Scheduling',
      'avatarColor': const Color(0xFF3B82F6),
      'initial': 'BF',
      'lastMessage': 'Reminder: Center schedule for next Monday has been updated.',
      'time': 'Oct 12',
      'unread': 0,
      'filterCategory': 'Reception',
      'messages': [
        {
          'sender': 'Brightside Front Desk',
          'isMe': false,
          'text': 'Reminder: Center schedule for next Monday has been updated.',
          'time': 'Oct 12'
        }
      ]
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openChat(Map<String, dynamic> conversation) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _ChatConversationScreen(conversation: conversation),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgCol = isDark ? AppColors.darkBg : AppColors.lightBg;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final surfaceSubtle = isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    final childName = appState.selectedStudent.name.isNotEmpty
        ? appState.selectedStudent.name
        : 'habtemariam delelew';

    final filtered = _conversations.where((c) {
      if (_selectedFilterIndex != 0) {
        final expected = _filters[_selectedFilterIndex];
        if (c['filterCategory'] != expected) return false;
      }
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return (c['name'] as String).toLowerCase().contains(q) ||
          (c['lastMessage'] as String).toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: bgCol,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ── Static Header (Does not scroll) ───────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              color: bgCol,
              child: Row(
                children: [
                  if (Navigator.canPop(context)) ...[
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        size: 22,
                      ),
                      color: textMuted,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 14),
                  ] else ...[
                    const Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 22,
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: 14),
                  ],
                  Text(
                    'Messages',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: textPrim,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.badgeInactiveBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Color(0xFF10B981),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Direct care line · ${childName.split(' ').first}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.badgeInactiveText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Static Sub-bar: Child Context + Search + Filter Pills ─────
            Container(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              color: bgCol,
              child: Column(
                children: [
                  // Search Bar
                  TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    style: GoogleFonts.plusJakartaSans(color: textPrim, fontSize: 13.5),
                    decoration: InputDecoration(
                      hintText: 'Search clinician or message...',
                      hintStyle: GoogleFonts.plusJakartaSans(color: textMuted, fontSize: 13),
                      prefixIcon: Icon(Icons.search_rounded, size: 20, color: textMuted),
                      filled: true,
                      fillColor: surfaceSubtle,
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: borderCol, width: 1.2),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: borderCol, width: 1.2),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Filter Pills (Matching exact pill style from other screens)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(_filters.length, (index) {
                        final isFilterActive = _selectedFilterIndex == index;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InkWell(
                            onTap: () => setState(() => _selectedFilterIndex = index),
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                              decoration: BoxDecoration(
                                color: isFilterActive ? Colors.transparent : surfaceCol,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isFilterActive ? const Color(0xFF7A6428) : borderCol,
                                  width: 1.2,
                                ),
                              ),
                              child: Text(
                                _filters[index],
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: isFilterActive ? FontWeight.w700 : FontWeight.w500,
                                  color: isFilterActive ? AppColors.accent : textMuted,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),

            // ── Scrollable Conversation List ─────────────────────────────
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.search_off_rounded, size: 40, color: textMuted),
                          const SizedBox(height: 12),
                          Text(
                            'No matching messages',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: textPrim,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        final avatarColor = item['avatarColor'] as Color;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: InkWell(
                            onTap: () => _openChat(item),
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: surfaceCol,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: borderCol, width: 1.2),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Avatar with status ring
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: avatarColor.withValues(alpha: 0.16),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: avatarColor.withValues(alpha: 0.4),
                                        width: 1.5,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      item['initial'] as String,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15,
                                        color: avatarColor,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),

                                  // Information
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              item['name'] as String,
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                                color: textPrim,
                                              ),
                                            ),
                                            Text(
                                              item['time'] as String,
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 11.5,
                                                color: textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          item['role'] as String,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11.5,
                                            color: AppColors.accent,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          item['lastMessage'] as String,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12.5,
                                            color: const Color(0xFFD2D7E5),
                                            height: 1.35,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// _ChatConversationScreen with Pinned Header & Gold Outgoing Bubbles
// ══════════════════════════════════════════════════════════════════════════════
class _ChatConversationScreen extends StatefulWidget {
  final Map<String, dynamic> conversation;

  const _ChatConversationScreen({required this.conversation});

  @override
  State<_ChatConversationScreen> createState() => _ChatConversationScreenState();
}

class _ChatConversationScreenState extends State<_ChatConversationScreen> {
  final TextEditingController _messageController = TextEditingController();
  late List<Map<String, dynamic>> _messages;

  @override
  void initState() {
    super.initState();
    _messages = List<Map<String, dynamic>>.from(
      widget.conversation['messages'] as List<dynamic>,
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final convId = widget.conversation['id']?.toString() ?? '';

    setState(() {
      _messages.add({
        'sender': 'Me',
        'isMe': true,
        'text': text,
        'time': 'Just now',
      });
      _messageController.clear();
    });

    if (convId.isNotEmpty && !convId.startsWith('conv_')) {
      ApiService().sendConversationMessage(convId, text).catchError((e) {
        debugPrint('[Chat] Failed to sync message to server: $e');
        return ApiResult<Map<String, dynamic>>.failure(errorType: ApiErrorType.unknown);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgCol = isDark ? AppColors.darkBg : AppColors.lightBg;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final surfaceSubtle = isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    final avatarColor = widget.conversation['avatarColor'] as Color;

    return Scaffold(
      backgroundColor: bgCol,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ── Static Chat Top Header ─────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              decoration: BoxDecoration(
                color: bgCol,
                border: Border(bottom: BorderSide(color: borderCol, width: 1.2)),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, size: 22),
                    color: textMuted,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: avatarColor.withValues(alpha: 0.18),
                      shape: BoxShape.circle,
                      border: Border.all(color: avatarColor, width: 1.2),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      widget.conversation['initial'] as String,
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                        color: avatarColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.conversation['name'] as String,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: textPrim,
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFF10B981),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Online · Clinical Care',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: AppColors.accent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.info_outline_rounded, size: 20),
                    color: textMuted,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: surfaceCol,
                          content: Text(
                            'Clinician: ${widget.conversation['name']} · ${widget.conversation['role']}',
                            style: GoogleFonts.plusJakartaSans(color: textPrim),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // ── Scrollable Chat Messages ──────────────────────────────────
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  final isMe = msg['isMe'] == true;

                  return Align(
                    alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.78,
                      ),
                      decoration: BoxDecoration(
                        color: isMe ? AppColors.accent : surfaceCol,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(18),
                          topRight: const Radius.circular(18),
                          bottomLeft: Radius.circular(isMe ? 18 : 4),
                          bottomRight: Radius.circular(isMe ? 4 : 18),
                        ),
                        border: Border.all(
                          color: isMe ? AppColors.accent : borderCol,
                          width: 1.2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment:
                            isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                        children: [
                          Text(
                            msg['text'] as String,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              height: 1.4,
                              fontWeight: isMe ? FontWeight.w600 : FontWeight.w400,
                              color: isMe ? AppColors.accentInk : textPrim,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            msg['time'] as String,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              color: isMe
                                  ? AppColors.accentInk.withValues(alpha: 0.7)
                                  : textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // ── Static Message Input Bar ─────────────────────────────────
            Container(
              padding: EdgeInsets.fromLTRB(
                16,
                10,
                16,
                math.max(MediaQuery.of(context).padding.bottom, 14.0),
              ),
              decoration: BoxDecoration(
                color: surfaceCol,
                border: Border(top: BorderSide(color: borderCol, width: 1.2)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      style: GoogleFonts.plusJakartaSans(color: textPrim, fontSize: 13.5),
                      decoration: InputDecoration(
                        hintText: 'Type your message...',
                        hintStyle: GoogleFonts.plusJakartaSans(color: textMuted, fontSize: 13),
                        filled: true,
                        fillColor: surfaceSubtle,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide(color: borderCol, width: 1.2),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide(color: borderCol, width: 1.2),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  InkWell(
                    onTap: _sendMessage,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        color: AppColors.accent,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.send_rounded,
                        color: AppColors.accentInk,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
