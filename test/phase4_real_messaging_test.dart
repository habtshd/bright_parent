import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

import 'package:bright_parent/models/models.dart';
import 'package:bright_parent/providers/app_state.dart';
import 'package:bright_parent/views/parent/parent_messages_view.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });

  group('Phase 4: Real Parent Messaging Domain Models & Parsing', () {
    test('ChatMessage.fromJson correctly detects sender and delivery status', () {
      final now = DateTime.now();
      final outgoingJson = {
        'id': 'msg_001',
        'senderId': 'user_parent_123',
        'senderName': 'Me',
        'content': 'Hello, how was today\'s session?',
        'createdAt': now.toIso8601String(),
        'readStatus': 'READ',
      };

      final msgMe = ChatMessage.fromJson(outgoingJson, currentUserId: 'user_parent_123');
      expect(msgMe.id, 'msg_001');
      expect(msgMe.isMe, true);
      expect(msgMe.senderName, 'Me');
      expect(msgMe.text, 'Hello, how was today\'s session?');
      expect(msgMe.status, MessageDeliveryStatus.read);

      final incomingJson = {
        'id': 'msg_002',
        'senderId': 'user_therapist_456',
        'sender': 'Sara (Lead)',
        'content': 'Habtemariam had great sensory focus today!',
        'createdAt': now.subtract(const Duration(minutes: 5)).toIso8601String(),
        'readStatus': 'UNREAD',
      };

      final msgOther = ChatMessage.fromJson(incomingJson, currentUserId: 'user_parent_123');
      expect(msgOther.id, 'msg_002');
      expect(msgOther.isMe, false);
      expect(msgOther.senderName, 'Sara (Lead)');
      expect(msgOther.status, MessageDeliveryStatus.sent);
    });

    test('ChatMessage.copyWith maintains immutability and updates status', () {
      final msg = ChatMessage(
        id: 'temp_1',
        senderId: 'parent_1',
        senderName: 'Me',
        text: 'Testing optimistic send',
        createdAt: DateTime.now(),
        formattedTime: 'Just now',
        isMe: true,
        status: MessageDeliveryStatus.sending,
      );

      final updated = msg.copyWith(
        id: 'perm_999',
        status: MessageDeliveryStatus.sent,
      );

      expect(updated.id, 'perm_999');
      expect(updated.status, MessageDeliveryStatus.sent);
      expect(msg.id, 'temp_1');
      expect(msg.status, MessageDeliveryStatus.sending);
    });

    test('ChatConversation.fromJson extracts participants, initials, and filter category', () {
      final convJson = {
        'id': 'conv_aba_01',
        'title': 'Sara - ABA Care',
        'unreadCount': 2,
        'lastMessagePreview': 'Looking forward to tomorrow\'s schedule.',
        'participantDetails': [
          {
            'id': 'user_parent_123',
            'name': 'Habtemariam Delelew',
            'role': 'parent',
          },
          {
            'id': 'user_therapist_456',
            'name': 'Sara Bekele',
            'role': 'therapist',
          }
        ],
      };

      final conv = ChatConversation.fromJson(convJson, currentUserId: 'user_parent_123');
      expect(conv.id, 'conv_aba_01');
      expect(conv.name, 'Sara Bekele');
      expect(conv.initial, 'SB');
      expect(conv.unread, 2);
      expect(conv.lastMessage, 'Looking forward to tomorrow\'s schedule.');
      expect(conv.role, contains('Pediatric ABA Care'));
      expect(conv.filterCategory, 'Sara (Lead)');
      expect(conv.otherParticipantId, 'user_therapist_456');
    });
  });

  group('Phase 4: AppState Messaging State Management', () {
    test('updateConversationLastMessage moves active thread to top', () {
      final appState = AppState();

      final conv1 = ChatConversation(
        id: 'c1',
        name: 'Sara Bekele',
        role: 'Lead Therapist',
        avatarColor: const Color(0xFFF2C955),
        initial: 'SB',
        lastMessage: 'Older message',
        lastMessageTime: '9:00 AM',
        lastMessageDate: DateTime.now().subtract(const Duration(hours: 2)),
        unread: 0,
        filterCategory: 'Sara (Lead)',
        otherParticipantId: 'th_1',
      );

      final conv2 = ChatConversation(
        id: 'c2',
        name: 'Dr. Mitchell',
        role: 'Speech Pathologist',
        avatarColor: const Color(0xFF10B981),
        initial: 'SM',
        lastMessage: 'Another message',
        lastMessageTime: '10:00 AM',
        lastMessageDate: DateTime.now().subtract(const Duration(hours: 1)),
        unread: 0,
        filterCategory: 'Dr. Mitchell',
        otherParticipantId: 'dr_1',
      );

      // Simulate loaded conversations (c2 first, then c1)
      appState.conversations.addAll([conv2, conv1]);

      final newMsg = ChatMessage(
        id: 'msg_new',
        senderId: 'th_1',
        senderName: 'Sara Bekele',
        text: 'New update from therapy room!',
        createdAt: DateTime.now(),
        formattedTime: 'Just now',
        isMe: false,
        status: MessageDeliveryStatus.sent,
      );

      appState.updateConversationLastMessage('c1', newMsg);

      expect(appState.conversations.first.id, 'c1');
      expect(appState.conversations.first.lastMessage, 'New update from therapy room!');
      expect(appState.conversations.last.id, 'c2');
    });

    test('markConversationRead zeroes out unread badge in state', () async {
      final appState = AppState();

      final conv = ChatConversation(
        id: 'c_unread',
        name: 'Front Desk',
        role: 'Reception',
        avatarColor: const Color(0xFF3B82F6),
        initial: 'FD',
        lastMessage: 'Payment received',
        lastMessageTime: '11:00 AM',
        lastMessageDate: DateTime.now(),
        unread: 3,
        filterCategory: 'Reception',
        otherParticipantId: 'rc_1',
      );

      appState.conversations.add(conv);
      expect(appState.conversations.first.unread, 3);

      await appState.markConversationRead('c_unread');
      expect(appState.conversations.first.unread, 0);
    });
  });

  group('Phase 4: ParentMessagesView UI Widget Tests', () {
    testWidgets('Renders empty state when conversations list is empty', (tester) async {
      final appState = AppState();
      appState.conversations.clear();

      await tester.pumpWidget(
        ChangeNotifierProvider<AppState>.value(
          value: appState,
          child: const MaterialApp(
            home: ParentMessagesView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Messages'), findsOneWidget);
      expect(find.text('Search clinician or message...'), findsOneWidget);
      expect(find.text('No conversations yet'), findsOneWidget);
      expect(find.textContaining('Conversations with your child\'s therapist'), findsOneWidget);
    });

    testWidgets('Renders conversation cards and unread badge accurately', (tester) async {
      final appState = AppState();
      appState.conversations.clear();
      appState.conversations.add(
        ChatConversation(
          id: 'conv_live_1',
          name: 'Sara Bekele',
          role: 'Lead Therapist · Pediatric ABA Care',
          avatarColor: const Color(0xFFF2C955),
          initial: 'SB',
          lastMessage: 'Home sensory protocol shared.',
          lastMessageTime: '10:30 AM',
          lastMessageDate: DateTime.now(),
          unread: 2,
          filterCategory: 'Sara (Lead)',
          otherParticipantId: 'th_001',
        ),
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<AppState>.value(
          value: appState,
          child: const MaterialApp(
            home: ParentMessagesView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sara Bekele'), findsOneWidget);
      expect(find.text('Lead Therapist · Pediatric ABA Care'), findsOneWidget);
      expect(find.text('Home sensory protocol shared.'), findsOneWidget);
      expect(find.text('10:30 AM'), findsOneWidget);
      expect(find.text('2'), findsOneWidget); // unread badge
    });

    testWidgets('Search query filters conversation list dynamically', (tester) async {
      final appState = AppState();
      appState.conversations.clear();
      appState.conversations.addAll([
        ChatConversation(
          id: 'c1',
          name: 'Sara Bekele',
          role: 'Lead Therapist',
          avatarColor: const Color(0xFFF2C955),
          initial: 'SB',
          lastMessage: 'Sensory diet update',
          lastMessageTime: '10:30 AM',
          lastMessageDate: DateTime.now(),
          unread: 0,
          filterCategory: 'Sara (Lead)',
          otherParticipantId: 'th_1',
        ),
        ChatConversation(
          id: 'c2',
          name: 'Dr. Sarah Mitchell',
          role: 'Speech Pathologist',
          avatarColor: const Color(0xFF10B981),
          initial: 'SM',
          lastMessage: 'AAC vocabulary target',
          lastMessageTime: 'Yesterday',
          lastMessageDate: DateTime.now().subtract(const Duration(days: 1)),
          unread: 0,
          filterCategory: 'Dr. Mitchell',
          otherParticipantId: 'dr_1',
        ),
      ]);

      await tester.pumpWidget(
        ChangeNotifierProvider<AppState>.value(
          value: appState,
          child: const MaterialApp(
            home: ParentMessagesView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sara Bekele'), findsOneWidget);
      expect(find.text('Dr. Sarah Mitchell'), findsOneWidget);

      // Enter search term 'Mitchell'
      await tester.enterText(find.byType(TextField), 'Mitchell');
      await tester.pumpAndSettle();

      expect(find.text('Sara Bekele'), findsNothing);
      expect(find.text('Dr. Sarah Mitchell'), findsOneWidget);
    });
  });
}

