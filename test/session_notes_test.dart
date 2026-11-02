import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:bright_parent/providers/app_state.dart';
import 'package:bright_parent/views/parent/session_notes_view.dart';
import 'package:bright_parent/views/parent/session_note_detail_view.dart';

void main() {
  group('Session Notes Business Logic & AppState Tests', () {
    late AppState appState;

    setUp(() {
      appState = AppState();
    });

    test('AppState has initial approved notes for selected child', () {
      expect(appState.hasChild, isTrue);
      final notes = appState.approvedNotesForSelectedChild;
      expect(notes, isNotEmpty);
      expect(notes.every((n) => n.parentVisible), isTrue);
    });

    test('Home practice checklist toggles and calculates completion rate correctly', () {
      final note = appState.sessionNotes.first;
      final recommendations = note.parentRecommendations;
      expect(recommendations, isNotEmpty);

      final rec1 = recommendations.first;
      expect(appState.isHomePracticeChecked(note.id, rec1), isFalse);
      expect(appState.getCompletedHomePracticeCount(note.id, recommendations), 0);

      // Toggle first item
      appState.toggleHomePracticeChecked(note.id, rec1);
      expect(appState.isHomePracticeChecked(note.id, rec1), isTrue);
      expect(appState.getCompletedHomePracticeCount(note.id, recommendations), 1);

      // Toggle back
      appState.toggleHomePracticeChecked(note.id, rec1);
      expect(appState.isHomePracticeChecked(note.id, rec1), isFalse);
      expect(appState.getCompletedHomePracticeCount(note.id, recommendations), 0);
    });

    test('Parent feedback / questions can be submitted on a session note', () {
      final note = appState.sessionNotes.first;
      final initialCount = note.feedbackList.length;

      appState.addSessionFeedback(
        sessionNoteId: note.id,
        sectionKey: 'Home Practice & Exercises',
        feedbackText: 'How many minutes per day should we practice?',
      );

      final updatedNote = appState.sessionNotes.firstWhere((n) => n.id == note.id);
      expect(updatedNote.feedbackList.length, initialCount + 1);
      expect(updatedNote.feedbackList.last.feedbackText, 'How many minutes per day should we practice?');
      expect(updatedNote.feedbackList.last.status, 'pending');
    });
  });

  group('Session Notes UI Widget Tests', () {
    testWidgets('SessionNotesView renders header, search, filter chips and note cards', (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => AppState(),
          child: const MaterialApp(
            home: SessionNotesView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Header & Stats
      expect(find.text('Session Notes'), findsOneWidget);
      expect(find.text('Reports'), findsOneWidget);
      expect(find.text('Improved'), findsOneWidget);

      // Verify Filter Chips
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Speech'), findsOneWidget);
      expect(find.text('ABA'), findsOneWidget);
      expect(find.text('OT'), findsOneWidget);

      // Verify at least one card's view button is present
      expect(find.text('View →'), findsWidgets);
    });

    testWidgets('SessionNoteDetailView switches between Family and Clinical perspectives', (WidgetTester tester) async {
      final appState = AppState();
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

      // Initial Family perspective
      expect(find.text('Family Guide'), findsOneWidget);
      expect(find.text('Clinical Data'), findsOneWidget);
      expect(find.text('Session Overview'), findsOneWidget);
      expect(find.text('Practice At Home'), findsOneWidget);

      // Switch to Clinical perspective
      await tester.tap(find.text('Clinical Data'));
      await tester.pumpAndSettle();

      expect(find.text('Clinical Metrics'), findsOneWidget);
      expect(find.text('Prompt Distribution'), findsOneWidget);
      expect(find.text('Discrete Trial Narrative'), findsOneWidget);
    });
  });
}
