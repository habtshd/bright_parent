import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bright_parent/core/network/api_result.dart';
import 'package:bright_parent/models/models.dart';
import 'package:bright_parent/providers/app_state.dart';
import 'package:bright_parent/services/api_service.dart';
import 'package:bright_parent/services/notification_service.dart';
import 'package:bright_parent/services/secure_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });

  group('Phase 6: Notification Payload Parsing & Category Resolution', () {
    test('1. Parses Message Event into message category and messages target', () {
      final notif = BrightsideNotification.fromFcmPayload(
        data: {
          'type': 'MESSAGE',
          'conversationId': 'conv_sarah_001',
          'relatedObjectId': 'conv_sarah_001',
          'url': '/messages',
        },
        notificationTitle: 'Dr. Sarah Mitchell',
        notificationBody: 'Good morning! Eden made great progress requesting with PECS cards today.',
      );

      expect(notif.category, equals(NotificationCategory.message));
      expect(notif.target, equals(NotificationTarget.messages));
      expect(notif.conversationId, equals('conv_sarah_001'));
      expect(notif.displayTitle, equals('Dr. Sarah Mitchell'));
      // Lock screen privacy mask
      expect(notif.lockScreenTitle, equals('Brightside Care Team'));
      expect(notif.lockScreenBody, equals('You have a new message from the care team.'));
    });

    test('2. Parses Schedule / Appointment Event into schedule category and target', () {
      final notif = BrightsideNotification.fromFcmPayload(
        data: {
          'type': 'SESSION',
          'sessionId': 'sess_speech_882',
          'relatedObjectId': 'sess_speech_882',
        },
        notificationTitle: 'Session Confirmed',
        notificationBody: 'Speech & Language session confirmed for Tuesday at 9:00 AM.',
      );

      expect(notif.category, equals(NotificationCategory.schedule));
      expect(notif.target, equals(NotificationTarget.schedule));
      expect(notif.sessionId, equals('sess_speech_882'));
      expect(notif.lockScreenTitle, equals('Brightside Schedule'));
      expect(notif.lockScreenBody, equals('An upcoming therapy appointment or schedule update is available.'));
    });

    test('3. Parses Progress Report Event into report category and sessionNotes target', () {
      final notif = BrightsideNotification.fromFcmPayload(
        data: {
          'type': 'REPORT',
          'reportId': 'rep_eval_994',
          'relatedObjectId': 'rep_eval_994',
        },
        notificationTitle: 'New Clinical Report Published',
        notificationBody: 'Lead Clinician has approved the weekly progress evaluation.',
      );

      expect(notif.category, equals(NotificationCategory.report));
      expect(notif.target, equals(NotificationTarget.sessionNotes));
      expect(notif.reportId, equals('rep_eval_994'));
      expect(notif.lockScreenTitle, equals('Brightside Progress Update'));
      expect(notif.lockScreenBody, equals('A clinical session note or progress summary has been published.'));
    });

    test('4. Parses Center Announcement Event into announcement category and target', () {
      final notif = BrightsideNotification.fromFcmPayload(
        data: {
          'type': 'ANNOUNCEMENT',
          'announcementId': 'ann_center_holiday_2026',
        },
        notificationTitle: 'Center Holiday Schedule',
        notificationBody: 'Brightside Educational Center will observe Meskel holiday next week.',
      );

      expect(notif.category, equals(NotificationCategory.announcement));
      expect(notif.target, equals(NotificationTarget.announcements));
      expect(notif.announcementId, equals('ann_center_holiday_2026'));
      expect(notif.lockScreenTitle, equals('Brightside Announcement'));
      expect(notif.displayTitle, equals('Center Holiday Schedule'));
    });

    test('5. Parses Payment Confirmation Event into payment category and billing target', () {
      final notif = BrightsideNotification.fromFcmPayload(
        data: {
          'type': 'PAYMENT',
          'invoiceId': 'inv_july_2026',
          'txRef': 'CHP_TXN_VERIFIED_771',
        },
        notificationTitle: 'Payment Received',
        notificationBody: 'Invoice #INV-2026-0048 of 4,500.00 ETB has been confirmed via Chapa.',
      );

      expect(notif.category, equals(NotificationCategory.payment));
      expect(notif.target, equals(NotificationTarget.billing));
      expect(notif.invoiceId, equals('inv_july_2026'));
      expect(notif.txRef, equals('CHP_TXN_VERIFIED_771'));
      expect(notif.lockScreenTitle, equals('Brightside Billing'));
      expect(notif.lockScreenBody, equals('Your payment or invoice status has been updated.'));
    });
  });

  group('Phase 6: Lock Screen Privacy & Diagnostic Protection', () {
    test('Ensures sensitive child medical/therapy diagnosis is masked on lock screen', () {
      final notifWithSensitiveData = BrightsideNotification.fromFcmPayload(
        data: {
          'type': 'REPORT',
          'reportId': 'rep_confidential_12',
          'sensitiveDiagnosis': 'ASD Level 2 with severe receptive language delay',
          'clinicalNotes': 'Child displayed 4 tantrums during transition from tablet',
        },
        notificationTitle: 'Confidential Diagnosis & Tantrum Frequency Report',
        notificationBody: 'Child diagnosed with ASD Level 2. Receptive scores 42/100.',
      );

      // Lock screen must strictly mask this information
      expect(notifWithSensitiveData.lockScreenTitle, equals('Brightside Progress Update'));
      expect(notifWithSensitiveData.lockScreenBody, isNot(contains('ASD')));
      expect(notifWithSensitiveData.lockScreenBody, isNot(contains('tantrum')));
      expect(notifWithSensitiveData.lockScreenBody, isNot(contains('Receptive')));
      expect(
        notifWithSensitiveData.lockScreenBody,
        equals('A clinical session note or progress summary has been published.'),
      );
    });
  });

  group('Phase 6: Backend Device Token API Contracts', () {
    test('1. registerFcmToken calls POST /api/users/me/fcm-token with fcmToken and Bearer header', () async {
      String? capturedPath;
      String? capturedMethod;
      String? capturedBody;
      String? capturedAuth;

      final mockClient = MockClient((request) async {
        capturedPath = request.url.path;
        capturedMethod = request.method;
        capturedBody = request.body;
        capturedAuth = request.headers['Authorization'];

        return http.Response(
          jsonEncode({'message': 'Token saved', 'tokenCount': 1}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final api = ApiService();
      api.setMockClient(mockClient);
      api.setAuthToken('mock_jwt_access_token');

      final result = await api.registerFcmToken('fcm_device_token_xyz_998');

      expect(result.isSuccess, isTrue);
      expect(capturedPath, contains('users/me/fcm-token'));
      expect(capturedMethod, equals('POST'));
      expect(capturedAuth, equals('Bearer mock_jwt_access_token'));

      final bodyMap = jsonDecode(capturedBody!) as Map<String, dynamic>;
      expect(bodyMap['fcmToken'], equals('fcm_device_token_xyz_998'));
    });

    test('2. unregisterFcmToken calls DELETE /api/users/me/fcm-token on logout', () async {
      String? capturedPath;
      String? capturedMethod;
      String? capturedBody;

      final mockClient = MockClient((request) async {
        capturedPath = request.url.path;
        capturedMethod = request.method;
        capturedBody = request.body;

        return http.Response(
          jsonEncode({'message': 'Token removed'}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final api = ApiService();
      api.setMockClient(mockClient);
      api.setAuthToken('mock_jwt_access_token');

      final result = await api.unregisterFcmToken('fcm_device_token_xyz_998');

      expect(result.isSuccess, isTrue);
      expect(capturedPath, contains('users/me/fcm-token'));
      expect(capturedMethod, equals('DELETE'));

      final bodyMap = jsonDecode(capturedBody!) as Map<String, dynamic>;
      expect(bodyMap['fcmToken'], equals('fcm_device_token_xyz_998'));
    });

    test('3. sendTestPushNotification calls POST /api/users/me/test-push', () async {
      String? capturedPath;
      String? capturedMethod;

      final mockClient = MockClient((request) async {
        capturedPath = request.url.path;
        capturedMethod = request.method;

        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Test push notification dispatched successfully!',
            'deviceCount': 1,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final api = ApiService();
      api.setMockClient(mockClient);
      api.setAuthToken('mock_jwt_access_token');

      final result = await api.sendTestPushNotification();

      expect(result.isSuccess, isTrue);
      expect(capturedPath, contains('users/me/test-push'));
      expect(capturedMethod, equals('POST'));
      expect(result.data?['deviceCount'], equals(1));
    });

    test('4. registerFcmToken rejects empty token with 400 badRequest', () async {
      final api = ApiService();
      final result = await api.registerFcmToken('   ');

      expect(result.isFailure, isTrue);
      expect(result.errorType, equals(ApiErrorType.badRequest));
      expect(result.statusCode, equals(400));
    });
  });

  group('Phase 6: AppState Push Notification Lifecycle & Stream Updates', () {
    test('1. Incoming push notification stream appends to notifications and updates unread badge', () async {
      final appState = AppState();
      final initialUnread = appState.unreadNotificationCount;

      final testNotif = BrightsideNotification.fromFcmPayload(
        data: {
          'id': 'notif_live_stream_001',
          'type': 'REPORT',
          'reportId': 'rep_realtime_44',
        },
        notificationTitle: 'Session Note Ready',
        notificationBody: 'New OT progress notes are available.',
      );

      NotificationService().emitNotificationForTesting(testNotif);

      // Wait a microtask for stream delivery
      await Future.delayed(const Duration(milliseconds: 20));

      expect(appState.lastNotification, isNotNull);
      expect(appState.lastNotification?.id, equals('notif_live_stream_001'));
      expect(appState.unreadNotificationCount, equals(initialUnread + 1));
      expect(appState.notifications.first.id, equals('notif_live_stream_001'));

      // Marking all notifications as read clears unread badge
      appState.clearUnreadNotifications();
      expect(appState.unreadNotificationCount, equals(0));
    });

    test('2. Logout unregisters FCM token and wipes notification state', () async {
      final appState = AppState();
      await SecureStorageService().saveFcmToken('active_parent_device_fcm_token');

      // Setup mock API client to catch delete
      bool deleteCalled = false;
      final mockClient = MockClient((request) async {
        if (request.method == 'DELETE' && request.url.path.contains('fcm-token')) {
          deleteCalled = true;
          return http.Response(jsonEncode({'message': 'Token removed'}), 200);
        }
        return http.Response(jsonEncode({}), 200);
      });
      ApiService().setMockClient(mockClient);
      ApiService().setAuthToken('active_token');

      await appState.logout();

      expect(deleteCalled, isTrue);
      expect(await SecureStorageService().getFcmToken(), isNull);
      expect(appState.lastNotification, isNull);
      expect(appState.unreadNotificationCount, equals(0));
    });

    test('3. Graceful handling when Firebase configuration is uninitialized', () async {
      final service = NotificationService();
      await service.initialize();
      expect(service.isInitialized, isTrue);
      // Since google-services.json is not bundled in test environment, it safely reports status
      expect(service.configStatus, isNotEmpty);
    });
  });
}

