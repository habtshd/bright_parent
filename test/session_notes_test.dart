import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bright_parent/providers/app_state.dart';
import 'package:bright_parent/views/parent/session_notes_view.dart';
import 'package:bright_parent/views/parent/session_note_detail_view.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });

  group('Session Notes AppState & Business Logic Tests', () {
    test('Unconnected state shows hasChild as false and empty approved notes', () {
      final appState = AppState();
      expect(appState.hasChild, isFalse);
      expect(appState.approvedNotesForSelectedChild, isEmpty);
    });

    test('loadDemoFamily populates approved notes for selected child', () {
      final appState = AppState();
      appState.loadDemoFamily();

      expect(appState.hasChild, isTrue);
      expect(appState.approvedNotesForSelectedChild, isNotEmpty);
      expect(appState.approvedNotesForSelectedChild.every((n) => n.parentVisible), isTrue);
    });

    test('Home practice checklist toggling and completion calculations work accurately', () {
      final appState = AppState();
      appState.loadDemoFamily();

      final note = appState.sessionNotes.first;
      final recommendations = note.parentRecommendations;
      expect(recommendations, isNotEmpty);

      final rec1 = recommendations.first;
      expect(appState.isHomePracticeChecked(note.id, rec1), isFalse);
      expect(appState.getCompletedHomePracticeCount(note.id, recommendations), 0);

      // Check first item
      appState.toggleHomePracticeChecked(note.id, rec1);
      expect(appState.isHomePracticeChecked(note.id, rec1), isTrue);
      expect(appState.getCompletedHomePracticeCount(note.id, recommendations), 1);

      // Uncheck item
      appState.toggleHomePracticeChecked(note.id, rec1);
      expect(appState.isHomePracticeChecked(note.id, rec1), isFalse);
      expect(appState.getCompletedHomePracticeCount(note.id, recommendations), 0);
    });

    test('Parent inquiry / feedback submission correctly updates note feedback thread', () {
      final appState = AppState();
      appState.loadDemoFamily();

      final note = appState.sessionNotes.first;
      final initialCount = note.feedbackList.length;

      appState.addSessionFeedback(
        sessionNoteId: note.id,
        sectionKey: 'Home Practice & Exercises',
        feedbackText: 'How many minutes per day should we practice?',
      );

      final updatedNote = appState.sessionNotes.firstWhere((n) => n.id == note.id);
      expect(updatedNote.feedbackList.length, initialCount + 1);
      expect(updatedNote.feedbackList.first.feedbackText, 'How many minutes per day should we practice?');
      expect(updatedNote.feedbackList.first.sectionKey, 'Home Practice & Exercises');
    });
  });

  group('Session Notes UI Widget Tests', () {
    testWidgets('SessionNotesView shows empty state when no child is connected', (WidgetTester tester) async {
      final appState = AppState();

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: appState,
          child: const MaterialApp(
            home: SessionNotesView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No Reports Available'), findsOneWidget);
      expect(find.text('Refresh'), findsOneWidget);
    });

    testWidgets('SessionNotesView renders header, filter chips, and reports info cards', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final appState = AppState();
      appState.loadDemoFamily();

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: appState,
          child: const MaterialApp(
            home: SessionNotesView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Header title
      expect(find.text('Session Notes'), findsOneWidget);

      // Filter chips
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Monthly'), findsOneWidget);
      expect(find.text('Sessions'), findsOneWidget);
      expect(find.text('Assess'), findsOneWidget);

      // Empty reports state
      expect(find.text('No reports yet'), findsOneWidget);
      expect(find.text("What you'll receive"), findsOneWidget);
      expect(find.text('Monthly progress report'), findsOneWidget);
      expect(find.text('Session notes and reviews'), findsOneWidget);
      expect(find.text('Assessments and goal reports'), findsOneWidget);

      // Switch to Sessions tab to verify session notes display
      await tester.tap(find.text('Sessions'));
      await tester.pumpAndSettle();

      expect(find.text('View →'), findsWidgets);
    });

    testWidgets('SessionNoteDetailView renders both Family and Clinical perspectives', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final appState = AppState();
      appState.loadDemoFamily();
      final noteId = appState.sessionNotes.first.id;

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: appState,
          child: MaterialApp(
            home: SessionNoteDetailView(noteId: noteId),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Family view contents
      expect(find.text('Family Guide'), findsOneWidget);
      expect(find.text('Clinical Data'), findsOneWidget);
      expect(find.text('Session Overview'), findsOneWidget);
      expect(find.text('Practice At Home'), findsOneWidget);

      // Switch to Clinical view
      await tester.tap(find.text('Clinical Data'));
      await tester.pumpAndSettle();

      expect(find.text('Clinical Metrics'), findsOneWidget);
      expect(find.text('Prompt Distribution'), findsOneWidget);
      expect(find.text('Discrete Trial Narrative'), findsOneWidget);
    });
  });
}
