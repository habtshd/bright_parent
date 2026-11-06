import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bright_parent/providers/app_state.dart';
import 'package:bright_parent/services/speech_audio_service.dart';
import 'package:bright_parent/views/parent/parent_speech_practice_view.dart';
import 'package:bright_parent/views/parent/parent_video_modeling_view.dart';
import 'package:bright_parent/widgets/clinical_video_player.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });

  group('Phase 7: SpeechAudioService & AAC Audio Modeling', () {
    test('1. SpeechAudioService starts idle and manages clean state transitions', () async {
      final service = SpeechAudioService();
      expect(service.playbackState, equals(AudioPlaybackState.idle));
      expect(service.currentlyPlayingWordId, isNull);

      // Stop on idle should succeed safely
      await service.stop();
      expect(service.playbackState, equals(AudioPlaybackState.idle));
    });

    test('2. SpeechAudioService speakWord simulates/handles playback and mutual exclusion', () async {
      final service = SpeechAudioService();

      // Trigger English word playback
      final success = await service.speakWord(
        id: 'v_train',
        text: 'Train',
        language: 'en-US',
      );

      expect(success, isTrue);
      // After completion, returns to idle
      expect(service.playbackState, equals(AudioPlaybackState.idle));
      expect(service.currentlyPlayingWordId, isNull);
    });

    test('3. SpeechAudioService handles unsupported language gracefully without crashing', () async {
      final service = SpeechAudioService();

      // When Amharic is queried without installed native voice:
      if (!service.isAmharicSupported) {
        final success = await service.speakWord(
          id: 'v_train_am',
          text: 'ባቡር',
          language: 'am-ET',
        );
        expect(success, isFalse);
        expect(service.playbackState, equals(AudioPlaybackState.idle));
      }
    });
  });

  group('Phase 7: AppState Persistence for Speech & Video Modeling', () {
    test('4. Toggles and tracks practiced speech words in AppState', () {
      final appState = AppState();
      expect(appState.isSpeechWordPracticed('v_1'), isFalse);
      expect(appState.practicedSpeechWordIds, isEmpty);

      // Mark practiced
      appState.toggleSpeechWordPracticed('v_1');
      expect(appState.isSpeechWordPracticed('v_1'), isTrue);
      expect(appState.practicedSpeechWordIds.contains('v_1'), isTrue);

      // Mark second word
      appState.toggleSpeechWordPracticed('v_2');
      expect(appState.practicedSpeechWordIds.length, equals(2));

      // Unmark first word
      appState.toggleSpeechWordPracticed('v_1');
      expect(appState.isSpeechWordPracticed('v_1'), isFalse);
      expect(appState.practicedSpeechWordIds.length, equals(1));
    });

    test('5. Toggles and tracks practiced and bookmarked video guides in AppState', () {
      final appState = AppState();
      expect(appState.isVideoGuidePracticed('guide_1'), isFalse);
      expect(appState.isVideoGuideBookmarked('guide_1'), isFalse);

      // Mark practiced
      appState.toggleVideoGuidePracticed('guide_1');
      expect(appState.isVideoGuidePracticed('guide_1'), isTrue);
      expect(appState.practicedVideoGuideIds.contains('guide_1'), isTrue);

      // Bookmark guide
      appState.toggleVideoGuideBookmarked('guide_1');
      expect(appState.isVideoGuideBookmarked('guide_1'), isTrue);
      expect(appState.bookmarkedVideoGuideIds.contains('guide_1'), isTrue);

      // Toggle bookmark off
      appState.toggleVideoGuideBookmarked('guide_1');
      expect(appState.isVideoGuideBookmarked('guide_1'), isFalse);
    });
  });

  group('Phase 7: Widget Integration & Screen Rendering', () {
    testWidgets('6. ParentSpeechPracticeView renders words, categories, and progress', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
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

      // Header & Overline
      expect(find.text('Speech & AAC'), findsOneWidget);
      expect(find.text('AT-HOME LEARNING'), findsOneWidget);
      expect(find.text('Little words.\nBig moments.'), findsOneWidget);
      expect(find.text("TODAY'S FOCUS"), findsOneWidget);

      // Category filters
      expect(find.text('All words'), findsOneWidget);
      expect(find.text('Toys & play'), findsOneWidget);
      expect(find.text('Mealtime'), findsOneWidget);
      expect(find.text('Everyday'), findsOneWidget);

      // Vocabulary words & Amharic translations
      expect(find.text('Train'), findsOneWidget);
      expect(find.text('ባቡር'), findsOneWidget);
      expect(find.text('More'), findsOneWidget);
      expect(find.text('ተጨማሪ'), findsOneWidget);

      // Mark practiced button
      final markPracticedButtons = find.text('Mark practiced');
      expect(markPracticedButtons, findsWidgets);

      // Tap first mark practiced button
      await tester.tap(markPracticedButtons.first);
      await tester.pumpAndSettle();

      expect(appState.practicedSpeechWordIds.length, equals(1));
      expect(find.text('Practiced'), findsOneWidget);
    });

    testWidgets('7. ParentVideoModelingView renders exact layout matching reference', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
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

      // Top title & brand tagline matching user screenshot
      expect(find.text('Video guides'), findsOneWidget);
      expect(find.text('BRIGHTSIDE • HOME SUPPORT'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) => w is RichText && w.text.toPlainText().contains('Learn. Practice.'),
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is RichText && w.text.toPlainText().contains('Grow together.'),
        ),
        findsOneWidget,
      );

      // Today's practice card
      expect(find.text("Today's practice"), findsOneWidget);
      expect(find.text('0 of 3 guides practiced'), findsOneWidget);
      expect(find.text('0/3'), findsOneWidget);

      // Featured guide card
      expect(find.text('Featured guide'), findsOneWidget);
      expect(find.text('PECS Picture Exchange Routine'), findsWidgets);
      expect(find.text('4:15'), findsWidgets);
      expect(find.text('Open guide'), findsOneWidget);

      // Category filters
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Speech'), findsOneWidget);
      expect(find.text('Daily routines'), findsWidgets);
      expect(find.text('Occupational'), findsOneWidget);

      // Guide list items
      expect(find.text('Smooth Transition Countdown'), findsOneWidget);
      expect(find.text('Calm-Down Corner & Breathing'), findsOneWidget);
    });

    testWidgets('8. Opens guide detail modal with clinical instructions and practice toggle', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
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

      // Tap "Open guide"
      await tester.tap(find.text('Open guide'));
      await tester.pumpAndSettle();

      // Modal content verified
      expect(find.text('CLINICIAN GUIDANCE'), findsOneWidget);
      expect(find.text('Step-by-step practice'), findsOneWidget);
      expect(find.text('Mark as Practiced Today'), findsOneWidget);

      // Tap "Mark as Practiced Today"
      await tester.tap(find.text('Mark as Practiced Today'));
      await tester.pumpAndSettle();

      expect(appState.isVideoGuidePracticed('guide_1'), isTrue);
      expect(find.text('Marked as Practiced'), findsOneWidget);
    });

    testWidgets('9. ClinicalVideoPlayer widget renders and handles error/loading safely', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ClinicalVideoPlayer(
              videoUrl: 'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
            ),
          ),
        ),
      );
      // Wait for initial render without throwing
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(ClinicalVideoPlayer), findsOneWidget);
    });
  });
}
