import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bright_parent/providers/app_state.dart';
import 'package:bright_parent/views/parent/parent_home_view.dart';
import 'package:bright_parent/views/parent/parent_more_hub_view.dart';
import 'package:bright_parent/views/parent/parent_messages_view.dart';
import 'package:bright_parent/views/settings/settings_view.dart';
import 'package:bright_parent/views/parent/student_progress_view.dart';
import 'package:bright_parent/views/parent/child_milestones_view.dart';
import 'package:bright_parent/views/parent/parent_speech_practice_view.dart';
import 'package:bright_parent/views/parent/parent_video_modeling_view.dart';
import 'package:bright_parent/views/parent/session_note_detail_view.dart';

Widget _createTestWidget(Widget child, AppState appState) {
  return ChangeNotifierProvider<AppState>.value(
    value: appState,
    child: MaterialApp(
      theme: ThemeData.dark(),
      home: child,
    ),
  );
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });

  group('All Pages Static Header & Design Tokens Tests', () {
    late AppState appState;

    setUp(() {
      appState = AppState();
      appState.loadDemoFamily();
    });

    testWidgets('ParentHomeView renders Mini-App dashboard hero, actions, and cards', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(_createTestWidget(const ParentHomeView(), appState));
      await tester.pumpAndSettle();

      expect(find.text('Brightside'), findsOneWidget);
      expect(find.textContaining('Welcome,'), findsOneWidget);
      expect(find.text('COMPANION ACTIONS'), findsOneWidget);
      expect(find.text('View Journey'), findsOneWidget);
      expect(find.text('View Reports'), findsOneWidget);
      expect(find.text('Message Therapist'), findsOneWidget);
      expect(find.text('RECENT PROGRESS 🌱'), findsOneWidget);
    });

    testWidgets('ParentMoreHubView renders more hub and clinical categories', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(_createTestWidget(const ParentMoreHubView(), appState));
      await tester.pumpAndSettle();

      expect(find.text('More & Resources'), findsOneWidget);
      expect(find.text('CLINICAL & CARE'), findsOneWidget);
      expect(find.text('Therapy Schedule'), findsOneWidget);
      expect(find.text('Clinical Profile & Dossier'), findsOneWidget);
      expect(find.text('Reports & Session Notes'), findsOneWidget);
      expect(find.text('Billing & Invoices'), findsOneWidget);
    });

    testWidgets('ParentMessagesView renders static header and care filter chips', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(_createTestWidget(const ParentMessagesView(), appState));
      await tester.pumpAndSettle();

      expect(find.text('Messages'), findsOneWidget);
      expect(find.textContaining('Direct care line'), findsOneWidget);
      expect(find.text('Sara (Lead)'), findsOneWidget);
      expect(find.text('Dr. Mitchell'), findsOneWidget);
      expect(find.text('Reception'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('SettingsView renders static header, account card, and preferences', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(_createTestWidget(const SettingsView(), appState));
      await tester.pumpAndSettle();

      expect(find.text('Guardian Profile & Preferences'), findsOneWidget);
      expect(find.text('PRIMARY GUARDIAN'), findsOneWidget);
      expect(find.text('Midnight Dark Theme'), findsOneWidget);
      expect(find.text('Session & Report Alerts'), findsOneWidget);
      expect(find.text('BRIGHTSIDE CENTER HELPDESK'), findsOneWidget);
      expect(find.text('Sign Out of Parent Portal'), findsOneWidget);
    });

    testWidgets('StudentProgressView renders static header and IEP goals', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(_createTestWidget(const StudentProgressView(), appState));
      await tester.pumpAndSettle();

      expect(find.text('Journey & Progress'), findsOneWidget);
      expect(find.text('Care Plan Objectives'), findsOneWidget);
    });

    testWidgets('ChildMilestonesView renders static header and child details', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(_createTestWidget(const ChildMilestonesView(), appState));
      await tester.pumpAndSettle();

      expect(find.text('Milestones'), findsOneWidget);
    });

    testWidgets('ParentSpeechPracticeView renders static header and cards', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(_createTestWidget(const ParentSpeechPracticeView(), appState));
      await tester.pumpAndSettle();

      expect(find.text('Speech & AAC'), findsOneWidget);
      expect(find.text('Home practice'), findsOneWidget);
    });

    testWidgets('ParentVideoModelingView renders static header and category chips', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(_createTestWidget(const ParentVideoModelingView(), appState));
      await tester.pumpAndSettle();

      expect(find.text('Video guides'), findsOneWidget);
    });

    testWidgets('SessionNoteDetailView renders static header and note title', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final note = appState.approvedNotesForSelectedChild.first;
      await tester.pumpWidget(_createTestWidget(SessionNoteDetailView(noteId: note.id), appState));
      await tester.pumpAndSettle();

      expect(find.text('Session Note'), findsOneWidget);
      expect(find.text('Ask the Care Team'), findsOneWidget);
    });
  });
}

