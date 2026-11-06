import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:bright_parent/core/config/api_config.dart';
import 'package:bright_parent/core/network/api_result.dart';
import 'package:bright_parent/providers/app_state.dart';
import 'package:bright_parent/services/api_service.dart';
import 'package:bright_parent/services/biometric_service.dart';
import 'package:bright_parent/services/secure_storage_service.dart';

/// Helper to forge test JWT tokens with specific expiration timestamps
String _forgeTestJwt({required int expSeconds}) {
  final header = base64Url.encode(utf8.encode(jsonEncode({'alg': 'HS256', 'typ': 'JWT'}))).replaceAll('=', '');
  final payload = base64Url.encode(utf8.encode(jsonEncode({
    'id': 'parent_test_123',
    'email': 'parent@brightside.org',
    'role': 'PARENT',
    'exp': expSeconds,
  }))).replaceAll('=', '');
  return '$header.$payload.mock_signature_for_test';
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    ApiService().clearSession();
    ApiConfig.setRuntimeBaseUrl(null);
  });

  tearDown(() {
    ApiService().clearSession();
    ApiConfig.setRuntimeBaseUrl(null);
  });

  group('Phase 2: Secure Authentication & Session Management Tests', () {
    // ── 1. Valid Login Flow ───────────────────────────────────────────
    test('1. Valid Login saves tokens to Secure Storage and authenticates AppState', () async {
      final validFutureExp = (DateTime.now().millisecondsSinceEpoch ~/ 1000) + 3600; // 1 hr in future
      final mockAccessToken = _forgeTestJwt(expSeconds: validFutureExp);
      const mockRefreshToken = 'mock_refresh_token_abc';

      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/auth/login')) {
          return http.Response(
            jsonEncode({
              'token': mockAccessToken,
              'refreshToken': mockRefreshToken,
              'user': {
                'id': 'p_444',
                'fullName': 'Abebe Kebede',
                'email': 'abebe@brightside.org',
                'role': 'PARENT',
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.endsWith('/parent-portal/dashboard')) {
          return http.Response(
            jsonEncode({
              'parentName': 'Abebe Kebede',
              'children': [
                {
                  'id': 's_100',
                  'fullName': 'Liya Abebe',
                  'studentCode': 'BR-0100',
                  'avatarCode': 'F1',
                  'dob': '2019-04-10',
                  'enrollmentStatus': 'Active',
                  'weeklyFrequency': '4 sessions / week',
                }
              ],
              'metrics': {'speechProgress': 88, 'sessionsCompleted': 12},
              'quickNotes': [],
              'recentBadges': [],
              'upcomingAppointments': [],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('{"error":"Not Found"}', 404);
      });

      ApiService().setMockClient(mockClient);

      final appState = AppState();
      expect(appState.isAuthenticated, isFalse);

      final loginSuccess = await appState.login('abebe@brightside.org', 'ValidPass2026!');
      expect(loginSuccess, isTrue);
      expect(appState.isAuthenticated, isTrue);
      expect(appState.parentName, 'Abebe Kebede');
      expect(appState.parentEmail, 'abebe@brightside.org');

      // Verify tokens stored securely in SecureStorageService (not plaintext SharedPreferences)
      final storedAccessToken = await SecureStorageService().getAuthToken();
      final storedRefreshToken = await SecureStorageService().getRefreshToken();
      expect(storedAccessToken, equals(mockAccessToken));
      expect(storedRefreshToken, equals(mockRefreshToken));

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('auth_token'), isNull, reason: 'No plaintext token must reside in SharedPreferences');
    });

    // ── 2. Invalid Credentials Flow ───────────────────────────────────
    test('2. Invalid Credentials (HTTP 401) fails securely without authenticating', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'error': 'Invalid email/phone or password'}),
          401,
          headers: {'content-type': 'application/json'},
        );
      });

      ApiService().setMockClient(mockClient);

      final appState = AppState();
      final loginSuccess = await appState.login('wrong@brightside.org', 'wrongpass');

      expect(loginSuccess, isFalse);
      expect(appState.isAuthenticated, isFalse);
      expect(appState.apiError, isNotNull);
      expect(appState.lastErrorType, ApiErrorType.unauthorized);

      final storedAccessToken = await SecureStorageService().getAuthToken();
      expect(storedAccessToken, isNull);
    });

    // ── 3. Server Unavailable / Network Failure Flow ─────────────────
    test('3. Server Unavailable (HTTP 503) or offline strictly blocks login bypass', () async {
      final mockClient = MockClient((request) async {
        throw const SocketException('Connection refused');
      });

      ApiService().setMockClient(mockClient);

      final appState = AppState();
      final loginSuccess = await appState.login('parent@brightside.org', 'Pass123!');

      // Crucial: Must NEVER fall back to demo mode or grant bypass
      expect(loginSuccess, isFalse);
      expect(appState.isAuthenticated, isFalse);
      expect(appState.hasNetworkError, isTrue);
      expect(appState.networkState, NetworkState.noInternet);
    });

    // ── 4. Token Expiration & Refresh Mechanism ───────────────────────
    test('4. Token Expiration detection and proactive renewal via POST /auth/refresh', () async {
      final expiredPastExp = (DateTime.now().millisecondsSinceEpoch ~/ 1000) - 300; // Expired 5 mins ago
      final expiredToken = _forgeTestJwt(expSeconds: expiredPastExp);

      final renewedFutureExp = (DateTime.now().millisecondsSinceEpoch ~/ 1000) + 7200; // 2 hrs future
      final renewedToken = _forgeTestJwt(expSeconds: renewedFutureExp);

      // Verify JWT expiration parser
      expect(ApiService.isTokenExpired(expiredToken), isTrue);
      expect(ApiService.isTokenExpired(renewedToken), isFalse);

      bool refreshCalled = false;
      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/auth/refresh')) {
          refreshCalled = true;
          final body = jsonDecode(request.body);
          if (body['refreshToken'] == 'valid_refresh_123') {
            return http.Response(
              jsonEncode({
                'token': renewedToken,
                'refreshToken': 'new_refresh_456',
                'user': {'id': 'p_444', 'name': 'Abebe'},
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response(jsonEncode({'error': 'Invalid refresh token'}), 401);
        }

        if (request.url.path.endsWith('/parent-portal/dashboard')) {
          // If bearer token is renewedToken, respond 200, else 401
          final authHeader = request.headers['Authorization'] ?? '';
          if (authHeader.contains(renewedToken)) {
            return http.Response(
              jsonEncode({
                'parentName': 'Abebe',
                'children': [],
                'metrics': {},
                'quickNotes': [],
                'recentBadges': [],
                'upcomingAppointments': [],
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response(jsonEncode({'error': 'Token expired'}), 401);
        }

        return http.Response('{"error":"Not Found"}', 404);
      });

      ApiService().setMockClient(mockClient);
      ApiService().setAuthToken(expiredToken);
      ApiService().setRefreshToken('valid_refresh_123');

      // Calling dashboard will get 401, auto-invoke /auth/refresh, then retry with renewedToken
      final result = await ApiService().getParentDashboard();
      expect(refreshCalled, isTrue);
      expect(result.isSuccess, isTrue);
      expect(ApiService().authToken, equals(renewedToken));
    });

    // ── 5. App Restart & Session Restoration ──────────────────────────
    test('5. App Restart restores session from SecureStorageService and migrates legacy tokens', () async {
      // Setup legacy token in SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final validFutureExp = (DateTime.now().millisecondsSinceEpoch ~/ 1000) + 3600;
      final legacyValidToken = _forgeTestJwt(expSeconds: validFutureExp);
      await prefs.setString('auth_token', legacyValidToken);

      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/parent-portal/dashboard')) {
          return http.Response(
            jsonEncode({
              'parentName': 'Legacy Parent',
              'children': [],
              'metrics': {},
              'quickNotes': [],
              'recentBadges': [],
              'upcomingAppointments': [],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('{"error":"Not Found"}', 404);
      });

      ApiService().setMockClient(mockClient);

      final appState = AppState();
      final restored = await appState.restoreSession();

      expect(restored, isTrue);
      expect(appState.isAuthenticated, isTrue);

      // Verify migration: legacy SharedPreferences token wiped, now in SecureStorageService
      expect(prefs.getString('auth_token'), isNull);
      final secureToken = await SecureStorageService().getAuthToken();
      expect(secureToken, equals(legacyValidToken));
    });

    // ── 6. Logout & Sensitive Clinical Data Purge ─────────────────────
    test('6. Logout purges all authentication tokens, cached clinical state, and private data', () async {
      final validFutureExp = (DateTime.now().millisecondsSinceEpoch ~/ 1000) + 3600;
      final token = _forgeTestJwt(expSeconds: validFutureExp);
      await SecureStorageService().saveAuthTokens(token: token, refreshToken: 'refresh_xyz');
      await SecureStorageService().saveParentProfile(id: 'p_99', name: 'Almaz', email: 'almaz@brightside.org');

      final appState = AppState();
      appState.loadDemoFamily(); // Populate state with students and session notes

      expect(appState.hasChild, isTrue);
      expect(appState.students, isNotEmpty);
      expect(appState.sessionNotes, isNotEmpty);

      // Perform Logout
      await appState.logout();

      // State assertions
      expect(appState.isAuthenticated, isFalse);
      expect(appState.parentName, isEmpty);
      expect(appState.parentEmail, isEmpty);
      expect(appState.students, isEmpty);
      expect(appState.hasChild, isFalse);
      expect(appState.sessionNotes, isEmpty);
      expect(appState.carePlanGoals, isEmpty);
      expect(appState.sessions, isEmpty);
      expect(appState.dashboardData, isNull);

      // Secure storage assertions
      expect(await SecureStorageService().getAuthToken(), isNull);
      expect(await SecureStorageService().getRefreshToken(), isNull);
      expect(await SecureStorageService().getParentProfile(), isNull);
    });

    // ── 7. Unauthorized Data Access & Isolation ───────────────────────
    test('7. Unauthorized API calls return 401 error and trigger session termination', () async {
      bool sessionExpiredFired = false;
      ApiService().onSessionExpired = () {
        sessionExpiredFired = true;
      };

      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'error': 'Unauthorized - Parent session invalid'}),
          401,
          headers: {'content-type': 'application/json'},
        );
      });

      ApiService().setMockClient(mockClient);
      // Valid-looking token locally, but rejected by server as revoked/unauthorized
      ApiService().setAuthToken('mock_revoked_token');
      // No refresh token available to renew
      ApiService().setRefreshToken(null);

      final result = await ApiService().getParentDashboard();
      expect(result.isFailure, isTrue);
      expect(result.errorType, ApiErrorType.unauthorized);
      expect(sessionExpiredFired, isTrue);
    });

    // ── 8. Account Switching Isolation ────────────────────────────────
    test('8. Account Switching cleanly separates Parent A and Parent B data', () async {
      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/auth/login')) {
          final body = jsonDecode(request.body);
          final email = body['email'] ?? body['identifier'];
          final exp = (DateTime.now().millisecondsSinceEpoch ~/ 1000) + 3600;
          if (email == 'parentA@brightside.org') {
            return http.Response(
              jsonEncode({
                'token': _forgeTestJwt(expSeconds: exp),
                'user': {'id': 'p_A', 'fullName': 'Parent A', 'email': 'parentA@brightside.org', 'role': 'PARENT'},
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          } else if (email == 'parentB@brightside.org') {
            return http.Response(
              jsonEncode({
                'token': _forgeTestJwt(expSeconds: exp),
                'user': {'id': 'p_B', 'fullName': 'Parent B', 'email': 'parentB@brightside.org', 'role': 'PARENT'},
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
        }

        if (request.url.path.endsWith('/parent-portal/dashboard')) {
          final auth = request.headers['Authorization'] ?? '';
          if (auth.isNotEmpty) {
            return http.Response(
              jsonEncode({
                'parentName': auth.contains('parentA') ? 'Parent A' : 'Parent B',
                'children': [],
                'metrics': {},
                'quickNotes': [],
                'recentBadges': [],
                'upcomingAppointments': [],
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
        }
        return http.Response('{"error":"Not Found"}', 404);
      });

      ApiService().setMockClient(mockClient);

      final appState = AppState();

      // Login as Parent A
      await appState.login('parentA@brightside.org', 'SecretA!');
      expect(appState.parentName, 'Parent A');
      expect(appState.parentEmail, 'parentA@brightside.org');

      // Logout Parent A
      await appState.logout();
      expect(appState.parentName, isEmpty);
      expect(appState.parentEmail, isEmpty);

      // Login as Parent B
      await appState.login('parentB@brightside.org', 'SecretB!');
      expect(appState.parentName, 'Parent B');
      expect(appState.parentEmail, 'parentB@brightside.org');
    });

    // ── 9. Biometrics Preference Toggle & Service ─────────────────────
    test('9. Biometric preferences are securely persisted and queried', () async {
      expect(await SecureStorageService().isBiometricsEnabled(), isFalse);

      await SecureStorageService().setBiometricsEnabled(true);
      expect(await SecureStorageService().isBiometricsEnabled(), isTrue);

      await SecureStorageService().setBiometricsEnabled(false);
      expect(await SecureStorageService().isBiometricsEnabled(), isFalse);

      // Biometric service capability check does not throw
      final bioService = BiometricService();
      final canCheck = await bioService.canCheckBiometrics();
      expect(canCheck, isA<bool>());
    });
  });
}
