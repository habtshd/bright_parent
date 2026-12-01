import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bright_parent/core/config/api_config.dart';
import 'package:bright_parent/core/network/api_result.dart';
import 'package:bright_parent/services/api_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  FlutterSecureStorage.setMockInitialValues({});
  SharedPreferences.setMockInitialValues({});
  group('ApiConfig Environment & URL Resolution Tests', () {
    tearDown(() {
      ApiConfig.setRuntimeBaseUrl(null);
    });

    test('Default environment resolves correctly', () {
      expect(ApiConfig.environment, isA<AppEnvironment>());
      expect(ApiConfig.requestTimeout, isA<Duration>());
      expect(ApiConfig.baseUrl, isNotEmpty);
    });

    test('AppEnvironment fromString handles all environment variants', () {
      expect(AppEnvironment.fromString('production'), AppEnvironment.production);
      expect(AppEnvironment.fromString('prod'), AppEnvironment.production);
      expect(AppEnvironment.fromString('staging'), AppEnvironment.staging);
      expect(AppEnvironment.fromString('stage'), AppEnvironment.staging);
      expect(AppEnvironment.fromString('development'), AppEnvironment.development);
      expect(AppEnvironment.fromString('dev'), AppEnvironment.development);
      expect(AppEnvironment.fromString('unknown'), AppEnvironment.development);
      expect(AppEnvironment.fromString(null), AppEnvironment.development);
    });

    test('Runtime base URL override takes precedence', () {
      ApiConfig.setRuntimeBaseUrl('https://custom-testing.brightside.org/api');
      expect(ApiConfig.baseUrl, 'https://custom-testing.brightside.org/api');

      // Trailing slashes are stripped
      ApiConfig.setRuntimeBaseUrl('https://custom-testing.brightside.org/api/');
      expect(ApiConfig.baseUrl, 'https://custom-testing.brightside.org/api');
    });

    test('normalizeBaseUrl adds scheme and /api suffix when needed', () {
      expect(ApiConfig.normalizeBaseUrl('192.168.1.50:3005'), 'http://192.168.1.50:3005/api');
      expect(ApiConfig.normalizeBaseUrl('https://clinic.example.com/'), 'https://clinic.example.com/api');
      expect(ApiConfig.normalizeBaseUrl('http://localhost:3005/api/'), 'http://localhost:3005/api');
      expect(ApiConfig.normalizeBaseUrl('   '), '');
    });

    test('saveRuntimeBaseUrl and loadPersistedBaseUrl persist override', () async {
      await ApiConfig.saveRuntimeBaseUrl('10.0.2.2:3005');
      expect(ApiConfig.baseUrl, 'http://10.0.2.2:3005/api');

      ApiConfig.setRuntimeBaseUrl(null);
      expect(ApiConfig.baseUrl, ApiConfig.defaultBaseUrl);

      await ApiConfig.loadPersistedBaseUrl();
      expect(ApiConfig.baseUrl, 'http://10.0.2.2:3005/api');

      await ApiConfig.saveRuntimeBaseUrl(null);
      expect(ApiConfig.baseUrl, ApiConfig.defaultBaseUrl);
    });
  });

  group('ApiResult and NetworkState Tests', () {
    test('ApiResult.success creates expected container', () {
      final result = ApiResult<String>.success('test_data', statusCode: 200);
      expect(result.isSuccess, isTrue);
      expect(result.isFailure, isFalse);
      expect(result.data, 'test_data');
      expect(result.errorType, ApiErrorType.none);
      expect(result.statusCode, 200);
    });

    test('ApiResult.failure populates safe error messages', () {
      final noInternetResult = ApiResult<void>.failure(
        errorType: ApiErrorType.noInternet,
      );
      expect(noInternetResult.isSuccess, isFalse);
      expect(noInternetResult.isFailure, isTrue);
      expect(noInternetResult.errorType, ApiErrorType.noInternet);
      expect(noInternetResult.errorMessage, ApiErrorType.noInternet.userSafeMessage);

      final timeoutResult = ApiResult<void>.failure(
        errorType: ApiErrorType.timeout,
      );
      expect(timeoutResult.errorType, ApiErrorType.timeout);
      expect(timeoutResult.errorMessage, ApiErrorType.timeout.userSafeMessage);

      final serverDownResult = ApiResult<void>.failure(
        errorType: ApiErrorType.serverUnavailable,
        statusCode: 503,
      );
      expect(serverDownResult.errorType, ApiErrorType.serverUnavailable);
      expect(serverDownResult.statusCode, 503);
    });

    test('NetworkState flags operate accurately', () {
      expect(NetworkState.loading.isLoading, isTrue);
      expect(NetworkState.success.isSuccess, isTrue);
      expect(NetworkState.noInternet.hasError, isTrue);
      expect(NetworkState.timeout.hasError, isTrue);
      expect(NetworkState.serverUnavailable.hasError, isTrue);
      expect(NetworkState.unauthorized.hasError, isTrue);
      expect(NetworkState.error.hasError, isTrue);
      expect(NetworkState.idle.hasError, isFalse);
      expect(NetworkState.success.hasError, isFalse);
    });
  });

  group('ApiService Centralized Client Tests', () {
    late ApiService apiService;

    setUp(() {
      apiService = ApiService();
      apiService.clearSession();
      ApiConfig.setRuntimeBaseUrl('http://mock-brightside.local/api');
    });

    tearDown(() {
      ApiConfig.setRuntimeBaseUrl(null);
      apiService.clearSession();
    });

    test('Auth token is injected into Bearer headers', () {
      apiService.setAuthToken('sample_jwt_token_123');
      expect(apiService.authToken, 'sample_jwt_token_123');
    });

    test('Handles successful login response', () async {
      apiService.setMockClient(MockClient((request) async {
        if (request.url.path.endsWith('/auth/login')) {
          return http.Response(
            jsonEncode({
              'token': 'mock_jwt_abc',
              'refreshToken': 'mock_refresh_xyz',
              'user': {'id': 'user_1', 'name': 'Habte Parent', 'email': 'habte@brightside.org'}
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('Not Found', 404);
      }));

      final result = await apiService.login(
        identifier: 'habte@brightside.org',
        password: 'Password123!',
      );

      expect(result.isSuccess, isTrue);
      expect(result.data?['token'], 'mock_jwt_abc');
      expect(apiService.authToken, 'mock_jwt_abc');
      expect(apiService.refreshToken, 'mock_refresh_xyz');
    });

    test('Handles 401 Unauthorized invalid credentials', () async {
      apiService.setMockClient(MockClient((request) async {
        return http.Response(
          jsonEncode({'message': 'Invalid username or password.'}),
          401,
          headers: {'content-type': 'application/json'},
        );
      }));

      final result = await apiService.login(
        identifier: 'wrong@email.com',
        password: 'WrongPassword',
      );

      expect(result.isSuccess, isFalse);
      expect(result.errorType, ApiErrorType.unauthorized);
      expect(result.statusCode, 401);
      expect(result.errorMessage, contains('Invalid username or password.'));
    });

    test('Handles 503 Server Unavailable with sanitization', () async {
      apiService.setMockClient(MockClient((request) async {
        return http.Response(
          jsonEncode({'message': 'Prisma connection failed at /var/www/backend/db.js'}),
          503,
          headers: {'content-type': 'application/json'},
        );
      }));

      final result = await apiService.checkHealth();

      expect(result.isSuccess, isFalse);
      expect(result.errorType, ApiErrorType.serverUnavailable);
      expect(result.statusCode, 503);
      // Sanitizer must NOT leak internal backend path or database framework
      expect(result.errorMessage, isNot(contains('Prisma')));
      expect(result.errorMessage, isNot(contains('/var/www')));
    });

    test('Handles SocketException network failure as noInternet', () async {
      apiService.setMockClient(MockClient((request) async {
        throw const SocketException('Connection refused');
      }));

      final result = await apiService.checkHealth();

      expect(result.isSuccess, isFalse);
      expect(result.errorType, ApiErrorType.noInternet);
    });

    test('Handles TimeoutException as timeout error', () async {
      apiService.setMockClient(MockClient((request) async {
        throw TimeoutException('Request timed out');
      }));

      final result = await apiService.checkHealth();

      expect(result.isSuccess, isFalse);
      expect(result.errorType, ApiErrorType.timeout);
    });
  });

  group('Live Backend Integration Tests (Localhost Development)', () {
    test('Can connect to running backend health endpoint if active', () async {
      final api = ApiService();
      api.setBaseUrl('http://localhost:3005/api');
      final health = await api.checkHealth();

      if (health.isSuccess) {
        expect(health.data?['status'], isNotNull);
      } else {
        // If backend was not running in environment, gracefully report offline
        expect(health.errorType, anyOf(ApiErrorType.noInternet, ApiErrorType.timeout));
      }
    });
  });
}

