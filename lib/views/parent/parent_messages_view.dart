import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/network/api_result.dart';
import '../../core/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../../services/api_service.dart';

class ParentMessagesView extends StatefulWidget {
  final String? initialConversationId;

  const ParentMessagesView({
    super.key,
    this.initialConversationId,
  });

  @override
  State<ParentMessagesView> createState() => _ParentMessagesViewState();
}

class _ParentMessagesViewState extends State<ParentMessagesView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int _selectedFilterIndex = 0;
  bool _handledInitialConversation = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final appState = Provider.of<AppState>(context, listen: false);
      if (appState.isAuthenticated &&
          appState.conversations.isEmpty &&
          !appState.isLoadingConversations) {
        await appState.loadConversations();
      }
      _checkInitialConversation();
    });
  }

  void _checkInitialConversation() {
    if (_handledInitialConversation || widget.initialConversationId == null || !mounted) return;
    final appState = Provider.of<AppState>(context, listen: false);
    final target = appState.conversations.where((c) => c.id == widget.initialConversationId).firstOrNull;
    if (target != null) {
      _handledInitialConversation = true;
      _openChat(target);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openChat(ChatConversation conversation) {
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

    // Build dynamic filter pills from live conversations
    final List<String> filters = ['All'];
    for (final c in appState.conversations) {
      final cat = c.filterCategory.trim();
      if (cat.isNotEmpty && !filters.contains(cat)) {
        filters.add(cat);
      }
    }
    if (filters.length == 1) {
      filters.addAll(['Sara (Lead)', 'Dr. Mitchell', 'Reception']);
    }

    final safeFilterIndex = _selectedFilterIndex < filters.length ? _selectedFilterIndex : 0;
    final activeFilter = filters[safeFilterIndex];

    final filtered = appState.conversations.where((c) {
      if (safeFilterIndex != 0) {
        if (c.filterCategory != activeFilter && c.name != activeFilter) {
          return false;
        }
      }
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return c.name.toLowerCase().contains(q) ||
          c.role.toLowerCase().contains(q) ||
          c.lastMessage.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: bgCol,
      body: Container(
        decoration: isDark
            ? const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(-0.85, -0.85),
                  radius: 1.35,
                  colors: [AppColors.darkBg2, AppColors.darkBg],
                ),
              )
            : null,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // ── Static Header (Does not scroll) ───────────────────────────
              Container(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                color: Colors.transparent,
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
              color: Colors.transparent,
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
                      children: List.generate(filters.length, (index) {
                        final isFilterActive = safeFilterIndex == index;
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
                                filters[index],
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

            // ── Scrollable Conversation List with Real State ──────────────
            Expanded(
              child: Builder(
                builder: (context) {
                  // Loading state
                  if (appState.isLoadingConversations && appState.conversations.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(color: AppColors.accent),
                          const SizedBox(height: 14),
                          Text(
                            'Loading conversations...',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              color: textMuted,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  // Error State
                  if (appState.conversationsError != null && appState.conversations.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.cloud_off_rounded,
                              size: 42,
                              color: Color(0xFFEF4444),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Unable to load conversations',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: textPrim,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              appState.conversationsError!,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                color: textMuted,
                              ),
                            ),
                            const SizedBox(height: 16),
                            InkWell(
                              onTap: () => appState.loadConversations(),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                decoration: BoxDecoration(
                                  color: AppColors.accent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Retry',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.accentInk,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // Empty State
                  if (filtered.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _searchQuery.isNotEmpty
                                  ? Icons.search_off_rounded
                                  : Icons.chat_bubble_outline_rounded,
                              size: 42,
                              color: textMuted,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _searchQuery.isNotEmpty
                                  ? 'No matching messages'
                                  : 'No conversations yet',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: textPrim,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _searchQuery.isNotEmpty
                                  ? 'Try modifying your search or clearing the active filter.'
                                  : 'Conversations with your child\'s therapist and care team will appear here.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                color: textMuted,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // Live Conversation List
                  return RefreshIndicator(
                    color: AppColors.accent,
                    backgroundColor: surfaceCol,
                    onRefresh: () => appState.loadConversations(silent: false),
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        final avatarColor = item.avatarColor;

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
                                      item.initial,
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
                                            Expanded(
                                              child: Text(
                                                item.name,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: GoogleFonts.plusJakartaSans(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w700,
                                                  color: textPrim,
                                                ),
                                              ),
                                            ),
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  item.lastMessageTime,
                                                  style: GoogleFonts.plusJakartaSans(
                                                    fontSize: 11.5,
                                                    color: textMuted,
                                                  ),
                                                ),
                                                if (item.unread > 0) ...[
                                                  const SizedBox(width: 6),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(
                                                      horizontal: 6,
                                                      vertical: 2,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: AppColors.accent,
                                                      borderRadius: BorderRadius.circular(10),
                                                    ),
                                                    child: Text(
                                                      '${item.unread}',
                                                      style: GoogleFonts.plusJakartaSans(
                                                        fontSize: 10,
                                                        fontWeight: FontWeight.w800,
                                                        color: AppColors.accentInk,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          item.role,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11.5,
                                            color: AppColors.accent,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          item.lastMessage,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12.5,
                                            color: isDark
                                                ? AppColors.darkTextSecondary
                                                : AppColors.lightTextSecondary,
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
                  );
                },
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// _ChatConversationScreen with Real Pagination, Controlled Polling & Delivery State
// ══════════════════════════════════════════════════════════════════════════════
class _ChatConversationScreen extends StatefulWidget {
  final ChatConversation conversation;

  const _ChatConversationScreen({required this.conversation});

  @override
  State<_ChatConversationScreen> createState() => _ChatConversationScreenState();
}

class _ChatConversationScreenState extends State<_ChatConversationScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<ChatMessage> _messages = [];
  bool _isLoadingHistory = true;
  bool _isLoadingMore = false;
  String? _historyError;
  String? _nextCursor;
  bool _hasMore = false;
  bool _isForbidden = false;
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    if (widget.conversation.messages.isNotEmpty) {
      _messages = List<ChatMessage>.from(widget.conversation.messages);
    }
    _loadInitialMessages();

    // Controlled polling timer every 4 seconds for real-time update sync
    _pollingTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted && !_isLoadingHistory && !_isForbidden) {
        _pollLatestMessages();
      }
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _scrollController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialMessages() async {
    final appState = Provider.of<AppState>(context, listen: false);
    setState(() {
      _isLoadingHistory = true;
      _historyError = null;
      _isForbidden = false;
    });

    final res = await ApiService().getConversationMessagesPaginated(
      widget.conversation.id,
      limit: 30,
    );

    if (!mounted) return;

    if (res.isSuccess && res.data != null) {
      final data = res.data!;
      final rawList = data['messages'] as List? ?? [];
      final parsed = rawList
          .whereType<Map<String, dynamic>>()
          .map((m) => ChatMessage.fromJson(m, currentUserId: appState.userId))
          .toList();

      // Ensure chronological order (oldest at top, newest at bottom)
      parsed.sort((a, b) => a.createdAt.compareTo(b.createdAt));

      setState(() {
        _messages = parsed;
        _nextCursor = data['nextCursor']?.toString();
        _hasMore = data['hasMore'] == true && _nextCursor != null;
        _isLoadingHistory = false;
        _historyError = null;
      });

      appState.markConversationRead(widget.conversation.id);
      _scrollToBottom();
    } else {
      if (res.errorType == ApiErrorType.unauthorized ||
          res.errorMessage?.contains('FORBIDDEN') == true ||
          res.errorMessage?.contains('not a participant') == true) {
        setState(() {
          _isForbidden = true;
          _isLoadingHistory = false;
          _historyError = 'You are not authorized to view this conversation.';
        });
      } else {
        setState(() {
          _isLoadingHistory = false;
          _historyError = res.errorMessage ?? res.errorType.userSafeMessage;
        });
      }
    }
  }

  Future<void> _loadOlderMessages() async {
    if (_isLoadingMore || !_hasMore || _nextCursor == null) return;
    final appState = Provider.of<AppState>(context, listen: false);

    setState(() => _isLoadingMore = true);

    final res = await ApiService().getConversationMessagesPaginated(
      widget.conversation.id,
      cursor: _nextCursor,
      limit: 30,
    );

    if (!mounted) return;

    if (res.isSuccess && res.data != null) {
      final data = res.data!;
      final rawList = data['messages'] as List? ?? [];
      final older = rawList
          .whereType<Map<String, dynamic>>()
          .map((m) => ChatMessage.fromJson(m, currentUserId: appState.userId))
          .toList();
      older.sort((a, b) => a.createdAt.compareTo(b.createdAt));

      setState(() {
        final existingIds = _messages.map((m) => m.id).toSet();
        final filteredOlder = older.where((m) => !existingIds.contains(m.id)).toList();
        _messages.insertAll(0, filteredOlder);
        _nextCursor = data['nextCursor']?.toString();
        _hasMore = data['hasMore'] == true && _nextCursor != null;
        _isLoadingMore = false;
      });
    } else {
      setState(() => _isLoadingMore = false);
    }
  }

  Future<void> _pollLatestMessages() async {
    final appState = Provider.of<AppState>(context, listen: false);
    final res = await ApiService().getConversationMessagesPaginated(
      widget.conversation.id,
      limit: 15,
    );
    if (!mounted || !res.isSuccess || res.data == null) return;

    final data = res.data!;
    final rawList = data['messages'] as List? ?? [];
    final fetched = rawList
        .whereType<Map<String, dynamic>>()
        .map((m) => ChatMessage.fromJson(m, currentUserId: appState.userId))
        .toList();

    if (fetched.isEmpty) return;

    final existingIds = _messages.map((m) => m.id).toSet();
    final newItems = fetched.where((m) => !existingIds.contains(m.id)).toList();
    newItems.sort((a, b) => a.createdAt.compareTo(b.createdAt));

    bool updatedExisting = false;
    for (final f in fetched) {
      final idx = _messages.indexWhere((m) => m.id == f.id);
      if (idx != -1 && _messages[idx].status != f.status) {
        _messages[idx] = _messages[idx].copyWith(status: f.status);
        updatedExisting = true;
      }
    }

    if (newItems.isNotEmpty || updatedExisting) {
      setState(() {
        if (newItems.isNotEmpty) {
          _messages.addAll(newItems);
          _messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        }
      });
      if (newItems.isNotEmpty) {
        final latest = newItems.last;
        appState.updateConversationLastMessage(widget.conversation.id, latest);
        if (!latest.isMe) {
          appState.markConversationRead(widget.conversation.id);
        }
        _scrollToBottom();
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final appState = Provider.of<AppState>(context, listen: false);
    final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}_${math.Random().nextInt(9999)}';
    final now = DateTime.now();

    final optimisticMsg = ChatMessage(
      id: tempId,
      senderId: appState.userId,
      senderName: 'Me',
      text: text,
      createdAt: now,
      formattedTime: 'Just now',
      isMe: true,
      status: MessageDeliveryStatus.sending,
    );

    setState(() {
      _messages.add(optimisticMsg);
    });
    _messageController.clear();
    _scrollToBottom();

    appState.updateConversationLastMessage(widget.conversation.id, optimisticMsg);

    final res = await ApiService().sendConversationMessage(widget.conversation.id, text);
    if (!mounted) return;

    if (res.isSuccess && res.data != null) {
      final serverMsg = ChatMessage.fromJson(res.data!, currentUserId: appState.userId);
      setState(() {
        final idx = _messages.indexWhere((m) => m.id == tempId);
        if (idx != -1) {
          _messages[idx] = serverMsg.copyWith(
            status: MessageDeliveryStatus.sent,
          );
        }
      });
      appState.updateConversationLastMessage(widget.conversation.id, serverMsg);
    } else {
      setState(() {
        final idx = _messages.indexWhere((m) => m.id == tempId);
        if (idx != -1) {
          _messages[idx] = _messages[idx].copyWith(
            status: MessageDeliveryStatus.failed,
          );
        }
      });
    }
  }

  void _retryMessage(ChatMessage msg) async {
    if (msg.status != MessageDeliveryStatus.failed) return;
    final appState = Provider.of<AppState>(context, listen: false);

    setState(() {
      final idx = _messages.indexWhere((m) => m.id == msg.id);
      if (idx != -1) {
        _messages[idx] = _messages[idx].copyWith(status: MessageDeliveryStatus.sending);
      }
    });

    final res = await ApiService().sendConversationMessage(widget.conversation.id, msg.text);
    if (!mounted) return;

    if (res.isSuccess && res.data != null) {
      final serverMsg = ChatMessage.fromJson(res.data!, currentUserId: appState.userId);
      setState(() {
        final idx = _messages.indexWhere((m) => m.id == msg.id);
        if (idx != -1) {
          _messages[idx] = serverMsg.copyWith(status: MessageDeliveryStatus.sent);
        }
      });
      appState.updateConversationLastMessage(widget.conversation.id, serverMsg);
    } else {
      setState(() {
        final idx = _messages.indexWhere((m) => m.id == msg.id);
        if (idx != -1) {
          _messages[idx] = _messages[idx].copyWith(status: MessageDeliveryStatus.failed);
        }
      });
    }
  }

  Widget _buildDeliveryIcon(MessageDeliveryStatus status) {
    switch (status) {
      case MessageDeliveryStatus.sending:
        return Icon(
          Icons.access_time_rounded,
          size: 11,
          color: AppColors.accentInk.withValues(alpha: 0.65),
        );
      case MessageDeliveryStatus.sent:
        return Icon(
          Icons.check_rounded,
          size: 12,
          color: AppColors.accentInk.withValues(alpha: 0.8),
        );
      case MessageDeliveryStatus.read:
        return const Icon(
          Icons.done_all_rounded,
          size: 13,
          color: Color(0xFF065F46),
        );
      case MessageDeliveryStatus.failed:
        return const Icon(
          Icons.error_outline_rounded,
          size: 12,
          color: Color(0xFFDC2626),
        );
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

    final avatarColor = widget.conversation.avatarColor;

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
                      widget.conversation.initial,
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
                          widget.conversation.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
                            'Clinician: ${widget.conversation.name} · ${widget.conversation.role}',
                            style: GoogleFonts.plusJakartaSans(color: textPrim),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // ── Scrollable Chat Messages or Authorization Block ──────────
            Expanded(
              child: Builder(
                builder: (context) {
                  if (_isForbidden) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.lock_person_rounded,
                              size: 48,
                              color: Color(0xFFEF4444),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Unauthorized Conversation',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: textPrim,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'You are not authorized to access this conversation. For clinical security, messages are restricted to designated care team members.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                color: textMuted,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 18),
                            InkWell(
                              onTap: () => Navigator.pop(context),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                decoration: BoxDecoration(
                                  color: AppColors.accent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Back to Messages',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.accentInk,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (_isLoadingHistory && _messages.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(color: AppColors.accent),
                          const SizedBox(height: 12),
                          Text(
                            'Loading message history...',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              color: textMuted,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  if (_historyError != null && _messages.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.sync_problem_rounded, size: 40, color: Color(0xFFEF4444)),
                            const SizedBox(height: 10),
                            Text(
                              'Failed to load messages',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: textPrim,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _historyError!,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                color: textMuted,
                              ),
                            ),
                            const SizedBox(height: 14),
                            InkWell(
                              onTap: _loadInitialMessages,
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                                decoration: BoxDecoration(
                                  color: AppColors.accent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'Retry',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.accentInk,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    itemCount: _messages.length + (_hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      // Top item: Pagination Trigger when older messages exist
                      if (_hasMore && index == 0) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Center(
                            child: _isLoadingMore
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.accent,
                                    ),
                                  )
                                : InkWell(
                                    onTap: _loadOlderMessages,
                                    borderRadius: BorderRadius.circular(16),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: surfaceCol,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(color: borderCol, width: 1.1),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.history_rounded,
                                            size: 14,
                                            color: textMuted,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Load older messages',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: textMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                          ),
                        );
                      }

                      final msgIndex = _hasMore ? index - 1 : index;
                      final msg = _messages[msgIndex];
                      final isMe = msg.isMe;
                      final isFailed = msg.status == MessageDeliveryStatus.failed;

                      return Align(
                        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: GestureDetector(
                          onTap: isFailed ? () => _retryMessage(msg) : null,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            constraints: BoxConstraints(
                              maxWidth: MediaQuery.of(context).size.width * 0.78,
                            ),
                            decoration: BoxDecoration(
                              color: isMe
                                  ? (isFailed ? const Color(0xFFFEE2E2) : AppColors.accent)
                                  : surfaceCol,
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(18),
                                topRight: const Radius.circular(18),
                                bottomLeft: Radius.circular(isMe ? 18 : 4),
                                bottomRight: Radius.circular(isMe ? 4 : 18),
                              ),
                              border: Border.all(
                                color: isMe
                                    ? (isFailed ? const Color(0xFFEF4444) : AppColors.accent)
                                    : borderCol,
                                width: 1.2,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment:
                                  isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                              children: [
                                Text(
                                  msg.text,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    height: 1.4,
                                    fontWeight: isMe ? FontWeight.w600 : FontWeight.w400,
                                    color: isMe
                                        ? (isFailed ? const Color(0xFF991B1B) : AppColors.accentInk)
                                        : textPrim,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      msg.formattedTime,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 10,
                                        color: isMe
                                            ? (isFailed
                                                ? const Color(0xFFDC2626)
                                                : AppColors.accentInk.withValues(alpha: 0.7))
                                            : textMuted,
                                      ),
                                    ),
                                    if (isMe) ...[
                                      const SizedBox(width: 4),
                                      _buildDeliveryIcon(msg.status),
                                    ],
                                    if (isFailed) ...[
                                      const SizedBox(width: 4),
                                      Text(
                                        '· Tap to retry',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFFDC2626),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            // ── Static Message Input Bar (Disabled if forbidden) ────────
            if (!_isForbidden)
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
                        onSubmitted: (_) => _sendMessage(),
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
