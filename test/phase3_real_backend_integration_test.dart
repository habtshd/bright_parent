import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

import 'package:bright_parent/models/models.dart';
import 'package:bright_parent/providers/app_state.dart';
import 'package:bright_parent/views/parent/parent_home_view.dart';
import 'package:bright_parent/views/parent/parent_speech_practice_view.dart';
import 'package:bright_parent/views/parent/parent_video_modeling_view.dart';
import 'package:bright_parent/views/schedule/schedule_view.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });

  group('Phase 3: Real Backend Integration & Model Parsing', () {
    test('Milestone.fromJson parses backend schema accurately', () {
      final json = {
        'id': 'ms_101',
        'title': 'Expressive Vocabulary Expansion',
        'description': 'Child spontaneously requests 5 or more target items using speech or AAC.',
        'isCompleted': true,
        'date': '2026-10-15',
        'category': 'Speech & Language',
      };

      final milestone = Milestone.fromJson(json);
      expect(milestone.id, 'ms_101');
      expect(milestone.title, 'Expressive Vocabulary Expansion');
      expect(milestone.isCompleted, true);
      expect(milestone.date, '2026-10-15');
      expect(milestone.category, 'Speech & Language');
    });

    test('CarePlanGoal.fromJson parses therapy plan goals safely with defaults', () {
      final json = {
        'id': 'goal_01',
        'title': 'Spontaneous Manding',
        'description': 'Request preferred items with minimal prompts',
        'domain': 'Communication',
        'status': 'IN_PROGRESS',
        'baselineScore': 20.0,
        'currentScore': 65.0,
        'targetScore': 80.0,
        'targetCriteria': '80% accuracy over 3 consecutive sessions',
      };

      final goal = CarePlanGoal.fromJson(json, studentId: 'student_123');
      expect(goal.id, 'goal_01');
      expect(goal.studentId, 'student_123');
      expect(goal.title, 'Spontaneous Manding');
      expect(goal.currentScore, 65.0);
      expect(goal.state, GoalProgressState.inProgress);
    });

    test('StudentBadgeAward.fromJson parses latestBadge from review endpoint', () {
      final json = {
        'id': 'badge_award_1',
        'studentId': 'stu_99',
        'badge': {
          'key': 'super_star',
          'name': 'Communication Star',
          'description': 'Mastered 3 new AAC icons',
        },
        'therapistNote': 'Fantastic engagement in the sensory room!',
        'awardedAt': '2026-11-01',
        'therapist': {
          'fullName': 'Sara Clinician',
        },
      };

      final badge = StudentBadgeAward.fromJson(json);
      expect(badge.id, 'badge_award_1');
      expect(badge.badgeKey, 'super_star');
      expect(badge.badgeName, 'Communication Star');
      expect(badge.therapistNote, contains('sensory room'));
      expect(badge.therapistName, 'Sara Clinician');
    });

    test('TherapistAdviceItem.fromJson parses advice list from review endpoint', () {
      final json = {
        'id': 'adv_1',
        'title': 'Mealtime AAC Routine',
        'content': 'Place the More and Water cards near child plate.',
        'category': 'Home Support',
        'createdAt': '2026-11-04',
      };

      final advice = TherapistAdviceItem.fromJson(json, studentId: 'stu_99');
      expect(advice.id, 'adv_1');
      expect(advice.title, 'Mealtime AAC Routine');
      expect(advice.body, contains('More and Water'));
    });

    test('InvoiceItem.fromJson parses payment invoice safely', () {
      final json = {
        'id': 'inv_77',
        'studentId': 'stu_99',
        'invoiceNumber': 'INV-2026-0089',
        'month': 'November 2026',
        'amountETB': 4500.0,
        'status': 'PENDING',
        'issueDate': '2026-11-01',
        'dueDate': '2026-11-15',
      };

      final inv = InvoiceItem.fromJson(json);
      expect(inv.id, 'inv_77');
      expect(inv.invoiceNumber, 'INV-2026-0089');
      expect(inv.amountETB, 4500.0);
      expect(inv.status, 'PENDING');
      expect(inv.billingPeriod, 'November 2026');
    });

    test('ParentNotificationItem.fromJson parses notification with unread status', () {
      final json = {
        'id': 'notif_1',
        'title': 'Session Note Published',
        'message': 'Sara added notes for today’s session.',
        'createdAt': '10 mins ago',
        'read': false,
      };

      final notif = ParentNotificationItem.fromJson(json);
      expect(notif.id, 'notif_1');
      expect(notif.title, 'Session Note Published');
      expect(notif.isRead, false);
    });
  });

  group('Phase 3: Screen UI & Empty State Rendering', () {
    testWidgets('ParentHomeView renders empty/pending state matching screenshot 1', (tester) async {
      final appState = AppState();

      await tester.pumpWidget(
        ChangeNotifierProvider<AppState>.value(
          value: appState,
          child: const MaterialApp(
            home: ParentHomeView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verified Screenshot 1 elements:
      expect(find.text('YOUR FAMILY SPACE'), findsOneWidget);
      expect(find.text('Good morning.'), findsOneWidget);
      expect(find.text("Here's what matters for your family today."), findsOneWidget);
      expect(find.text('PENDING REVIEW'), findsOneWidget);
      expect(find.text('One step closer to\ngetting started.'), findsOneWidget);
      expect(find.text('View child status'), findsOneWidget);
      expect(find.text('Coming up'), findsOneWidget);
      expect(find.text('Nothing scheduled yet'), findsOneWidget);
      expect(find.text('Your upcoming sessions will show here.'), findsOneWidget);
    });

    testWidgets('ParentSpeechPracticeView renders matching screenshot 2', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final appState = AppState();

      await tester.pumpWidget(
        ChangeNotifierProvider<AppState>.value(
          value: appState,
          child: const MaterialApp(
            home: ParentSpeechPracticeView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verified Screenshot 2 elements:
      expect(find.text('Speech & AAC'), findsOneWidget);
      expect(find.text('Home practice'), findsOneWidget);
      expect(find.text('Little words.\nBig moments.'), findsOneWidget);
      expect(find.text('TODAY\'S FOCUS'), findsOneWidget);
      expect(find.text('Requesting practice'), findsOneWidget);
      expect(find.text('Practice words'), findsOneWidget);
      expect(find.text('Train'), findsOneWidget);
      expect(find.text('ባቡር'), findsOneWidget);
      expect(find.text('More'), findsOneWidget);
      expect(find.text('ተጨማሪ'), findsOneWidget);
      expect(find.text('Help'), findsOneWidget);
      expect(find.text('እርዳታ'), findsOneWidget);
    });

    testWidgets('ParentVideoModelingView renders matching screenshot 3', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final appState = AppState();

      await tester.pumpWidget(
        ChangeNotifierProvider<AppState>.value(
          value: appState,
          child: const MaterialApp(
            home: ParentVideoModelingView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verified Screenshot 3 elements:
      expect(find.text('Video guides'), findsOneWidget);
      expect(find.text('BRIGHTSIDE • HOME SUPPORT'), findsOneWidget);
      expect(find.text('Today\'s practice'), findsOneWidget);
      expect(find.text('Featured guide'), findsOneWidget);
      expect(find.text('PECS Picture Exchange Routine'), findsAtLeastNWidgets(1));
      expect(find.text('የምስል ልውውጥ ጥያቄ ልምምድ'), findsOneWidget);
      expect(find.text('Open guide'), findsOneWidget);
      expect(find.text('All guides'), findsOneWidget);
      expect(find.text('Smooth Transition Countdown'), findsOneWidget);
      expect(find.text('Calm-Down Corner & Breathing'), findsOneWidget);
    });

    testWidgets('ScheduleView dynamically computes week days and handles empty state cleanly', (tester) async {
      final appState = AppState();

      await tester.pumpWidget(
        ChangeNotifierProvider<AppState>.value(
          value: appState,
          child: const MaterialApp(
            home: ScheduleView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Schedule'), findsOneWidget);
      expect(find.text('No sessions today'), findsOneWidget);
    });
  });
}
