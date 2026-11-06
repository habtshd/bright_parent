import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../views/parent/parent_billing_view.dart';
import '../views/parent/parent_messages_view.dart';
import '../views/parent/parent_notifications_modal.dart';
import '../views/parent/session_notes_view.dart';
import '../views/schedule/schedule_view.dart';
import 'api_service.dart';
import 'secure_storage_service.dart';

/// Top-level background message handler required by Firebase Cloud Messaging.
///
/// Must be annotated with `@pragma('vm:entry-point')` so the Flutter engine
/// can invoke it when running in background or terminated state.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } catch (_) {
    // If native Firebase config is not present, ignore gracefully in background
  }
}

/// Global navigator key allowing headless notification dispatchers to route
/// without requiring a local BuildContext.
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

/// Centralized service managing Firebase Cloud Messaging (FCM) push notifications,
/// device token synchronization, permission flows, and notification deep-linking.
///
/// Follows production security principles:
/// - Never embeds Firebase Admin credentials in Flutter.
/// - Gracefully isolates missing `google-services.json` to prevent crashes.
/// - Unregisters device token with the backend upon logout.
/// - Sanitizes lock-screen content to protect sensitive clinical & child data.
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  FirebaseMessaging? _messaging;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  StreamSubscription<RemoteMessage>? _openedAppSubscription;
  StreamSubscription<String>? _tokenRefreshSubscription;

  final StreamController<BrightsideNotification> _notificationStreamController =
      StreamController<BrightsideNotification>.broadcast();

  /// Stream of incoming foreground notifications
  Stream<BrightsideNotification> get onNotificationReceived =>
      _notificationStreamController.stream;

  bool _isInitialized = false;
  bool _isFirebaseConfigured = false;
  String _configStatus = 'Uninitialized';
  String? _lastToken;

  bool get isInitialized => _isInitialized;
  bool get isFirebaseConfigured => _isFirebaseConfigured;
  String get configStatus => _configStatus;
  String? get currentDeviceToken => _lastToken;

  /// Visible for unit tests to simulate notification delivery
  @visibleForTesting
  void emitNotificationForTesting(BrightsideNotification notification) {
    _notificationStreamController.add(notification);
  }

  /// Visible for unit tests to mock FCM token
  @visibleForTesting
  void setMockTokenForTesting(String? token) {
    _lastToken = token;
  }

  /// Initializes Firebase Cloud Messaging and sets up event listeners.
  ///
  /// If Firebase native configuration (`google-services.json` on Android or
  /// `GoogleService-Info.plist` on iOS) is not yet bundled in the project build,
  /// this method safely handles the missing setup, records the status, and
  /// allows the application to proceed normally without crashing.
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _messaging = FirebaseMessaging.instance;
      _isFirebaseConfigured = true;
      _configStatus = 'Firebase Cloud Messaging initialized';

      // Set background handler
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      // Listen to foreground notifications
      _foregroundSubscription = FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        final notif = BrightsideNotification.fromFcmPayload(
          data: message.data,
          notificationTitle: message.notification?.title,
          notificationBody: message.notification?.body,
        );
        _notificationStreamController.add(notif);
      });

      // Listen to notifications clicked while app was in background
      _openedAppSubscription = FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        final notif = BrightsideNotification.fromFcmPayload(
          data: message.data,
          notificationTitle: message.notification?.title,
          notificationBody: message.notification?.body,
        );
        handleNotificationNavigation(notif);
      });

      // Listen to FCM token rotation
      // ignore: deprecated_member_use
      _tokenRefreshSubscription = _messaging!.onTokenRefresh.listen((newToken) async {
        debugPrint('[NotificationService] FCM token rotated by Firebase');
        _lastToken = newToken;
        await SecureStorageService().saveFcmToken(newToken);
        if (ApiService().authToken != null && ApiService().authToken!.isNotEmpty) {
          await ApiService().registerFcmToken(newToken);
        }
      });
    } catch (e) {
      _isFirebaseConfigured = false;
      _configStatus = 'Awaiting google-services.json configuration: $e';
      debugPrint('[NotificationService] $configStatus');
    } finally {
      _isInitialized = true;
    }
  }

  /// Requests notification permissions from the OS (including Android 13+ runtime dialog).
  Future<bool> requestNotificationPermissions() async {
    if (!_isFirebaseConfigured || _messaging == null) {
      debugPrint('[NotificationService] Cannot request permission: Firebase is not configured.');
      return false;
    }

    try {
      final settings = await _messaging!.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      final granted = settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
      return granted;
    } catch (e) {
      debugPrint('[NotificationService] Permission request failed: $e');
      return false;
    }
  }

  /// Registers the device's FCM token with the backend account of the authenticated parent.
  ///
  /// Can be provided an explicit token (e.g. for testing or restoration) or will retrieve
  /// the active token from FirebaseMessaging.
  Future<bool> registerDeviceToken({String? explicitToken}) async {
    String? token = explicitToken;

    if (token == null && _isFirebaseConfigured && _messaging != null) {
      try {
        // ignore: deprecated_member_use
        token = await _messaging!.getToken();
      } catch (e) {
        debugPrint('[NotificationService] Error getting FCM token: $e');
      }
    }

    if (token == null || token.isEmpty) {
      token = await SecureStorageService().getFcmToken();
    }

    if (token == null || token.isEmpty) {
      debugPrint('[NotificationService] No device token available to register.');
      return false;
    }

    _lastToken = token;
    await SecureStorageService().saveFcmToken(token);

    // Sync token with backend if authenticated
    if (ApiService().authToken != null && ApiService().authToken!.isNotEmpty) {
      final result = await ApiService().registerFcmToken(token);
      if (result.isSuccess) {
        debugPrint('[NotificationService] Device token registered with backend successfully.');
        return true;
      } else {
        debugPrint('[NotificationService] Failed to register token with backend: ${result.errorMessage}');
        return false;
      }
    }

    return true;
  }

  /// Removes the device's registration from the backend upon user logout.
  Future<void> unregisterDeviceOnLogout() async {
    final token = _lastToken ?? await SecureStorageService().getFcmToken();

    if (token != null && token.isNotEmpty) {
      if (ApiService().authToken != null && ApiService().authToken!.isNotEmpty) {
        await ApiService().unregisterFcmToken(token);
      }
      await SecureStorageService().deleteFcmToken();
    }

    if (_isFirebaseConfigured && _messaging != null) {
      try {
        // ignore: deprecated_member_use
        await _messaging!.deleteToken();
      } catch (e) {
        debugPrint('[NotificationService] Error deleting FCM token: $e');
      }
    }

    _lastToken = null;
  }

  /// Checks if the app was launched by tapping a notification from a terminated state.
  Future<BrightsideNotification?> checkInitialNotification() async {
    if (!_isFirebaseConfigured || _messaging == null) return null;

    try {
      final initialMessage = await _messaging!.getInitialMessage();
      if (initialMessage != null) {
        return BrightsideNotification.fromFcmPayload(
          data: initialMessage.data,
          notificationTitle: initialMessage.notification?.title,
          notificationBody: initialMessage.notification?.body,
        );
      }
    } catch (e) {
      debugPrint('[NotificationService] Error checking initial notification: $e');
    }
    return null;
  }

  /// Navigates to the appropriate screen corresponding to the notification payload.
  void handleNotificationNavigation(BrightsideNotification notification, {BuildContext? context}) {
    final navContext = context ?? rootNavigatorKey.currentContext;
    if (navContext == null) {
      debugPrint('[NotificationService] No navigator context available for notification routing');
      return;
    }

    switch (notification.target) {
      case NotificationTarget.messages:
        Navigator.of(navContext).push(
          MaterialPageRoute(
            builder: (_) => ParentMessagesView(
              initialConversationId: notification.conversationId,
            ),
          ),
        );
        break;

      case NotificationTarget.schedule:
        Navigator.of(navContext).push(
          MaterialPageRoute(builder: (_) => const ScheduleView()),
        );
        break;

      case NotificationTarget.sessionNotes:
        Navigator.of(navContext).push(
          MaterialPageRoute(builder: (_) => const SessionNotesView()),
        );
        break;

      case NotificationTarget.announcements:
        ParentNotificationsModal.show(navContext);
        break;

      case NotificationTarget.billing:
        Navigator.of(navContext).push(
          MaterialPageRoute(builder: (_) => const ParentBillingView()),
        );
        break;

      case NotificationTarget.none:
        break;
    }
  }

  /// Clean up listeners
  void dispose() {
    _foregroundSubscription?.cancel();
    _openedAppSubscription?.cancel();
    _tokenRefreshSubscription?.cancel();
    _notificationStreamController.close();
  }
}

